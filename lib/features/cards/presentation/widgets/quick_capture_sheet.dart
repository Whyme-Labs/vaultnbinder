import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _titleFocusNode = FocusNode();
  late CardType _selectedType;
  bool _isSaving = false;
  bool _addToLifeLog = false;

  bool get _isEditMode => widget.cardToEdit != null;

  @override
  void initState() {
    super.initState();
    // Initialize with existing card data if editing
    if (widget.cardToEdit != null) {
      _titleController.text = widget.cardToEdit!.logTitle ?? '';
      _contentController.text = widget.cardToEdit!.content;
      _selectedType = widget.cardToEdit!.cardType;
      _addToLifeLog = widget.cardToEdit!.isLogged;
    } else {
      _selectedType = CardType.text;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _titleFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _titleFocusNode.dispose();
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
            // Title input
            TextField(
              controller: _titleController,
              focusNode: _titleFocusNode,
              decoration: InputDecoration(
                hintText: 'Title (optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            // Content input
            TextField(
              controller: _contentController,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: _isEditMode ? 'Edit your thought...' : 'What\'s on your mind?',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest,
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _saveCard(),
            ),
            const SizedBox(height: 12),
            // Add to Life Log toggle
            InkWell(
              onTap: () => setState(() => _addToLifeLog = !_addToLifeLog),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      _addToLifeLog ? Icons.book : Icons.book_outlined,
                      size: 20,
                      color: _addToLifeLog
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Add to Life Log',
                      style: TextStyle(
                        color: _addToLifeLog
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: _addToLifeLog ? FontWeight.w600 : null,
                      ),
                    ),
                    const Spacer(),
                    Switch(
                      value: _addToLifeLog,
                      onChanged: (v) => setState(() => _addToLifeLog = v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Save button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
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
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveCard() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (_isEditMode) {
        // Update existing card
        final card = widget.cardToEdit!;
        final wasLogged = card.isLogged;
        await ref.read(cardNotifierProvider.notifier).updateCard(
              card.id,
              UpdateCardInput(
                content: content,
                cardType: _selectedType,
                // Title is always saved
                logTitle: title.isNotEmpty ? title : null,
                clearLogTitle: title.isEmpty && card.logTitle != null,
                // Life log fields - use card's createdAt as default loggedAt date
                loggedAt: _addToLifeLog ? (card.loggedAt ?? card.createdAt) : null,
                clearLoggedAt: !_addToLifeLog && wasLogged,
                logCategory: _addToLifeLog ? (card.logCategory ?? LifeLogCategory.diary) : null,
                clearLogCategory: !_addToLifeLog && wasLogged,
              ),
            );
      } else {
        // Create new card
        await ref.read(cardNotifierProvider.notifier).createCard(
              CreateCardInput(
                content: content,
                cardType: _selectedType,
                // Title is always saved
                logTitle: title.isNotEmpty ? title : null,
                // Add to life log if toggled
                loggedAt: _addToLifeLog ? DateTime.now() : null,
                logCategory: _addToLifeLog ? LifeLogCategory.diary : null,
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
