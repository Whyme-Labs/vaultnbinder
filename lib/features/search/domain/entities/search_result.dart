import 'package:freezed_annotation/freezed_annotation.dart';

part 'search_result.freezed.dart';

/// Types of searchable items.
enum SearchResultType {
  card,
  record,
  lifeLogEntry;

  String get displayName {
    switch (this) {
      case SearchResultType.card:
        return 'Card';
      case SearchResultType.record:
        return 'Record';
      case SearchResultType.lifeLogEntry:
        return 'Life Log';
    }
  }
}

/// A search result item.
@freezed
sealed class SearchResult with _$SearchResult {
  const factory SearchResult({
    required String id,
    required SearchResultType type,
    required String title,
    required String preview,
    String? subtitle,
    required DateTime updatedAt,
    required double relevanceScore,
    List<String>? matchedTerms,
  }) = _SearchResult;

  const SearchResult._();

  /// Get formatted date string.
  String get formattedDate {
    final now = DateTime.now();
    final diff = now.difference(updatedAt);

    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        return '${diff.inMinutes}m ago';
      }
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${updatedAt.month}/${updatedAt.day}/${updatedAt.year}';
    }
  }
}

/// Search query parameters.
@freezed
sealed class SearchQuery with _$SearchQuery {
  const factory SearchQuery({
    required String query,
    @Default({}) Set<SearchResultType> filterTypes,
    DateTime? fromDate,
    DateTime? toDate,
    @Default(50) int limit,
  }) = _SearchQuery;
}

/// Search state for the UI.
@freezed
sealed class SearchState with _$SearchState {
  const factory SearchState.initial() = SearchStateInitial;
  const factory SearchState.loading() = SearchStateLoading;
  const factory SearchState.results({
    required List<SearchResult> results,
    required String query,
    required Duration searchDuration,
  }) = SearchStateResults;
  const factory SearchState.empty({required String query}) = SearchStateEmpty;
  const factory SearchState.error({required String message}) = SearchStateError;
}
