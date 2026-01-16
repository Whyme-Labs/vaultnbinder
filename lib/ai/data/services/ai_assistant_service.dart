import '../../../features/cards/domain/entities/card_entity.dart';
import '../../../features/cards/domain/repositories/card_repository.dart';
import '../../../features/binder/domain/entities/record_entity.dart';
import '../../../features/binder/domain/repositories/record_repository.dart';
import '../../domain/entities/assistant_entities.dart';
import 'gemma_service.dart';

/// Main AI Assistant service coordinating all AI capabilities.
///
/// This service provides a private AI concierge that has access to
/// the user's data and can answer questions, provide insights, and
/// help with organization.
class AIAssistantService {
  final GemmaService _gemmaService;
  final CardRepository _cardRepository;
  final RecordRepository _recordRepository;

  /// Maximum number of items to include in context.
  static const int _maxContextItems = 10;

  /// Maximum content length per item in context.
  static const int _maxContentLength = 500;

  AIAssistantService({
    required GemmaService gemmaService,
    required CardRepository cardRepository,
    required RecordRepository recordRepository,
  })  : _gemmaService = gemmaService,
        _cardRepository = cardRepository,
        _recordRepository = recordRepository;

  /// Whether the assistant is ready.
  bool get isReady => _gemmaService.isReady;

  /// Chat with the assistant (non-streaming).
  Future<String> chat(
    String message, {
    Conversation? conversation,
    List<DataReference>? contextRefs,
  }) async {
    if (!isReady) {
      throw StateError('AI model is not ready');
    }

    // Build context from user's data
    final context = await _buildContext(message, contextRefs);

    // Build the full prompt with system prompt and conversation history
    final fullPrompt = _buildFullPrompt(
      message: message,
      context: context,
      conversation: conversation,
    );

    return await _gemmaService.generate(fullPrompt);
  }

  /// Chat with the assistant (streaming response).
  Stream<String> chatStream(
    String message, {
    Conversation? conversation,
    List<DataReference>? contextRefs,
  }) async* {
    if (!isReady) {
      throw StateError('AI model is not ready');
    }

    // Build context from user's data
    final context = await _buildContext(message, contextRefs);

    // Build the full prompt with system prompt and conversation history
    final fullPrompt = _buildFullPrompt(
      message: message,
      context: context,
      conversation: conversation,
    );

    yield* _gemmaService.generateStream(fullPrompt);
  }

  /// Build context from relevant user data.
  Future<String> _buildContext(
    String query,
    List<DataReference>? refs,
  ) async {
    // If specific references provided, use those
    if (refs != null && refs.isNotEmpty) {
      return await _getDataFromReferences(refs);
    }

    // Otherwise, search for relevant data based on query
    return await _searchRelevantData(query);
  }

  /// Get data from specific references.
  Future<String> _getDataFromReferences(List<DataReference> refs) async {
    final parts = <String>[];

    for (final ref in refs) {
      switch (ref.type) {
        case DataReferenceType.card:
          final card = await _cardRepository.getCardById(ref.id);
          if (card != null) {
            parts.add(_formatCard(card));
          }
          break;
        case DataReferenceType.record:
          final record = await _recordRepository.getRecordById(ref.id);
          if (record != null) {
            parts.add(_formatRecord(record));
          }
          break;
        case DataReferenceType.lifeLogEntry:
          // Life log entries are now cards with loggedAt set
          final card = await _cardRepository.getCardById(ref.id);
          if (card != null && card.isLogged) {
            parts.add(_formatCard(card));
          }
          break;
      }
    }

    return parts.join('\n\n');
  }

  /// Search user's data for relevant context.
  Future<String> _searchRelevantData(String query) async {
    final queryLower = query.toLowerCase();
    final keywords = _extractKeywords(queryLower);

    final parts = <String>[];

    // Search cards
    try {
      final cards = await _cardRepository.getAllCards();
      final relevantCards = _findRelevantCards(cards, keywords);
      for (final card in relevantCards.take(_maxContextItems ~/ 2)) {
        parts.add(_formatCard(card));
      }
    } catch (e) {
      // Vault may be locked - continue without card context
    }

    // Search records
    try {
      final records = await _recordRepository.getAllRecords();
      final relevantRecords = _findRelevantRecords(records, keywords);
      for (final record in relevantRecords.take(_maxContextItems ~/ 2)) {
        parts.add(_formatRecord(record));
      }
    } catch (e) {
      // Vault may be locked - continue without record context
    }

    if (parts.isEmpty) {
      return 'No relevant data found in the vault.';
    }

    return parts.join('\n\n');
  }

