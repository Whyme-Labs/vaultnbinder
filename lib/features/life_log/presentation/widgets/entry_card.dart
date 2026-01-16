import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../cards/domain/entities/card_entity.dart';

/// Card widget displaying a logged card (life log entry) summary.
/// Heritage Archive design - warm, distinctive entry cards.
class EntryCard extends StatelessWidget {
  final CardModel card;
  final VoidCallback? onTap;

  const EntryCard({
    super.key,
    required this.card,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? ArchiveColors.nightParchment : ArchiveColors.archiveCream;
    final borderColor = isDark ? ArchiveColors.darkBorder : ArchiveColors.warmBorder;
    final textColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final mutedColor = isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(153);

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: Radii.cardRadius,
        border: Border.all(color: borderColor, width: 1),
        boxShadow: isDark ? Shadows.subtleDark : Shadows.subtle,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: Radii.cardRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: Radii.cardRadius,
          child: Padding(
            padding: const EdgeInsets.all(Spacing.base),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row with category badge and time
                Row(
                  children: [
                    if (card.logCategory != null)
                      _buildCategoryBadge(card.logCategory!, isDark),
                    if (card.logCategory != null) const SizedBox(width: Spacing.compact),
                    if (card.mood != null) ...[
                      _buildMoodBadge(card.mood!, isDark),
                      const SizedBox(width: Spacing.compact),
                    ],
                    const Spacer(),
                    if (card.loggedAt != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PhosphorIcon(
                            PhosphorIconsRegular.clock,
                            size: 14,
                            color: mutedColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            DateFormat.jm().format(card.loggedAt!),
                            style: AppTypography.caption(color: mutedColor),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: Spacing.base),
                // Title with serif typography
                Text(
                  card.displayTitle,
                  style: AppTypography.titleMedium(color: textColor),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                // Content preview
                if (card.logTitle != null || card.content.contains('\n')) ...[
                  const SizedBox(height: Spacing.compact),
                  Text(
                    _getContentPreview(card),
                    style: AppTypography.bodyMedium(color: mutedColor),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                // Tags and location
                if (card.hasTags || card.hasLocation) ...[
                  const SizedBox(height: Spacing.base),
                  Row(
                    children: [
                      if (card.hasLocation) ...[
                        PhosphorIcon(
                          PhosphorIconsRegular.mapPin,
                          size: 14,
                          color: mutedColor,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            card.location!,
                            style: AppTypography.caption(color: mutedColor),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: Spacing.base),
                      ],
                      if (card.hasTags)
                        Expanded(
                          child: Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: card.tags.take(3).map((tag) {
                              return _buildTagChip(tag, isDark);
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
      ),
    );
  }

  Widget _buildCategoryBadge(LifeLogCategory category, bool isDark) {
    final color = _getCategoryColor(category);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: Radii.chipRadius,
        border: Border.all(color: color.withAlpha(50), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(
            _getCategoryIcon(category),
            size: 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            category.displayName,
            style: AppTypography.sans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodBadge(Mood mood, bool isDark) {
    final color = MoodColors.fromMood(mood);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: Radii.chipRadius,
        border: Border.all(color: color.withAlpha(40), width: 1),
      ),
      child: Text(
        mood.emoji,
        style: const TextStyle(fontSize: 14),
      ),
    );
  }

  Widget _buildTagChip(String tag, bool isDark) {
    final brass = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final backgroundColor = isDark ? ArchiveColors.wornLeather : ArchiveColors.parchment;
    final textColor = brass.withAlpha(200);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '#$tag',
        style: AppTypography.sans(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }

  PhosphorIconData _getCategoryIcon(LifeLogCategory category) {
    switch (category) {
      case LifeLogCategory.diary:
        return PhosphorIconsRegular.bookOpen;
      case LifeLogCategory.event:
        return PhosphorIconsRegular.calendarCheck;
      case LifeLogCategory.milestone:
        return PhosphorIconsRegular.flag;
      case LifeLogCategory.memory:
        return PhosphorIconsRegular.camera;
    }
  }

  Color _getCategoryColor(LifeLogCategory category) {
    switch (category) {
      case LifeLogCategory.diary:
        return LifeLogColors.diary;
      case LifeLogCategory.event:
        return LifeLogColors.event;
      case LifeLogCategory.milestone:
        return LifeLogColors.milestone;
      case LifeLogCategory.memory:
        return LifeLogColors.memory;
    }
  }

  /// Get content preview - if no explicit title, skip the first line (it's shown as title).
  String _getContentPreview(CardModel card) {
    if (card.logTitle != null) {
      return card.preview;
    }
    final lines = card.content.split('\n');
    if (lines.length <= 1) return '';
    final rest = lines.skip(1).join('\n').trim();
    if (rest.length <= 100) return rest;
    return '${rest.substring(0, 100)}...';
  }
}
