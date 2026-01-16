import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../routing/shell/main_shell.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../widgets/canvas_board.dart';

/// The main Canvas screen.
/// Heritage Archive design - spatial organization of your records.
class CanvasScreen extends ConsumerWidget {
  const CanvasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewState = ref.watch(canvasViewStateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Canvas board (full screen)
          Positioned.fill(
            child: CanvasBoard(
              onCardTap: (card) {
                // Card is selected, show options
              },
              onCardDoubleTap: (card) {
                // Open card editor
                context.push('/card/${card.id}');
              },
            ),
          ),
          // Large title header
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ArchiveHeader(title: 'Canvas'),
          ),
          // Zoom controls - Archive styled
          Positioned(
            right: Spacing.screenPadding,
            bottom: Spacing.screenPadding + 80, // Above floating nav
            child: _ZoomControls(
              scale: viewState.scale,
              onZoomIn: () => ref.read(canvasViewStateProvider.notifier).zoomIn(),
              onZoomOut: () => ref.read(canvasViewStateProvider.notifier).zoomOut(),
              onReset: () => ref.read(canvasViewStateProvider.notifier).reset(),
              isDark: isDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// Archive-styled zoom controls.
class _ZoomControls extends StatelessWidget {
  final double scale;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onReset;
  final bool isDark;

  const _ZoomControls({
    required this.scale,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onReset,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isDark
        ? ArchiveColors.nightParchment.withAlpha(245)
        : ArchiveColors.archiveCream.withAlpha(250);
    final borderColor = isDark ? ArchiveColors.darkBorder : ArchiveColors.warmBorder;
    final textColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withAlpha(60)
                : ArchiveColors.vaultBlack.withAlpha(15),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(Spacing.compact),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ZoomButton(
            icon: PhosphorIconsRegular.plus,
            onPressed: onZoomIn,
            isDark: isDark,
          ),
          const SizedBox(height: Spacing.compact),
          // Scale indicator
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.base,
              vertical: Spacing.compact,
            ),
            decoration: BoxDecoration(
              color: isDark ? ArchiveColors.wornLeather : ArchiveColors.parchment,
              borderRadius: Radii.chipRadius,
            ),
            child: Text(
              '${(scale * 100).round()}%',
              style: AppTypography.mono(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ),
          const SizedBox(height: Spacing.compact),
          _ZoomButton(
            icon: PhosphorIconsRegular.minus,
            onPressed: onZoomOut,
            isDark: isDark,
          ),
          const SizedBox(height: Spacing.compact),
          Container(
            width: 28,
            height: 1,
            color: borderColor,
          ),
          const SizedBox(height: Spacing.compact),
          _ZoomButton(
            icon: PhosphorIconsRegular.arrowsIn,
            onPressed: onReset,
            isDark: isDark,
            tooltip: 'Reset view',
          ),
        ],
      ),
    );
  }
}

/// Individual zoom button with Archive styling.
class _ZoomButton extends StatelessWidget {
  final PhosphorIconData icon;
  final VoidCallback onPressed;
  final bool isDark;
  final String? tooltip;

  const _ZoomButton({
    required this.icon,
    required this.onPressed,
    required this.isDark,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final hoverColor = isDark ? ArchiveColors.wornLeather : ArchiveColors.parchment;

    Widget button = Material(
      color: Colors.transparent,
      borderRadius: Radii.buttonRadius,
      child: InkWell(
        onTap: onPressed,
        borderRadius: Radii.buttonRadius,
        hoverColor: hoverColor,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: Radii.buttonRadius,
          ),
          child: Center(
            child: PhosphorIcon(
              icon,
              size: 18,
              color: iconColor.withAlpha(200),
            ),
          ),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(
        message: tooltip!,
        child: button,
      );
    }
    return button;
  }
}
