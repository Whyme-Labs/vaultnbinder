import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../theme/design_tokens.dart';

/// Reusable components for the Heritage Archive design system.

// =============================================================================
// SECTION HEADER
// =============================================================================

/// A section header with optional action button.
class ArchiveSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  final EdgeInsets padding;

  const ArchiveSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.padding = const EdgeInsets.symmetric(
      horizontal: Spacing.screenPadding,
      vertical: Spacing.base,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final subtitleColor = isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(153);

    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleLarge(color: titleColor),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppTypography.caption(color: subtitleColor),
                  ),
                ],
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

// =============================================================================
// EMPTY STATE
// =============================================================================

/// An elegant empty state with illustration placeholder.
class ArchiveEmptyState extends StatelessWidget {
  final PhosphorIconData icon;
  final String title;
  final String? subtitle;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;

  const ArchiveEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.buttonLabel,
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final titleColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final subtitleColor = isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(128);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.spacious),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon in decorative container
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: iconColor.withAlpha(20),
                shape: BoxShape.circle,
                border: Border.all(
                  color: iconColor.withAlpha(40),
                  width: 2,
                ),
              ),
              child: Center(
                child: PhosphorIcon(
                  icon,
                  size: 40,
                  color: iconColor,
                ),
              ),
            ),
            const SizedBox(height: Spacing.comfortable),
            // Title
            Text(
              title,
              style: AppTypography.headline(color: titleColor),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: Spacing.compact),
              Text(
                subtitle!,
                style: AppTypography.bodyMedium(color: subtitleColor),
                textAlign: TextAlign.center,
              ),
            ],
            if (buttonLabel != null && onButtonPressed != null) ...[
              const SizedBox(height: Spacing.comfortable),
              FilledButton.icon(
                onPressed: onButtonPressed,
                icon: const PhosphorIcon(PhosphorIconsRegular.plus, size: 18),
                label: Text(buttonLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// ARCHIVE CARD
// =============================================================================

/// A styled card following the Heritage Archive design.
class ArchiveCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsets padding;
  final bool isSelected;

  const ArchiveCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding = const EdgeInsets.all(Spacing.base),
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? ArchiveColors.nightParchment : ArchiveColors.archiveCream;
    final borderColor = isSelected
        ? (isDark ? ArchiveColors.agedBrass : ArchiveColors.brass)
        : (isDark ? ArchiveColors.darkBorder : ArchiveColors.warmBorder);
    final shadows = isSelected
        ? (isDark ? Shadows.elevatedDark : Shadows.elevated)
        : (isDark ? Shadows.subtleDark : Shadows.subtle);

    return AnimatedContainer(
      duration: AppDurations.quick,
      curve: AppCurves.easeOut,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: Radii.cardRadius,
        border: Border.all(
          color: borderColor,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: shadows,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: Radii.cardRadius,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: Radii.cardRadius,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// TYPE BADGE
// =============================================================================

/// A colored badge for record/card types.
class ArchiveTypeBadge extends StatelessWidget {
  final PhosphorIconData icon;
  final String label;
  final Color color;
  final Color? backgroundColor;
  final bool compact;

  const ArchiveTypeBadge({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    this.backgroundColor,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? color.withAlpha(30);
    final borderColor = color.withAlpha(60);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: Radii.chipRadius,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(
            icon,
            size: compact ? 12 : 14,
            color: color,
          ),
          SizedBox(width: compact ? 3 : 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.sansFamily,
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.w600,
              color: color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// TAG CHIP
// =============================================================================

/// A hashtag-styled chip for tags.
class ArchiveTagChip extends StatelessWidget {
  final String tag;
  final VoidCallback? onTap;
  final bool isSelected;

  const ArchiveTagChip({
    super.key,
    required this.tag,
    this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final brass = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final backgroundColor = isSelected
        ? brass.withAlpha(30)
        : (isDark ? ArchiveColors.wornLeather : ArchiveColors.parchment);
    final textColor = isSelected
        ? brass
        : (isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack).withAlpha(178);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: isSelected ? Border.all(color: brass.withAlpha(76)) : null,
        ),
        child: Text(
          '#$tag',
          style: TextStyle(
            fontFamily: AppTypography.sansFamily,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// ICON BUTTON
// =============================================================================

/// A styled icon button for the app bar.
class ArchiveIconButton extends StatelessWidget {
  final PhosphorIconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool isActive;

  const ArchiveIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final inactiveColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;

    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: PhosphorIcon(
        icon,
        size: 22,
        color: isActive ? activeColor : inactiveColor.withAlpha(178),
      ),
    );
  }
}

// =============================================================================
// DIVIDER
// =============================================================================

/// A subtle section divider.
class ArchiveDivider extends StatelessWidget {
  final double height;
  final bool fullWidth;

  const ArchiveDivider({
    super.key,
    this.height = 1,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? ArchiveColors.darkBorder : ArchiveColors.warmBorder;

    return Container(
      height: height,
      margin: fullWidth ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: Spacing.screenPadding),
      color: color,
    );
  }
}

// =============================================================================
// LOADING STATE
// =============================================================================

/// A styled loading indicator.
class ArchiveLoadingState extends StatelessWidget {
  final String? message;

  const ArchiveLoadingState({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final brassColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final textColor = isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(153);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation(brassColor),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: Spacing.base),
            Text(
              message!,
              style: AppTypography.bodyMedium(color: textColor),
            ),
          ],
        ],
      ),
    );
  }
}

// =============================================================================
// BOTTOM SHEET HANDLE
// =============================================================================

/// A styled drag handle for bottom sheets.
class ArchiveSheetHandle extends StatelessWidget {
  const ArchiveSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? ArchiveColors.darkBorder : ArchiveColors.warmBorder;

    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 12, bottom: 8),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
