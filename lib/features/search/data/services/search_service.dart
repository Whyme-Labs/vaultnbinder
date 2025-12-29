import '../../domain/entities/search_result.dart';
import '../../../cards/domain/entities/card_entity.dart';
import '../../../cards/domain/repositories/card_repository.dart';
import '../../../binder/domain/entities/record_entity.dart';
import '../../../binder/domain/repositories/record_repository.dart';
import '../../../life_log/domain/repositories/life_log_repository.dart';

/// Service for searching across all encrypted content.
class SearchService {
  final CardRepository _cardRepository;
  final RecordRepository _recordRepository;
  final LifeLogRepository _lifeLogRepository;

  SearchService({
    required CardRepository cardRepository,
    required RecordRepository recordRepository,
    required LifeLogRepository lifeLogRepository,
  })  : _cardRepository = cardRepository,
        _recordRepository = recordRepository,
        _lifeLogRepository = lifeLogRepository;

  /// Search all content with the given query.
  Future<List<SearchResult>> search(SearchQuery query) async {
    if (query.query.trim().isEmpty) {
      return [];
    }

    final results = <SearchResult>[];
    final searchTerms = _tokenize(query.query);

    // Search cards if not filtered out
    if (query.filterTypes.isEmpty ||
        query.filterTypes.contains(SearchResultType.card)) {
      final cardResults = await _searchCards(searchTerms, query);
      results.addAll(cardResults);
    }

    // Search records if not filtered out
    if (query.filterTypes.isEmpty ||
        query.filterTypes.contains(SearchResultType.record)) {
      final recordResults = await _searchRecords(searchTerms, query);
      results.addAll(recordResults);
    }

    // Search life log entries if not filtered out
    if (query.filterTypes.isEmpty ||
        query.filterTypes.contains(SearchResultType.lifeLogEntry)) {
      final lifeLogResults = await _searchLifeLog(searchTerms, query);
      results.addAll(lifeLogResults);
    }

    // Sort by relevance score (descending)
    results.sort((a, b) => b.relevanceScore.compareTo(a.relevanceScore));

    // Apply limit
    if (results.length > query.limit) {
      return results.sublist(0, query.limit);
    }

    return results;
  }

  /// Search cards.
  Future<List<SearchResult>> _searchCards(
    List<String> searchTerms,
    SearchQuery query,
  ) async {
    final allCards = await _cardRepository.getAllCards();
    final results = <SearchResult>[];

    for (final card in allCards) {
      // Apply date filter
      if (query.fromDate != null && card.updatedAt.isBefore(query.fromDate!)) {
        continue;
      }
      if (query.toDate != null && card.updatedAt.isAfter(query.toDate!)) {
        continue;
      }

      final score = _calculateRelevance(
        searchTerms,
        [card.title, card.preview],
      );

      if (score > 0) {
        final matchedTerms = _findMatchedTerms(
          searchTerms,
          [card.title, card.preview],
        );

        results.add(SearchResult(
          id: card.id,
          type: SearchResultType.card,
          title: card.title,
          preview: card.preview,
          subtitle: card.cardType.displayName,
          updatedAt: card.updatedAt,
          relevanceScore: score,
          matchedTerms: matchedTerms,
        ));
      }
    }

    return results;
  }

  /// Search records.
  Future<List<SearchResult>> _searchRecords(
    List<String> searchTerms,
    SearchQuery query,
  ) async {
    final allRecords = await _recordRepository.getAllRecords();
    final results = <SearchResult>[];

    for (final record in allRecords) {
      // Apply date filter
      if (query.fromDate != null && record.updatedAt.isBefore(query.fromDate!)) {
        continue;
      }
      if (query.toDate != null && record.updatedAt.isAfter(query.toDate!)) {
        continue;
      }

      // Build searchable text from record data
      final searchableText = _buildRecordSearchText(record);

      final score = _calculateRelevance(
        searchTerms,
        [record.label, ...searchableText],
      );

      if (score > 0) {
        final matchedTerms = _findMatchedTerms(
          searchTerms,
          [record.label, ...searchableText],
        );

        results.add(SearchResult(
          id: record.id,
          type: SearchResultType.record,
          title: record.label,
          preview: _buildRecordPreview(record),
          subtitle: record.recordType.singularName,
          updatedAt: record.updatedAt,
          relevanceScore: score,
          matchedTerms: matchedTerms,
        ));
      }
    }

    return results;
  }

  /// Search life log entries.
  Future<List<SearchResult>> _searchLifeLog(
    List<String> searchTerms,
    SearchQuery query,
  ) async {
    final allEntries = await _lifeLogRepository.getAllEntries();
    final results = <SearchResult>[];

    for (final entry in allEntries) {
      // Apply date filter
      if (query.fromDate != null && entry.entryDate.isBefore(query.fromDate!)) {
        continue;
      }
      if (query.toDate != null && entry.entryDate.isAfter(query.toDate!)) {
        continue;
      }

      final score = _calculateRelevance(
        searchTerms,
        [entry.title, entry.content, entry.location ?? '', ...entry.tags],
      );

      if (score > 0) {
        final matchedTerms = _findMatchedTerms(
          searchTerms,
          [entry.title, entry.content, entry.location ?? '', ...entry.tags],
        );

        results.add(SearchResult(
          id: entry.id,
          type: SearchResultType.lifeLogEntry,
          title: entry.title,
          preview: entry.preview,
          subtitle: entry.entryType.displayName,
          updatedAt: entry.updatedAt,
          relevanceScore: score,
          matchedTerms: matchedTerms,
        ));
      }
    }

    return results;
  }

