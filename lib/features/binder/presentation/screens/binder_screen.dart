import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/record_entity.dart';
import '../providers/record_providers.dart';
import '../widgets/category_chip.dart';
import '../widgets/record_card.dart';

/// Main Binder screen showing categorized records.
class BinderScreen extends ConsumerWidget {
  const BinderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedType = ref.watch(selectedRecordTypeProvider);
    final recordCounts = ref.watch(recordCountsByTypeProvider);
    final totalCount = ref.watch(totalRecordCountProvider);
    final filteredRecords = ref.watch(filteredRecordsProvider);

    return Scaffold(
      body: Column(
        children: [
          // Category filter chips
          _buildCategoryFilter(context, ref, selectedType, recordCounts, totalCount),
          const Divider(height: 1),
          // Records list
          Expanded(
            child: filteredRecords.when(
              data: (records) => _buildRecordsList(context, ref, records),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _buildErrorState(context, error),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddRecordSheet(context, ref, selectedType),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCategoryFilter(
    BuildContext context,
    WidgetRef ref,
    RecordType? selectedType,
    Map<RecordType, int> recordCounts,
    int totalCount,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // All chip
            AllCategoryChip(
              isSelected: selectedType == null,
              totalCount: totalCount,
              onTap: () {
                ref.read(selectedRecordTypeProvider.notifier).state = null;
              },
            ),
            const SizedBox(width: 8),
            // Category chips
            ...RecordType.values.map((type) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: CategoryChip(
                  type: type,
                  isSelected: selectedType == type,
                  count: recordCounts[type] ?? 0,
                  onTap: () {
                    ref.read(selectedRecordTypeProvider.notifier).state = type;
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordsList(
    BuildContext context,
    WidgetRef ref,
    List<RecordModel> records,
  ) {
    if (records.isEmpty) {
      return _buildEmptyState(context, ref);
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      itemCount: records.length,
      itemBuilder: (context, index) {
        final record = records[index];
        return RecordCard(
          record: record,
          onTap: () {
            context.push('/binder/record/${record.id}');
          },
          onLongPress: () {
            _showRecordOptions(context, ref, record);
          },
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedType = ref.watch(selectedRecordTypeProvider);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selectedType != null ? _getTypeIcon(selectedType) : Icons.folder_open,
              size: 64,
              color: theme.colorScheme.primary.withAlpha(128),
            ),
            const SizedBox(height: 16),
            Text(
              selectedType != null
                  ? 'No ${selectedType.displayName} Yet'
                  : 'Your Binder is Empty',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.onSurface.withAlpha(178),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              selectedType != null
                  ? 'Tap + to add your first ${selectedType.singularName.toLowerCase()}'
                  : 'Start organizing your important information',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withAlpha(128),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _showAddRecordSheet(context, ref, selectedType),
              icon: const Icon(Icons.add),
              label: Text(
                selectedType != null
                    ? 'Add ${selectedType.singularName}'
                    : 'Add Record',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: theme.colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Failed to load records',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  IconData _getTypeIcon(RecordType type) {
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

  void _showAddRecordSheet(
    BuildContext context,
    WidgetRef ref,
    RecordType? preselectedType,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _AddRecordSheet(preselectedType: preselectedType),
    );
  }

  void _showRecordOptions(
    BuildContext context,
    WidgetRef ref,
    RecordModel record,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline.withAlpha(76),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            // Options
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                context.push('/binder/record/${record.id}/edit');
              },
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('Link Cards'),
              onTap: () {
                Navigator.pop(context);
                context.push('/binder/record/${record.id}/link');
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                'Delete',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () async {
                Navigator.pop(context);
                final confirmed = await _confirmDelete(context);
                if (confirmed) {
                  await ref.read(recordNotifierProvider.notifier).deleteRecord(record.id);
                }
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Record?'),
            content: const Text(
              'This action cannot be undone. The record and its data will be permanently deleted.',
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
        ) ??
        false;
  }
}

/// Bottom sheet for adding a new record.
class _AddRecordSheet extends StatelessWidget {
  final RecordType? preselectedType;

  const _AddRecordSheet({this.preselectedType});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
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
            Text(
              'Add New Record',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Record type grid
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: RecordType.values.map((type) {
                return _RecordTypeButton(
                  type: type,
                  isHighlighted: preselectedType == type,
                  onTap: () {
                    Navigator.pop(context);
                    context.push('/binder/record/new?type=${type.name}');
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _RecordTypeButton extends StatelessWidget {
  final RecordType type;
  final bool isHighlighted;
  final VoidCallback onTap;

  const _RecordTypeButton({
    required this.type,
    required this.isHighlighted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getTypeColor();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: isHighlighted ? color.withAlpha(30) : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isHighlighted ? color : theme.colorScheme.outline.withAlpha(50),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _getTypeIcon(),
                color: color,
                size: 28,
              ),
              const SizedBox(height: 4),
              Text(
                type.singularName,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getTypeIcon() {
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

  Color _getTypeColor() {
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