  /// Extract keywords from query for matching.
  List<String> _extractKeywords(String query) {
    // Remove common words and split into keywords
    const stopWords = {
      'a', 'an', 'the', 'is', 'are', 'was', 'were', 'be', 'been',
      'being', 'have', 'has', 'had', 'do', 'does', 'did', 'will',
      'would', 'could', 'should', 'may', 'might', 'must', 'shall',
      'can', 'need', 'dare', 'ought', 'used', 'to', 'of', 'in',
      'for', 'on', 'with', 'at', 'by', 'from', 'as', 'into',
      'through', 'during', 'before', 'after', 'above', 'below',
      'between', 'under', 'again', 'further', 'then', 'once',
      'what', 'which', 'who', 'whom', 'this', 'that', 'these',
      'those', 'am', 'or', 'and', 'but', 'if', 'because', 'until',
      'while', 'about', 'against', 'all', 'any', 'both', 'each',
      'few', 'more', 'most', 'other', 'some', 'such', 'no', 'nor',
      'not', 'only', 'own', 'same', 'so', 'than', 'too', 'very',
      'just', 'my', 'me', 'i', 'you', 'your', 'we', 'our', 'they',
      'their', 'it', 'its', 'find', 'show', 'tell', 'give', 'get',
    };

    return query
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2 && !stopWords.contains(w))
        .toList();
  }

  /// Find cards matching keywords.
  List<CardModel> _findRelevantCards(
    List<CardModel> cards,
    List<String> keywords,
  ) {
    if (keywords.isEmpty) return [];

    // Score each card based on keyword matches
    final scored = cards.map((card) {
      final content = card.content.toLowerCase();
      final title = (card.logTitle ?? '').toLowerCase();
      final tags = card.tags.map((t) => t.toLowerCase()).join(' ');

      int score = 0;
      for (final keyword in keywords) {
        if (content.contains(keyword)) score += 2;
        if (title.contains(keyword)) score += 3;
        if (tags.contains(keyword)) score += 2;
      }
      return (card: card, score: score);
    }).where((s) => s.score > 0).toList();

    // Sort by score descending
    scored.sort((a, b) => b.score.compareTo(a.score));

    return scored.map((s) => s.card).toList();
  }

  /// Find records matching keywords.
  List<RecordModel> _findRelevantRecords(
    List<RecordModel> records,
    List<String> keywords,
  ) {
    if (keywords.isEmpty) return [];

    // Score each record based on keyword matches
    final scored = records.map((record) {
      final label = record.label.toLowerCase();
      final dataText = _extractRecordDataText(record.data).toLowerCase();

      int score = 0;
      for (final keyword in keywords) {
        if (label.contains(keyword)) score += 3;
        if (dataText.contains(keyword)) score += 2;
      }
      return (record: record, score: score);
    }).where((s) => s.score > 0).toList();

    // Sort by score descending
    scored.sort((a, b) => b.score.compareTo(a.score));

    return scored.map((s) => s.record).toList();
  }

  /// Extract searchable text from record data.
  String _extractRecordDataText(RecordData data) {
    return switch (data) {
      AssetData(:final description, :final institution, :final notes) =>
        [description, institution, notes].whereType<String>().join(' '),
      LiabilityData(:final institution, :final notes) =>
        [institution, notes].whereType<String>().join(' '),
      CoverageData(:final provider, :final beneficiary, :final notes) =>
        [provider, beneficiary, notes].whereType<String>().join(' '),
      ContactData(:final firstName, :final lastName, :final company, :final notes) =>
        [firstName, lastName, company, notes].whereType<String>().join(' '),
      MedicalData(:final name, :final description, :final provider, :final notes) =>
        [name, description, provider, notes].whereType<String>().join(' '),
      CredentialData(:final service, :final username, :final notes) =>
        [service, username, notes].whereType<String>().join(' '),
      DocumentData(:final issuer, :final description, :final notes) =>
        [issuer, description, notes].whereType<String>().join(' '),
      CustomData(:final notes) => notes ?? '',
    };
  }

  /// Format a card for context.
  String _formatCard(CardModel card) {
    final parts = <String>['[Card]'];

    if (card.logTitle != null) {
      parts.add('Title: ${card.logTitle}');
    }

    final content = card.content.length > _maxContentLength
        ? '${card.content.substring(0, _maxContentLength)}...'
        : card.content;
    parts.add('Content: $content');

    if (card.tags.isNotEmpty) {
      parts.add('Tags: ${card.tags.join(', ')}');
    }

    if (card.isLogged && card.loggedAt != null) {
      parts.add('Logged: ${_formatDate(card.loggedAt!)}');
    }

    return parts.join('\n');
  }

  /// Format a record for context.
  String _formatRecord(RecordModel record) {
    final parts = <String>['[Record: ${record.recordType.displayName}]'];
    parts.add('Label: ${record.label}');

    // Extract notes and key info from record data
    final dataInfo = _formatRecordData(record.data);
    if (dataInfo.isNotEmpty) {
      parts.add(dataInfo);
    }

    return parts.join('\n');
  }

  /// Format record data for context.
  String _formatRecordData(RecordData data) {
    final parts = <String>[];

    switch (data) {
      case AssetData(:final description, :final institution, :final estimatedValue, :final notes):
        if (institution != null) parts.add('Institution: $institution');
        if (description != null) parts.add('Description: $description');
        if (estimatedValue != null) parts.add('Value: $estimatedValue');
        if (notes != null && notes.isNotEmpty) parts.add('Notes: ${_truncate(notes)}');
      case LiabilityData(:final institution, :final currentBalance, :final notes):
        if (institution != null) parts.add('Institution: $institution');
        if (currentBalance != null) parts.add('Balance: $currentBalance');
        if (notes != null && notes.isNotEmpty) parts.add('Notes: ${_truncate(notes)}');
      case CoverageData(:final provider, :final coverageType, :final coverageAmount, :final notes):
        if (provider != null) parts.add('Provider: $provider');
        if (coverageType != null) parts.add('Type: $coverageType');
        if (coverageAmount != null) parts.add('Coverage: $coverageAmount');
        if (notes != null && notes.isNotEmpty) parts.add('Notes: ${_truncate(notes)}');
      case ContactData(:final firstName, :final lastName, :final company, :final phone, :final notes):
        final name = [firstName, lastName].whereType<String>().join(' ');
        if (name.isNotEmpty) parts.add('Name: $name');
        if (company != null) parts.add('Company: $company');
        if (phone != null) parts.add('Phone: $phone');
        if (notes != null && notes.isNotEmpty) parts.add('Notes: ${_truncate(notes)}');
      case MedicalData(:final name, :final provider, :final description, :final notes):
        if (name != null) parts.add('Name: $name');
        if (provider != null) parts.add('Provider: $provider');
        if (description != null) parts.add('Description: $description');
        if (notes != null && notes.isNotEmpty) parts.add('Notes: ${_truncate(notes)}');
      case CredentialData(:final service, :final username, :final notes):
        if (service != null) parts.add('Service: $service');
        if (username != null) parts.add('Username: $username');
        if (notes != null && notes.isNotEmpty) parts.add('Notes: ${_truncate(notes)}');
      case DocumentData(:final documentType, :final issuer, :final description, :final notes):
        if (documentType != null) parts.add('Type: $documentType');
        if (issuer != null) parts.add('Issuer: $issuer');
        if (description != null) parts.add('Description: $description');
        if (notes != null && notes.isNotEmpty) parts.add('Notes: ${_truncate(notes)}');
      case CustomData(:final notes):
        if (notes != null && notes.isNotEmpty) parts.add('Notes: ${_truncate(notes)}');
    }

    return parts.join('\n');
  }

  /// Truncate text to max length.
  String _truncate(String text) {
    if (text.length <= _maxContentLength) return text;
    return '${text.substring(0, _maxContentLength)}...';
  }

  /// Format date for display.
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Build the full prompt with system prompt and context.
  String _buildFullPrompt({
    required String message,
    required String context,
    Conversation? conversation,
  }) {
    final buffer = StringBuffer();

    // System prompt
    buffer.writeln(_buildSystemPrompt(context));
    buffer.writeln();

    // Conversation history (if any)
    if (conversation != null && conversation.messages.isNotEmpty) {
      buffer.writeln('Previous conversation:');
      buffer.writeln(conversation.formatForPrompt(maxMessages: 6));
      buffer.writeln();
    }

    // Current message
    buffer.writeln('User: $message');
    buffer.writeln();
    buffer.writeln('Assistant:');

    return buffer.toString();
  }

  /// Build the system prompt with context.
  String _buildSystemPrompt(String context) {
    return '''You are a helpful private AI assistant for VaultNBinder, a personal encrypted vault app.
You have access to the user's private data to help them organize and find information.

RELEVANT USER DATA:
$context

GUIDELINES:
- Be concise and helpful
- Reference specific data when answering questions
- If asked about data you don't have context for, say so honestly
- Protect user privacy - never suggest sharing sensitive information
- Format responses clearly with bullet points when appropriate
- Keep responses focused and relevant to the question''';
  }
}