  /// Tokenize a search query into lowercase terms.
  List<String> _tokenize(String query) {
    return query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
  }

  /// Calculate relevance score for a set of terms against content.
  double _calculateRelevance(List<String> searchTerms, List<String> content) {
    if (searchTerms.isEmpty) return 0;

    double totalScore = 0;
    int matchedTerms = 0;

    final lowerContent = content.map((c) => c.toLowerCase()).toList();

    for (final term in searchTerms) {
      // Check for exact match in any field
      bool found = false;
      for (int i = 0; i < lowerContent.length; i++) {
        if (lowerContent[i].contains(term)) {
          found = true;
          // Higher score for matches in earlier fields (title > content)
          final positionBonus = 1.0 - (i * 0.1).clamp(0.0, 0.5);

          // Bonus for exact word match vs partial
          final exactWordMatch = RegExp(r'\b' + RegExp.escape(term) + r'\b')
              .hasMatch(lowerContent[i]);
          final exactBonus = exactWordMatch ? 0.5 : 0;

          totalScore += 1.0 + positionBonus + exactBonus;
          break;
        }
      }

      if (found) matchedTerms++;
    }

    // Penalize if not all terms matched
    final termCoverage = matchedTerms / searchTerms.length;
    return totalScore * termCoverage;
  }

  /// Find which search terms matched the content.
  List<String> _findMatchedTerms(List<String> searchTerms, List<String> content) {
    final lowerContent = content.map((c) => c.toLowerCase()).join(' ');
    return searchTerms
        .where((term) => lowerContent.contains(term))
        .toList();
  }

  /// Build searchable text from record data.
  List<String> _buildRecordSearchText(RecordModel record) {
    final texts = <String>[];
    final data = record.data;

    switch (data) {
      case AssetData():
        if (data.assetType != null) texts.add(data.assetType!);
        if (data.institution != null) texts.add(data.institution!);
        if (data.description != null) texts.add(data.description!);
        if (data.notes != null) texts.add(data.notes!);
      case LiabilityData():
        if (data.liabilityType != null) texts.add(data.liabilityType!);
        if (data.institution != null) texts.add(data.institution!);
        if (data.notes != null) texts.add(data.notes!);
      case CoverageData():
        if (data.coverageType != null) texts.add(data.coverageType!);
        if (data.provider != null) texts.add(data.provider!);
        if (data.policyNumber != null) texts.add(data.policyNumber!);
        if (data.notes != null) texts.add(data.notes!);
      case ContactData():
        if (data.firstName != null) texts.add(data.firstName!);
        if (data.lastName != null) texts.add(data.lastName!);
        if (data.company != null) texts.add(data.company!);
        if (data.notes != null) texts.add(data.notes!);
      case MedicalData():
        if (data.medicalType != null) texts.add(data.medicalType!);
        if (data.name != null) texts.add(data.name!);
        if (data.description != null) texts.add(data.description!);
        if (data.notes != null) texts.add(data.notes!);
      case CredentialData():
        if (data.service != null) texts.add(data.service!);
        if (data.username != null) texts.add(data.username!);
        if (data.notes != null) texts.add(data.notes!);
      case DocumentData():
        if (data.documentType != null) texts.add(data.documentType!);
        if (data.issuer != null) texts.add(data.issuer!);
        if (data.description != null) texts.add(data.description!);
        if (data.notes != null) texts.add(data.notes!);
      case CustomData():
        texts.addAll(data.fields.values.whereType<String>());
        if (data.notes != null) texts.add(data.notes!);
    }

    return texts;
  }

  /// Build a preview string for a record.
  String _buildRecordPreview(RecordModel record) {
    final data = record.data;

    switch (data) {
      case AssetData():
        var preview = data.institution ?? data.assetType ?? 'Asset';
        if (data.estimatedValue != null) preview += ' - \$${data.estimatedValue}';
        return preview;
      case LiabilityData():
        var preview = data.institution ?? data.liabilityType ?? 'Liability';
        if (data.currentBalance != null) preview += ' - \$${data.currentBalance}';
        return preview;
      case CoverageData():
        var preview = data.provider ?? data.coverageType ?? 'Coverage';
        if (data.policyNumber != null) preview += ' #${data.policyNumber}';
        return preview;
      case ContactData():
        final name = [data.firstName, data.lastName]
            .where((s) => s != null)
            .join(' ');
        var preview = name.isNotEmpty ? name : 'Contact';
        if (data.relationship != null) preview += ' (${data.relationship})';
        return preview;
      case MedicalData():
        var preview = data.name ?? data.medicalType ?? 'Medical Record';
        if (data.provider != null) preview += ' - ${data.provider}';
        return preview;
      case CredentialData():
        var preview = data.service ?? 'Credential';
        if (data.username != null) preview += ' (${data.username})';
        return preview;
      case DocumentData():
        return data.issuer ?? data.documentType ?? 'Document';
      case CustomData():
        final preview = data.fields.values.whereType<String>().take(2).join(' - ');
        return preview.isNotEmpty ? preview : 'Custom Record';
    }
  }
}
