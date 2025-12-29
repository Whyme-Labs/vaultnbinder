import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/life_log_entry.dart';

/// Card widget displaying a life log entry summary.
class EntryCard extends StatelessWidget {
  final LifeLogEntryModel entry;
  final VoidCallback? onTap;

  const EntryCard({
    super.key,
    required this.entry,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row with type badge and time
              Row(
                children: [
                  _buildTypeBadge(theme, entry.entryType),
                  const SizedBox(width: 8),
                  if (entry.mood != null) ...[
                    Text(
                      entry.mood!.emoji,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 8),
                  ],
                  const Spacer(),
                  Text(
                    DateFormat.jm().format(entry.createdAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Title
              Text(
                entry.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              // Content preview
              Text(
                entry.preview,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              // Tags and location
              if (entry.hasTags || entry.hasLocation) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (entry.hasLocation) ...[
                      Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          entry.location!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    if (entry.hasTags)
                      Expanded(
                        child: Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: entry.tags.take(3).map((tag) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '#$tag',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeBadge(ThemeData theme, LifeLogEntryType type) {
    final color = _getTypeColor(type);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getTypeIcon(type),
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            type.displayName,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getTypeIcon(LifeLogEntryType type) {
    switch (type) {
      case LifeLogEntryType.diary:
        return Icons.book_outlined;
      case LifeLogEntryType.event:
        return Icons.event_outlined;
      case LifeLogEntryType.milestone:
        return Icons.flag_outlined;
      case LifeLogEntryType.memory:
        return Icons.photo_camera_outlined;
    }
  }

  Color _getTypeColor(LifeLogEntryType type) {
    switch (type) {
      case LifeLogEntryType.diary:
        return Colors.blue;
      case LifeLogEntryType.event:
        return Colors.orange;
      case LifeLogEntryType.milestone:
        return Colors.purple;
      case LifeLogEntryType.memory:
        return Colors.pink;
    }
  }
}
