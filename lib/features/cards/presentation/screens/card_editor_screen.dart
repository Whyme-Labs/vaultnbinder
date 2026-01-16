import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/card_entity.dart';
import '../providers/card_providers.dart';

/// Screen for editing a card.
///
/// Supports optional life log mode which adds date, mood, location, and tags.
class CardEditorScreen extends ConsumerStatefulWidget {
  final String? cardId;
  final bool initialLifeLogMode;
  final DateTime? initialDate;

  const CardEditorScreen({
    super.key,
    this.cardId,
    this.initialLifeLogMode = false,
    this.initialDate,
  });

  @override
  ConsumerState<CardEditorScreen> createState() => _CardEditorScreenState();
}

class _CardEditorScreenState extends ConsumerState<CardEditorScreen> {
  final _contentController = TextEditingController();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _tagController = TextEditingController();
  final _focusNode = FocusNode();

  CardType _selectedType = CardType.text;
  bool _isLoading = false;
  bool _hasChanges = false;
  CardModel? _existingCard;

  // Life log state
  bool _isLifeLogMode = false;
  DateTime _logDate = DateTime.now();
  Mood? _selectedMood;
  LifeLogCategory _selectedCategory = LifeLogCategory.diary;
  List<String> _tags = [];

  bool get isNewCard => widget.cardId == null;

  @override
  void initState() {
    super.initState();
    _contentController.addListener(_onContentChanged);
    _titleController.addListener(_onContentChanged);
    _locationController.addListener(_onContentChanged);

    // Initialize with provided life log settings
    _isLifeLogMode = widget.initialLifeLogMode;
    if (widget.initialDate != null) {
      _logDate = widget.initialDate!;
    }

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

          // Always load title
          _titleController.text = card.logTitle ?? '';

          // Load life log fields
          if (card.isLogged) {
            _isLifeLogMode = true;
            _logDate = card.loggedAt!;
            _locationController.text = card.location ?? '';
            _selectedMood = card.mood;
            _tags = List.from(card.tags);
            _selectedCategory = card.logCategory ?? LifeLogCategory.diary;
          }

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
    _titleController.removeListener(_onContentChanged);
    _locationController.removeListener(_onContentChanged);
    _contentController.dispose();
    _titleController.dispose();
    _locationController.dispose();
    _tagController.dispose();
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
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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

                    // Life Log toggle
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.book_outlined,
                            size: 20,
                            color: _isLifeLogMode
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Add to Life Log',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: _isLifeLogMode
                                  ? theme.colorScheme.primary
                                  : null,
                            ),
                          ),
                          const Spacer(),
                          Switch(
                            value: _isLifeLogMode,
                            onChanged: (value) {
                              setState(() {
                                _isLifeLogMode = value;
                                _hasChanges = true;
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    // Life Log fields (shown when toggle is on)
                    const Divider(height: 1),

                    // Title field (always visible)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: TextField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          hintText: 'Title (optional)',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    // Content editor
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: TextField(
                        controller: _contentController,
                        focusNode: _focusNode,
                        maxLines: null,
                        minLines: 6,
                        textAlignVertical: TextAlignVertical.top,
                        decoration: InputDecoration(
                          hintText: _getHintText(),
                          border: InputBorder.none,
                        ),
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),

                    // Life Log section (when enabled)
                    if (_isLifeLogMode) ...[
                      const Divider(height: 1),
                      _buildLifeLogFields(theme),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildLifeLogFields(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date picker
          InkWell(
            onTap: _selectDate,
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Date',
                prefixIcon: Icon(Icons.calendar_today),
                border: OutlineInputBorder(),
              ),
              child: Text(_formatDate(_logDate)),
            ),
          ),
          const SizedBox(height: 16),

          // Category selector
          Text('Category', style: theme.textTheme.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: LifeLogCategory.values.map((category) {
              final isSelected = category == _selectedCategory;
              return FilterChip(
                selected: isSelected,
                label: Text(category.displayName),
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _selectedCategory = category;
                      _hasChanges = true;
                    });
                  }
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Mood selector
          Text('Mood (optional)', style: theme.textTheme.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: Mood.values.map((mood) {
              final isSelected = mood == _selectedMood;
              return FilterChip(
                selected: isSelected,
                label: Text('${mood.emoji} ${mood.displayName}'),
                onSelected: (selected) {
                  setState(() {
                    _selectedMood = selected ? mood : null;
                    _hasChanges = true;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Location field
          TextField(
            controller: _locationController,
            decoration: const InputDecoration(
              labelText: 'Location (optional)',
              prefixIcon: Icon(Icons.location_on_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          // Tags
          Text('Tags', style: theme.textTheme.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._tags.map((tag) => Chip(
                label: Text(tag),
                onDeleted: () {
                  setState(() {
                    _tags.remove(tag);
                    _hasChanges = true;
                  });
                },
              )),
              SizedBox(
                width: 120,
                child: TextField(
                  controller: _tagController,
                  decoration: const InputDecoration(
                    hintText: 'Add tag',
                    isDense: true,
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  ),
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty && !_tags.contains(value.trim())) {
                      setState(() {
                        _tags.add(value.trim());
                        _tagController.clear();
                        _hasChanges = true;
                      });
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _logDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _logDate = picked;
        _hasChanges = true;
      });
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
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
      final title = _titleController.text.trim();

      if (isNewCard) {
        // Create new card
        await ref.read(cardNotifierProvider.notifier).createCard(
              CreateCardInput(
                content: content,
                cardType: _selectedType,
                // Title is always saved
                logTitle: title.isNotEmpty ? title : null,
                // Life log fields (only when toggle is on)
                loggedAt: _isLifeLogMode ? _logDate : null,
                location: _isLifeLogMode && _locationController.text.trim().isNotEmpty
                    ? _locationController.text.trim()
                    : null,
                mood: _isLifeLogMode ? _selectedMood : null,
                tags: _isLifeLogMode ? _tags : [],
                logCategory: _isLifeLogMode ? _selectedCategory : null,
              ),
            );
      } else {
        // Update existing card
        await ref.read(cardNotifierProvider.notifier).updateCard(
              widget.cardId!,
              UpdateCardInput(
                content: content,
                cardType: _selectedType,
                // Title is always saved
                logTitle: title.isNotEmpty ? title : null,
                clearLogTitle: title.isEmpty && _existingCard?.logTitle != null,
                // Life log fields
                loggedAt: _isLifeLogMode ? _logDate : null,
                clearLoggedAt: !_isLifeLogMode && _existingCard?.isLogged == true,
                location: _isLifeLogMode && _locationController.text.trim().isNotEmpty
                    ? _locationController.text.trim()
                    : null,
                clearLocation: (!_isLifeLogMode || _locationController.text.trim().isEmpty)
                    && _existingCard?.location != null,
                mood: _isLifeLogMode ? _selectedMood : null,
                clearMood: !_isLifeLogMode && _existingCard?.mood != null,
                tags: _isLifeLogMode ? _tags : [],
                logCategory: _isLifeLogMode ? _selectedCategory : null,
                clearLogCategory: !_isLifeLogMode && _existingCard?.logCategory != null,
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
