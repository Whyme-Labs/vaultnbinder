import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../cards/domain/entities/card_entity.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../../cards/presentation/widgets/quick_capture_sheet.dart';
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

    return Stack(
      children: [
        // Main canvas
        GestureDetector(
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
        ),
        // Floating action bar for selected card
        if (selectedCardId != null)
          cardsAsync.whenData((cards) {
            final selectedCard = cards
                .where((c) => c.card.id == selectedCardId)
                .map((c) => c.card)
                .firstOrNull;
            if (selectedCard == null) return const SizedBox.shrink();
            return Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Center(
                child: _buildCardActionBar(context, selectedCard),
              ),
            );
          }).value ?? const SizedBox.shrink(),
      ],
    );
  }

  Widget _buildCardActionBar(BuildContext context, CardModel card) {
    final theme = Theme.of(context);

    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(28),
      color: theme.colorScheme.surface,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: theme.colorScheme.outline.withAlpha(51),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Edit button
            _ActionButton(
              icon: Icons.edit_outlined,
              label: 'Edit',
              onTap: () {
                showEditCardSheet(context, card);
              },
            ),
            const SizedBox(width: 4),
            // Delete button
            _ActionButton(
              icon: Icons.delete_outline,
              label: 'Delete',
              isDestructive: true,
              onTap: () => _showDeleteConfirmation(context, card.id),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String cardId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Card?'),
        content: const Text(
          'This will permanently delete this card. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              Navigator.pop(context);
              ref.read(cardNotifierProvider.notifier).deleteCard(cardId);
              ref.read(selectedCardIdProvider.notifier).state = null;
            },
            child: const Text('Delete'),
          ),
        ],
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
        ..translateByDouble(viewState.offsetX, viewState.offsetY, 0.0, 1.0)
        ..scaleByDouble(viewState.scale, viewState.scale, 1.0, 1.0),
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

/// Action button for the card action bar.
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isDestructive
        ? theme.colorScheme.error
        : theme.colorScheme.onSurface;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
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
