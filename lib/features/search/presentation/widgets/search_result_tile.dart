import 'package:flutter/material.dart';

import '../../domain/entities/search_result.dart';

/// Tile widget displaying a search result.
class SearchResultTile extends StatelessWidget {
  final SearchResult result;
  final VoidCallback? onTap;

  const SearchResultTile({
    super.key,
    required this.result,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: _getTypeColor(result.type).withAlpha(30),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          _getTypeIcon(result.type),
          color: _getTypeColor(result.type),
          size: 20,
        ),
      ),
      title: Text(
        result.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.preview,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _getTypeColor(result.type).withAlpha(20),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  result.subtitle ?? result.type.displayName,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: _getTypeColor(result.type),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                result.formattedDate,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (result.matchedTerms != null &&
                  result.matchedTerms!.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Matched: ${result.matchedTerms!.join(", ")}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
      isThreeLine: true,
      onTap: onTap,
    );
  }

  IconData _getTypeIcon(SearchResultType type) {
    switch (type) {
      case SearchResultType.card:
        return Icons.note_outlined;
      case SearchResultType.record:
        return Icons.folder_outlined;
      case SearchResultType.lifeLogEntry:
        return Icons.book_outlined;
    }
  }

  Color _getTypeColor(SearchResultType type) {
    switch (type) {
      case SearchResultType.card:
        return Colors.blue;
      case SearchResultType.record:
        return Colors.green;
      case SearchResultType.lifeLogEntry:
        return Colors.purple;
    }
  }
}
