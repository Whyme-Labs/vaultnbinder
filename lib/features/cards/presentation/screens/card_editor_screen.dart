import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/card_entity.dart';
import '../providers/card_providers.dart';

/// Screen for editing a card.
class CardEditorScreen extends ConsumerStatefulWidget {
  final String? cardId;

  const CardEditorScreen({
    super.key,
    this.cardId,
  });

  @override
  ConsumerState<CardEditorScreen> createState() => _CardEditorScreenState();
}

class _CardEditorScreenState extends ConsumerState<CardEditorScreen> {
  final _contentController = TextEditingController();
  final _focusNode = FocusNode();
  CardType _selectedType = CardType.text;
  bool _isLoading = false;
  bool _hasChanges = false;
  CardModel? _existingCard;

  bool get isNewCard => widget.cardId == null;

  @override
  void initState() {
    super.initState();
    _contentController.addListener(_onContentChanged);
    if (!isNewCard) {
      _loadCard();
    } else {
      // Focus the text field for new cards
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _focusNode.requestFocus();
      });
    }
  }

  Future<void> _loadCard() async {
    setState(() => _isLoading = true);
    try {
      final card = await ref.read(cardByIdProvider(widget.cardId!).future);
      if (card != null && mounted) {
        setState(() {
          _existingCard = card;
          _contentController.text = card.content;
          _selectedType = card.cardType;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load card: $e')),
        );
      }
    }
  }

  void _onContentChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  @override
  void dispose() {
    _contentController.removeListener(_onContentChanged);
    _contentController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldDiscard = await _showDiscardDialog();
        if (shouldDiscard && context.mounted) {
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isNewCard ? 'New Card' : 'Edit Card'),
          actions: [
            if (!isNewCard && _existingCard != null)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: _deleteCard,
              ),
            TextButton(
              onPressed: _hasChanges || isNewCard ? _saveCard : null,
              child: const Text('Save'),
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Card type selector
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: CardType.values.map((type) {
                          final isSelected = type == _selectedType;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              selected: isSelected,
                              label: Text(_getTypeName(type)),
                              avatar: Icon(
                                _getTypeIcon(type),
                                size: 16,
                              ),
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() {
                                    _selectedType = type;
                                    _hasChanges = true;
                                  });
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  // Content editor
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: TextField(
                        controller: _contentController,
                        focusNode: _focusNode,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        decoration: InputDecoration(
                          hintText: _getHintText(),
                          border: InputBorder.none,
                        ),
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<bool> _showDiscardDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Discard changes?'),
            content: const Text(
              'You have unsaved changes. Are you sure you want to discard them?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Discard'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _saveCard() async {
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Card content cannot be empty')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (isNewCard) {
        // Create new card
        await ref.read(cardNotifierProvider.notifier).createCard(
              CreateCardInput(
                content: content,
                cardType: _selectedType,
              ),
            );
      } else {
        // Update existing card
        await ref.read(cardNotifierProvider.notifier).updateCard(
              widget.cardId!,
              UpdateCardInput(
                content: content,
                cardType: _selectedType,
              ),
            );
      }

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save card: $e')),
        );
      }
    }
  }

  Future<void> _deleteCard() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete card?'),
        content: const Text(
          'This action cannot be undone. The card will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      try {
        await ref.read(cardNotifierProvider.notifier).deleteCard(widget.cardId!);
        if (mounted) {
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete card: $e')),
          );
        }
      }
    }
  }

  String _getTypeName(CardType type) {
    switch (type) {
      case CardType.text:
        return 'Text';
      case CardType.voiceMemo:
        return 'Voice';
      case CardType.photo:
        return 'Photo';
      case CardType.checklist:
        return 'Checklist';
      case CardType.sketch:
        return 'Sketch';
    }
  }

  IconData _getTypeIcon(CardType type) {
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

  String _getHintText() {
    switch (_selectedType) {
      case CardType.text:
        return 'What\'s on your mind?';
      case CardType.voiceMemo:
        return 'Voice memo transcription...';
      case CardType.photo:
        return 'Photo caption...';
      case CardType.checklist:
        return 'Enter checklist items...';
      case CardType.sketch:
        return 'Sketch notes...';
    }
  }
}
