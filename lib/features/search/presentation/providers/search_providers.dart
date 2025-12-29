import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../binder/presentation/providers/record_providers.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../life_log/presentation/providers/life_log_providers.dart';
import '../../data/services/search_service.dart';
import '../../domain/entities/search_result.dart';

/// Provider for the SearchService.
final searchServiceProvider = Provider<SearchService>((ref) {
  final cardRepository = ref.watch(cardRepositoryProvider);
  final recordRepository = ref.watch(recordRepositoryProvider);
  final lifeLogRepository = ref.watch(lifeLogRepositoryProvider);

  return SearchService(
    cardRepository: cardRepository,
    recordRepository: recordRepository,
    lifeLogRepository: lifeLogRepository,
  );
});

/// Current search query text.
final searchQueryTextProvider = StateProvider<String>((ref) => '');

/// Selected filter types for search.
final searchFilterTypesProvider = StateProvider<Set<SearchResultType>>((ref) => {});

/// Search state notifier.
class SearchNotifier extends StateNotifier<SearchState> {
  final SearchService _searchService;
  final Ref _ref;

  SearchNotifier(this._searchService, this._ref) : super(const SearchState.initial());

  /// Perform a search with the current query.
  Future<void> search(String queryText) async {
    if (queryText.trim().isEmpty) {
      state = const SearchState.initial();
      return;
    }

    state = const SearchState.loading();

    try {
      final filterTypes = _ref.read(searchFilterTypesProvider);
      final stopwatch = Stopwatch()..start();

      final query = SearchQuery(
        query: queryText,
        filterTypes: filterTypes,
      );

      final results = await _searchService.search(query);
      stopwatch.stop();

      if (results.isEmpty) {
        state = SearchState.empty(query: queryText);
      } else {
        state = SearchState.results(
          results: results,
          query: queryText,
          searchDuration: stopwatch.elapsed,
        );
      }
    } catch (e) {
      state = SearchState.error(message: e.toString());
    }
  }

  /// Clear search results.
  void clear() {
    state = const SearchState.initial();
  }
}

/// Provider for search state.
final searchNotifierProvider =
    StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  final searchService = ref.watch(searchServiceProvider);
  return SearchNotifier(searchService, ref);
});

/// Provider for recent searches (stored in memory for now).
final recentSearchesProvider = StateProvider<List<String>>((ref) => []);

/// Add a search to recent searches.
void addRecentSearch(WidgetRef ref, String query) {
  final recent = ref.read(recentSearchesProvider);
  final updated = [
    query,
    ...recent.where((q) => q != query),
  ].take(10).toList();
  ref.read(recentSearchesProvider.notifier).state = updated;
}

/// Clear recent searches.
void clearRecentSearches(WidgetRef ref) {
  ref.read(recentSearchesProvider.notifier).state = [];
}
