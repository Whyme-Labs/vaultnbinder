import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/search_result.dart';
import '../providers/search_providers.dart';
import '../widgets/search_result_tile.dart';

/// Search screen for finding cards, records, and life log entries.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Focus the search field on open
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final searchState = ref.watch(searchNotifierProvider);
    final filterTypes = ref.watch(searchFilterTypesProvider);
    final recentSearches = ref.watch(recentSearchesProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _searchController,
          focusNode: _focusNode,
          decoration: InputDecoration(
            hintText: 'Search cards, records, entries...',
            border: InputBorder.none,
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      ref.read(searchNotifierProvider.notifier).clear();
                      setState(() {});
                    },
                  )
                : null,
          ),
          onChanged: (value) {
            setState(() {});
            if (value.length >= 2) {
              ref.read(searchNotifierProvider.notifier).search(value);
            } else if (value.isEmpty) {
              ref.read(searchNotifierProvider.notifier).clear();
            }
          },
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              addRecentSearch(ref, value);
              ref.read(searchNotifierProvider.notifier).search(value);
            }
          },
        ),
      ),
      body: Column(
        children: [
          // Filter chips
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  'Filter:',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: SearchResultType.values.map((type) {
                      final isSelected = filterTypes.contains(type);
                      return FilterChip(
                        label: Text(type.displayName),
                        selected: isSelected,
                        onSelected: (selected) {
                          final current = ref.read(searchFilterTypesProvider);
                          if (selected) {
                            ref.read(searchFilterTypesProvider.notifier).state =
                                {...current, type};
                          } else {
                            ref.read(searchFilterTypesProvider.notifier).state =
                                current.where((t) => t != type).toSet();
                          }
                          // Re-run search with new filters
                          if (_searchController.text.isNotEmpty) {
                            ref
                                .read(searchNotifierProvider.notifier)
                                .search(_searchController.text);
                          }
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Results or state
          Expanded(
            child: searchState.when(
              initial: () => _buildInitialState(theme, recentSearches),
              loading: () => const Center(child: CircularProgressIndicator()),
              results: (results, query, duration) => _buildResults(
                theme,
                results,
                query,
                duration,
              ),
              empty: (query) => _buildEmptyState(theme, query),
              error: (message) => _buildErrorState(theme, message),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialState(ThemeData theme, List<String> recentSearches) {
    if (recentSearches.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search,
              size: 64,
              color: theme.colorScheme.primary.withAlpha(128),
            ),
            const SizedBox(height: 16),
            Text(
              'Search Your Vault',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Find cards, records, and life log entries',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Searches',
              style: theme.textTheme.titleSmall,
            ),
            TextButton(
              onPressed: () => clearRecentSearches(ref),
              child: const Text('Clear'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...recentSearches.map((query) => ListTile(
              leading: const Icon(Icons.history),
              title: Text(query),
              onTap: () {
                _searchController.text = query;
                ref.read(searchNotifierProvider.notifier).search(query);
                setState(() {});
              },
              trailing: IconButton(
                icon: const Icon(Icons.north_west),
                onPressed: () {
                  _searchController.text = query;
                  _focusNode.requestFocus();
                  setState(() {});
                },
              ),
            )),
      ],
    );
  }

  Widget _buildResults(
    ThemeData theme,
    List<SearchResult> results,
    String query,
    Duration duration,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            '${results.length} results for "$query" (${duration.inMilliseconds}ms)',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: results.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final result = results[index];
              return SearchResultTile(
                result: result,
                onTap: () => _openResult(result),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(ThemeData theme, String query) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: theme.colorScheme.onSurfaceVariant.withAlpha(128),
          ),
          const SizedBox(height: 16),
          Text(
            'No Results',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'No matches found for "$query"',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(ThemeData theme, String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: theme.colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Search Error',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _openResult(SearchResult result) {
    switch (result.type) {
      case SearchResultType.card:
        context.push('/card/${result.id}');
        break;
      case SearchResultType.record:
        context.push('/binder/record/${result.id}');
        break;
      case SearchResultType.lifeLogEntry:
        context.push('/life-log/entry/${result.id}');
        break;
    }
  }
}
