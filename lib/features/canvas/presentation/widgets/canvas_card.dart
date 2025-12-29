import 'package:flutter/material.dart';

import '../../../cards/domain/entities/card_entity.dart';

/// A card widget displayed on the canvas.
class CanvasCard extends StatelessWidget {
  final CardModel card;
  final CanvasPositionModel position;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final void Function(CanvasPositionModel)? onPositionChanged;
  final void Function(CanvasPositionModel)? onResized;

  const CanvasCard({
    super.key,
    required this.card,
    required this.position,
    this.isSelected = false,
    this.onTap,
    this.onDoubleTap,
    this.onPositionChanged,
    this.onResized,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Positioned(
      left: position.x,
      top: position.y,
      child: GestureDetector(
        onTap: onTap,
        onDoubleTap: onDoubleTap,
        onPanUpdate: (details) {
          if (onPositionChanged != null) {
            onPositionChanged!(CanvasPositionModel(
              x: position.x + details.delta.dx,
              y: position.y + details.delta.dy,
              width: position.width,
              height: position.height,
              zIndex: position.zIndex,
            ));
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: position.width,
          constraints: BoxConstraints(
            minHeight: 80,
            maxHeight: position.height ?? 300,
          ),
          decoration: BoxDecoration(
            color: _getCardColor(colorScheme),
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(
                    color: colorScheme.primary,
                    width: 2,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(isSelected ? 38 : 20),
                blurRadius: isSelected ? 12 : 8,
                offset: Offset(0, isSelected ? 4 : 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Card type indicator
                _buildTypeIndicator(colorScheme),
                // Content
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: _buildContent(theme),
                  ),
                ),
                // Filing status indicator
                if (card.filingStatus != FilingStatus.unfiled)
                  _buildStatusIndicator(colorScheme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeIndicator(ColorScheme colorScheme) {
    if (card.cardType == CardType.text) {
      return const SizedBox.shrink();
    }

    IconData icon;
    switch (card.cardType) {
      case CardType.voiceMemo:
        icon = Icons.mic;
        break;
      case CardType.photo:
        icon = Icons.image;
        break;
      case CardType.checklist:
        icon = Icons.checklist;
        break;
      case CardType.sketch:
        icon = Icons.brush;
        break;
      case CardType.text:
        icon = Icons.text_fields;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withAlpha(128),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 4),
          Text(
            _getCardTypeName(card.cardType),
            style: TextStyle(
              fontSize: 11,
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
    return Text(
      card.content.isEmpty ? 'Empty card' : card.content,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: card.content.isEmpty
            ? theme.colorScheme.onSurface.withAlpha(128)
            : null,
      ),
      maxLines: 8,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildStatusIndicator(ColorScheme colorScheme) {
    Color color;
    IconData icon;
    String label;

    switch (card.filingStatus) {
      case FilingStatus.filed:
        color = Colors.green;
        icon = Icons.check_circle;
        label = 'Filed';
        break;
      case FilingStatus.dismissed:
        color = Colors.grey;
        icon = Icons.remove_circle;
        label = 'Dismissed';
        break;
      case FilingStatus.unfiled:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getCardColor(ColorScheme colorScheme) {
    switch (card.cardType) {
      case CardType.voiceMemo:
        return colorScheme.tertiaryContainer.withAlpha(76);
      case CardType.photo:
        return colorScheme.secondaryContainer.withAlpha(76);
      case CardType.checklist:
        return colorScheme.primaryContainer.withAlpha(76);
      case CardType.sketch:
        return colorScheme.errorContainer.withAlpha(51);
      case CardType.text:
        return colorScheme.surface;
    }
  }

  String _getCardTypeName(CardType type) {
    switch (type) {
      case CardType.voiceMemo:
        return 'Voice';
      case CardType.photo:
        return 'Photo';
      case CardType.checklist:
        return 'Checklist';
      case CardType.sketch:
        return 'Sketch';
      case CardType.text:
        return 'Text';
    }
  }
}
