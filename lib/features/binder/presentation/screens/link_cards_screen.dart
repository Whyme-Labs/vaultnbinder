import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../cards/domain/entities/card_entity.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../../domain/entities/record_entity.dart';
import '../providers/record_providers.dart';

/// Screen for linking cards to a record.
class LinkCardsScreen extends ConsumerStatefulWidget {
  final String recordId;

  const LinkCardsScreen({super.key, required this.recordId});

  @override
  ConsumerState<LinkCardsScreen> createState() => _LinkCardsScreenState();
}

class _LinkCardsScreenState extends ConsumerState<LinkCardsScreen> {
  final Set<String> _selectedCardIds = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadExistingLinks();
  }

  Future<void> _loadExistingLinks() async {
    final links = await ref.read(linksForRecordProvider(widget.recordId).future);
    setState(() {
      _selectedCardIds.addAll(links.map((l) => l.cardId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recordAsync = ref.watch(recordByIdProvider(widget.recordId));
    final cardsAsync = ref.watch(allCardsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Link Cards'),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveLinks,
            child: const Text('Done'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Record info header
          recordAsync.when(
            data: (record) {
              if (record == null) return const SizedBox.shrink();
              return Container(
                padding: const EdgeInsets.all(16),
                color: theme.colorScheme.surfaceContainerHighest,
                child: Row(
                  children: [
                    Icon(
                      _getTypeIcon(record.recordType),
                      color: _getTypeColor(record.recordType),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            record.label,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            record.recordType.singularName,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${_selectedCardIds.length} selected',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const Divider(height: 1),
          // Cards list
          Expanded(
            child: cardsAsync.when(
              data: (cards) {
                if (cards.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.note_outlined,
                          size: 64,
                          color: theme.colorScheme.primary.withAlpha(128),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No Cards Yet',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Create some cards first to link them here',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: cards.length,
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    final isSelected = _selectedCardIds.contains(card.id);

                    return _CardTile(
                      card: card,
                      isSelected: isSelected,
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedCardIds.remove(card.id);
                          } else {
                            _selectedCardIds.add(card.id);
                          }
                        });
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Text('Failed to load cards: $error'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveLinks() async {
    setState(() => _isLoading = true);

    try {
      final notifier = ref.read(recordNotifierProvider.notifier);

      // Get current links
      final currentLinks = await ref.read(linksForRecordProvider(widget.recordId).future);
      final currentCardIds = currentLinks.map((l) => l.cardId).toSet();

      // Find cards to link and unlink
      final toLink = _selectedCardIds.difference(currentCardIds);
      final toUnlink = currentCardIds.difference(_selectedCardIds);

      // Unlink removed cards
      for (final cardId in toUnlink) {
        final link = currentLinks.firstWhere((l) => l.cardId == cardId);
        await notifier.unlinkCardFromRecord(link.id);
      }

      // Link new cards
      for (final cardId in toLink) {
        await notifier.linkCardToRecord(
          cardId: cardId,
          recordId: widget.recordId,
        );
      }

      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save links: $e')),
        );
      }
    }
  }

  IconData _getTypeIcon(RecordType type) {
    switch (type) {
      case RecordType.asset: return Icons.account_balance_wallet;
      case RecordType.liability: return Icons.credit_card;
      case RecordType.coverage: return Icons.shield;
      case RecordType.contact: return Icons.person;
      case RecordType.medical: return Icons.medical_services;
      case RecordType.credential: return Icons.key;
      case RecordType.document: return Icons.description;
      case RecordType.custom: return Icons.folder;
    }
  }

  Color _getTypeColor(RecordType type) {
    switch (type) {
      case RecordType.asset: return Colors.green;
      case RecordType.liability: return Colors.red;
      case RecordType.coverage: return Colors.blue;
      case RecordType.contact: return Colors.purple;
      case RecordType.medical: return Colors.pink;
      case RecordType.credential: return Colors.orange;
      case RecordType.document: return Colors.teal;
      case RecordType.custom: return Colors.grey;
    }
  }
}

class _CardTile extends StatelessWidget {
  final CardModel card;
  final bool isSelected;
  final VoidCallback onTap;

  const _CardTile({
    required this.card,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      leading: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          isSelected ? Icons.check : _getCardTypeIcon(card.cardType),
          color: isSelected
              ? colorScheme.onPrimary
              : colorScheme.onSurfaceVariant,
          size: 20,
        ),
      ),
      title: Text(
        card.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        card.preview,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: colorScheme.onSurfaceVariant),
      ),
      trailing: isSelected
          ? Icon(Icons.link, color: colorScheme.primary)
          : null,
      onTap: onTap,
    );
  }

  IconData _getCardTypeIcon(CardType type) {
    switch (type) {
      case CardType.text: return Icons.text_fields;
      case CardType.voiceMemo: return Icons.mic;
      case CardType.photo: return Icons.image;
      case CardType.checklist: return Icons.checklist;
      case CardType.sketch: return Icons.brush;
    }
  }
}
