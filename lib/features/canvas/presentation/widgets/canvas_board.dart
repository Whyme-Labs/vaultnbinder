import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../cards/domain/entities/card_entity.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import 'canvas_card.dart';

/// The main canvas board with pan and zoom support.
class CanvasBoard extends ConsumerStatefulWidget {
  final void Function(CardModel card)? onCardTap;
  final void Function(CardModel card)? onCardDoubleTap;

  const CanvasBoard({
    super.key,
    this.onCardTap,
    this.onCardDoubleTap,
  });

  @override
  ConsumerState<CanvasBoard> createState() => _CanvasBoardState();
}

class _CanvasBoardState extends ConsumerState<CanvasBoard> {
  // For tracking drag position
  Offset? _lastFocalPoint;

  @override
  Widget build(BuildContext context) {
    final cardsAsync = ref.watch(cardsWithPositionsProvider);
    final viewState = ref.watch(canvasViewStateProvider);
    final selectedCardId = ref.watch(selectedCardIdProvider);

    return GestureDetector(
      onScaleStart: _onScaleStart,
      onScaleUpdate: _onScaleUpdate,
      onScaleEnd: _onScaleEnd,
      onTap: () {
        // Deselect card when tapping empty space
        ref.read(selectedCardIdProvider.notifier).state = null;
      },
      child: Container(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        child: ClipRect(
          child: cardsAsync.when(
            data: (cards) => _buildCanvas(
              context,
              cards,
              viewState,
              selectedCardId,
            ),
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
            error: (error, stack) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load cards',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error.toString(),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCanvas(
    BuildContext context,
    List<CardWithPositionModel> cards,
    CanvasViewState viewState,
    String? selectedCardId,
  ) {
    if (cards.isEmpty) {
      return _buildEmptyState(context);
    }

    // Sort by z-index
    final sortedCards = List<CardWithPositionModel>.from(cards)
      ..sort((a, b) => a.position.zIndex.compareTo(b.position.zIndex));

    return Transform(
      transform: Matrix4.identity()
        ..translateByDouble(viewState.offsetX, viewState.offsetY, 0, 0)
        ..scaleByDouble(viewState.scale, viewState.scale, 1, 1),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Grid background
          _buildGrid(context),
          // Cards
          ...sortedCards.map((cardWithPos) {
            return CanvasCard(
              key: ValueKey(cardWithPos.card.id),
              card: cardWithPos.card,
              position: cardWithPos.position,
              isSelected: cardWithPos.card.id == selectedCardId,
              onTap: () {
                ref.read(selectedCardIdProvider.notifier).state =
                    cardWithPos.card.id;
                widget.onCardTap?.call(cardWithPos.card);
              },
              onDoubleTap: () {
                widget.onCardDoubleTap?.call(cardWithPos.card);
              },
              onPositionChanged: (newPosition) {
                ref.read(cardNotifierProvider.notifier).updateCardPosition(
                      cardWithPos.card.id,
                      newPosition,
                    );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.dashboard_outlined,
            size: 64,
            color: theme.colorScheme.primary.withAlpha(128),
          ),
          const SizedBox(height: 16),
          Text(
            'Your Canvas is Empty',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(178),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + to capture a thought',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(128),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    // A simple dot grid pattern
    return CustomPaint(
      size: const Size(5000, 5000),
      painter: _GridPainter(
        color: Theme.of(context).colorScheme.outline.withAlpha(25),
      ),
    );
  }

  void _onScaleStart(ScaleStartDetails details) {
    _lastFocalPoint = details.focalPoint;
    ref.read(canvasViewStateProvider.notifier).setIsPanning(true);
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    final viewNotifier = ref.read(canvasViewStateProvider.notifier);
    final viewState = ref.read(canvasViewStateProvider);

    // Handle zoom
    if (details.scale != 1.0) {
      viewNotifier.setScale(viewState.scale * details.scale);
    }

    // Handle pan
    if (_lastFocalPoint != null) {
      final delta = details.focalPoint - _lastFocalPoint!;
      viewNotifier.pan(delta.dx, delta.dy);
    }

    _lastFocalPoint = details.focalPoint;
  }

  void _onScaleEnd(ScaleEndDetails details) {
    _lastFocalPoint = null;
    ref.read(canvasViewStateProvider.notifier).setIsPanning(false);
  }
}

/// Custom painter for grid pattern.
class _GridPainter extends CustomPainter {
  final Color color;
  static const double spacing = 30;
  static const double dotSize = 2;

  _GridPainter({
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotSize / 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) {
    return color != oldDelegate.color;
  }
}
