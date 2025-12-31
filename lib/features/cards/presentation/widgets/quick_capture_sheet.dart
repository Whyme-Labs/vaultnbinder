import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/card_entity.dart';
import '../providers/card_providers.dart';

/// Quick capture bottom sheet for rapidly adding or editing cards.
class QuickCaptureSheet extends ConsumerStatefulWidget {
  /// If provided, the sheet will be in edit mode for this card.
  final CardModel? cardToEdit;

  const QuickCaptureSheet({super.key, this.cardToEdit});

  @override
  ConsumerState<QuickCaptureSheet> createState() => _QuickCaptureSheetState();
}

class _QuickCaptureSheetState extends ConsumerState<QuickCaptureSheet> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  late CardType _selectedType;
  bool _isSaving = false;

  bool get _isEditMode => widget.cardToEdit != null;

  @override
  void initState() {
    super.initState();
    // Initialize with existing card data if editing
    if (widget.cardToEdit != null) {
      _controller.text = widget.cardToEdit!.content;
      _selectedType = widget.cardToEdit!.cardType;
    } else {
      _selectedType = CardType.text;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline.withAlpha(76),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Type selector
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: CardType.values.map((type) {
                  final isSelected = type == _selectedType;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _TypeChip(
                      type: type,
                      isSelected: isSelected,
                      onTap: () {
                        setState(() => _selectedType = type);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            // Text input
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: _isEditMode ? 'Edit your thought...' : 'Capture your thought...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest,
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _saveCard(),
            ),
            const SizedBox(height: 16),
            // Actions
            Row(
              children: [
                // Expand to full editor
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    if (_isEditMode) {
                      context.push('/card/${widget.cardToEdit!.id}');
                    } else {
                      context.push('/card/new');
                    }
                  },
                  icon: const Icon(Icons.open_in_full, size: 18),
                  label: const Text('Expand'),
                ),
                const Spacer(),
                // Save button
                FilledButton.icon(
                  onPressed: _isSaving ? null : _saveCard,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.check, size: 18),
                  label: Text(_isEditMode ? 'Update' : 'Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveCard() async {
    final content = _controller.text.trim();
    if (content.isEmpty) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (_isEditMode) {
        // Update existing card
        await ref.read(cardNotifierProvider.notifier).updateCard(
              widget.cardToEdit!.id,
              UpdateCardInput(
                content: content,
                cardType: _selectedType,
              ),
            );
      } else {
        // Create new card
        await ref.read(cardNotifierProvider.notifier).createCard(
              CreateCardInput(
                content: content,
                cardType: _selectedType,
              ),
            );
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to ${_isEditMode ? 'update' : 'save'}: $e')),
        );
      }
    }
  }
}

class _TypeChip extends StatelessWidget {
  final CardType type;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.type,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? colorScheme.primary : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getIcon(),
              size: 16,
              color: isSelected
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              _getName(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon() {
    switch (type) {
      case CardType.text:
        return Icons.text_fields;
      case CardType.voiceMemo:
        return Icons.mic;
      case CardType.photo:
        return Icons.image;
      case CardType.checklist:
        return Icons.checklist;
      case CardType.sketch:
        return Icons.brush;
    }
  }

  String _getName() {
    switch (type) {
      case CardType.text:
        return 'Text';
      case CardType.voiceMemo:
        return 'Voice';
      case CardType.photo:
        return 'Photo';
      case CardType.checklist:
        return 'List';
      case CardType.sketch:
        return 'Sketch';
    }
  }
}

/// Show the quick capture sheet for creating a new card.
void showQuickCaptureSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => const QuickCaptureSheet(),
  );
}

/// Show the quick capture sheet for editing an existing card.
void showEditCardSheet(BuildContext context, CardModel card) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => QuickCaptureSheet(cardToEdit: card),
  );
}
