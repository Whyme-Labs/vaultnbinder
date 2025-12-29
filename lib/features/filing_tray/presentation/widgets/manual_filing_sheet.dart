import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../binder/domain/entities/record_entity.dart';
import '../../../binder/presentation/providers/record_providers.dart';

/// Bottom sheet for manually filing a card to a record.
class ManualFilingSheet extends ConsumerStatefulWidget {
  final String cardId;

  const ManualFilingSheet({super.key, required this.cardId});

  @override
  ConsumerState<ManualFilingSheet> createState() => _ManualFilingSheetState();
}

class _ManualFilingSheetState extends ConsumerState<ManualFilingSheet> {
  RecordType? _selectedType;
  String? _selectedRecordId;
  bool _createNew = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final recordsAsync = ref.watch(allRecordsProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'File Card',
                      style: theme.textTheme.titleLarge,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(),
              // Options
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Create new or link to existing
                    Text(
                      'How would you like to file this card?',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _OptionCard(
                            icon: Icons.add_circle_outline,
                            title: 'Create New',
                            subtitle: 'Create a new record',
                            isSelected: _createNew,
                            onTap: () => setState(() {
                              _createNew = true;
                              _selectedRecordId = null;
                            }),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _OptionCard(
                            icon: Icons.link,
                            title: 'Link Existing',
                            subtitle: 'Add to existing record',
                            isSelected: !_createNew,
                            onTap: () => setState(() => _createNew = false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Create new: select type
                    if (_createNew) ...[
                      Text(
                        'Select Record Type',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: RecordType.values.map((type) {
                          final isSelected = _selectedType == type;
                          return ChoiceChip(
                            label: Text(type.singularName),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _selectedType = selected ? type : null;
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                    // Link existing: select record
                    if (!_createNew) ...[
                      Text(
                        'Select Record',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 12),
                      // Filter by type first
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilterChip(
                            label: const Text('All'),
                            selected: _selectedType == null,
                            onSelected: (selected) {
                              setState(() => _selectedType = null);
                            },
                          ),
                          ...RecordType.values.map((type) {
                            final isSelected = _selectedType == type;
                            return FilterChip(
                              label: Text(type.pluralName),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedType = selected ? type : null;
                                });
                              },
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 16),
                      recordsAsync.when(
                        data: (records) {
                          final filtered = _selectedType == null
                              ? records
                              : records
                                  .where((r) => r.recordType == _selectedType)
                                  .toList();

                          if (filtered.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Text(
                                  'No records found',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            );
                          }

                          return Column(
                            children: filtered.map((record) {
                              final isSelected =
                                  _selectedRecordId == record.id;
                              return Card(
                                color: isSelected
                                    ? colorScheme.primaryContainer
                                    : null,
                                child: ListTile(
                                  leading: Icon(
                                    _getRecordTypeIcon(record.recordType),
                                    color: isSelected
                                        ? colorScheme.onPrimaryContainer
                                        : _getRecordTypeColor(record.recordType),
                                  ),
                                  title: Text(
                                    record.label,
                                    style: TextStyle(
                                      color: isSelected
                                          ? colorScheme.onPrimaryContainer
                                          : null,
                                    ),
                                  ),
                                  subtitle: Text(
                                    record.recordType.singularName,
                                    style: TextStyle(
                                      color: isSelected
                                          ? colorScheme.onPrimaryContainer
                                              .withAlpha(180)
                                          : colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  trailing: isSelected
                                      ? Icon(
                                          Icons.check_circle,
                                          color: colorScheme.onPrimaryContainer,
                                        )
                                      : null,
                                  onTap: () {
                                    setState(() {
                                      _selectedRecordId = record.id;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          );
                        },
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (error, _) => Text('Error: $error'),
                      ),
                    ],
                  ],
                ),
              ),
              // Action button
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(10),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _canSubmit() ? _submit : null,
                    child: Text(_createNew ? 'Create & Link' : 'Link to Record'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _canSubmit() {
    if (_createNew) {
      return _selectedType != null;
    } else {
      return _selectedRecordId != null;
    }
  }

  Future<void> _submit() async {
    if (_createNew && _selectedType != null) {
      // Navigate to create record screen with card pre-linked
      Navigator.pop(context);
      context.push(
        '/binder/record/new?type=${_selectedType!.name}&linkCard=${widget.cardId}',
      );
    } else if (!_createNew && _selectedRecordId != null) {
      // Link card to existing record
      final notifier = ref.read(recordNotifierProvider.notifier);
      await notifier.linkCardToRecord(
        cardId: widget.cardId,
        recordId: _selectedRecordId!,
      );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Card linked to record')),
        );
      }
    }
  }

  IconData _getRecordTypeIcon(RecordType type) {
    switch (type) {
      case RecordType.asset:
        return Icons.account_balance_wallet;
      case RecordType.liability:
        return Icons.credit_card;
      case RecordType.coverage:
        return Icons.shield;
      case RecordType.contact:
        return Icons.person;
      case RecordType.medical:
        return Icons.medical_services;
      case RecordType.credential:
        return Icons.key;
      case RecordType.document:
        return Icons.description;
      case RecordType.custom:
        return Icons.folder;
    }
  }

  Color _getRecordTypeColor(RecordType type) {
    switch (type) {
      case RecordType.asset:
        return Colors.green;
      case RecordType.liability:
        return Colors.red;
      case RecordType.coverage:
        return Colors.blue;
      case RecordType.contact:
        return Colors.purple;
      case RecordType.medical:
        return Colors.pink;
      case RecordType.credential:
        return Colors.orange;
      case RecordType.document:
        return Colors.teal;
      case RecordType.custom:
        return Colors.grey;
    }
  }
}

class _OptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      color: isSelected ? colorScheme.primaryContainer : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(
                icon,
                size: 32,
                color: isSelected
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: isSelected ? colorScheme.onPrimaryContainer : null,
                ),
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isSelected
                      ? colorScheme.onPrimaryContainer.withAlpha(180)
                      : colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
