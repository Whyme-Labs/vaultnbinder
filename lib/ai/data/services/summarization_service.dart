import '../../../features/cards/domain/entities/card_entity.dart';
import 'gemma_service.dart';

/// Service for AI-powered summarization using FunctionGemma.
class SummarizationService {
  final GemmaService _gemmaService;

  SummarizationService({required GemmaService gemmaService})
      : _gemmaService = gemmaService;

  /// Whether the service is ready.
  bool get isReady => _gemmaService.isReady;

  /// Summarize a single piece of content using FunctionGemma.
  ///
  /// Returns a 1-2 sentence summary.
  Future<String> summarize(String content) async {
    if (!isReady) {
      throw StateError('AI model not ready');
    }

    if (content.trim().isEmpty) {
      return '';
    }

    // Skip if content is already short
    if (content.length < 100) {
      return content;
    }

    // Simple prompt for summarization
    final prompt = '''Summarize this content in 1-2 sentences. Be concise and capture the main point.

Content:
"${_truncateContent(content)}"

Summary:''';

    try {
      final response = await _gemmaService.generate(prompt);
      return response.trim();
    } catch (e) {
      throw Exception('Summarization failed: $e');
    }
  }

  /// Get key points from content using FunctionGemma.
  Future<List<String>> getKeyPoints(String content) async {
    if (!isReady) {
      throw StateError('AI model not ready');
    }

    if (content.trim().isEmpty) {
      return [];
    }

    // Simple prompt for key point extraction
    final prompt = '''Extract 2-3 key points from this content. Respond with bullet points, one per line.

Content:
"${_truncateContent(content)}"

Key points:''';

    try {
      final response = await _gemmaService.generate(prompt);
      return response
          .split('\n')
          .map((line) => line.replaceFirst(RegExp(r'^[-•*]\s*'), '').trim())
          .where((line) => line.isNotEmpty && line.length > 5)
          .take(3)
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Generate a daily digest from logged cards.
  ///
  /// Returns a 2-3 sentence summary of the day's highlights.
  Future<String> generateDailyDigest(List<CardModel> cards) async {
    if (!isReady) {
      throw StateError('AI model not ready');
    }

    if (cards.isEmpty) {
      return 'No entries for this day.';
    }

    // Format cards for the prompt
    final entriesText = cards.map((card) {
      final category = card.logCategory?.displayName ?? 'Entry';
      final title = card.logTitle ?? card.preview;
      final mood = card.mood != null ? ' ${card.mood!.emoji}' : '';
      return '- [$category]$mood $title';
    }).join('\n');

    final prompt = '''Create a brief daily summary (2-3 sentences) from these life log entries.
Capture the day's highlights, mood, and key activities.

Entries:
$entriesText

Daily Summary:''';

    try {
      final response = await _gemmaService.generate(prompt);
      return response.trim();
    } catch (e) {
      throw Exception('Daily digest generation failed: $e');
    }
  }

  /// Generate a weekly digest from logged cards.
  Future<String> generateWeeklyDigest(List<CardModel> cards) async {
    if (!isReady) {
      throw StateError('AI model not ready');
    }

    if (cards.isEmpty) {
      return 'No entries for this week.';
    }

    // Group cards by day
    final cardsByDay = <String, List<CardModel>>{};
    for (final card in cards) {
      if (card.loggedAt != null) {
        final dayKey = _formatDate(card.loggedAt!);
        cardsByDay.putIfAbsent(dayKey, () => []).add(card);
      }
    }

    // Format for prompt
    final buffer = StringBuffer();
    for (final entry in cardsByDay.entries) {
      buffer.writeln('${entry.key}:');
      for (final card in entry.value) {
        final category = card.logCategory?.displayName ?? 'Entry';
        final title = card.logTitle ?? card.preview;
        buffer.writeln('  - [$category] $title');
      }
    }

    final prompt = '''Create a weekly summary (3-4 sentences) from these life log entries.
Highlight themes, accomplishments, and overall mood of the week.

Week's Entries:
${buffer.toString()}

Weekly Summary:''';

    try {
      final response = await _gemmaService.generate(prompt);
      return response.trim();
    } catch (e) {
      throw Exception('Weekly digest generation failed: $e');
    }
  }

  /// Generate key insights from a collection of cards.
  Future<List<String>> generateInsights(List<CardModel> cards) async {
    if (!isReady) {
      throw StateError('AI model not ready');
    }

    if (cards.isEmpty) {
      return [];
    }

    // Sample cards if there are too many
    final sampleCards = cards.length > 20
        ? (cards..shuffle()).take(20).toList()
        : cards;

    // Format cards for analysis
    final entriesText = sampleCards.map((card) {
      final content = card.content.length > 200
          ? '${card.content.substring(0, 200)}...'
          : card.content;
      return '- $content';
    }).join('\n');

    final prompt = '''Analyze these entries and provide 3-5 key insights or patterns.
Return each insight on a new line, starting with a bullet point.

Entries:
$entriesText

Insights:''';

    try {
      final response = await _gemmaService.generate(prompt);
      return response
          .split('\n')
          .map((line) => line.replaceFirst(RegExp(r'^[-•*]\s*'), '').trim())
          .where((line) => line.isNotEmpty && line.length > 10)
          .take(5)
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Truncate content to avoid token limits.
  String _truncateContent(String content, {int maxLength = 2000}) {
    if (content.length <= maxLength) {
      return content;
    }
    return '${content.substring(0, maxLength)}...';
  }

  /// Format date for display.
  String _formatDate(DateTime date) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final weekday = weekdays[date.weekday - 1];
    return '$weekday ${date.month}/${date.day}';
  }
}
