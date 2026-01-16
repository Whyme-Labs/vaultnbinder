import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/archive_components.dart';
import '../../../../routing/shell/main_shell.dart';
import '../../domain/entities/record_entity.dart';
import '../providers/record_providers.dart';
import '../widgets/record_card.dart';

/// Main Binder screen showing categorized records.
/// Heritage Archive design - organized like a premium filing system.
class BinderScreen extends ConsumerWidget {
  const BinderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedType = ref.watch(selectedRecordTypeProvider);
    final recordCounts = ref.watch(recordCountsByTypeProvider);
    final totalCount = ref.watch(totalRecordCountProvider);
    final filteredRecords = ref.watch(filteredRecordsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark ? ArchiveColors.deepArchive : ArchiveColors.archiveCream;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // Main content
          Positioned.fill(
            child: Column(
              children: [
                // Space for header
                const SizedBox(height: 120),
                // Category filter chips - horizontal scroll
                _CategoryFilterRow(
                  selectedType: selectedType,
                  recordCounts: recordCounts,
                  totalCount: totalCount,
                  isDark: isDark,
                  onTypeSelected: (type) {
                    ref.read(selectedRecordTypeProvider.notifier).state = type;
                  },
                ),
                const ArchiveDivider(fullWidth: true),
                // Records list
                Expanded(
                  child: filteredRecords.when(
                    data: (records) => _buildRecordsList(context, ref, records, isDark),
                    loading: () => const ArchiveLoadingState(message: 'Loading records...'),
                    error: (error, stack) => _buildErrorState(context, error, isDark),
                  ),
                ),
              ],
            ),
          ),
          // Archive Header overlay
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ArchiveHeader(title: 'Binder'),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordsList(
    BuildContext context,
    WidgetRef ref,
    List<RecordModel> records,
    bool isDark,
  ) {
    if (records.isEmpty) {
      return _buildEmptyState(context, ref, isDark);
    }

    return ListView.builder(
      padding: const EdgeInsets.only(
        top: Spacing.base,
        left: Spacing.screenPadding,
        right: Spacing.screenPadding,
        bottom: 100,
      ),
      itemCount: records.length,
      itemBuilder: (context, index) {
        final record = records[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: Spacing.tight),
          child: RecordCard(
            record: record,
            onTap: () {
              context.push('/binder/record/${record.id}');
            },
            onLongPress: () {
              _showRecordOptions(context, ref, record, isDark);
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref, bool isDark) {
    final selectedType = ref.watch(selectedRecordTypeProvider);

    return ArchiveEmptyState(
      icon: selectedType != null
          ? _getTypeIcon(selectedType)
          : PhosphorIconsRegular.folderOpen,
      title: selectedType != null
          ? 'No ${selectedType.displayName} Yet'
          : 'Your Binder is Empty',
      subtitle: selectedType != null
          ? 'Tap + to add your first ${selectedType.singularName.toLowerCase()}'
          : 'Start organizing your important information',
      buttonLabel: selectedType != null
          ? 'Add ${selectedType.singularName}'
          : 'Add Record',
      onButtonPressed: () => _showAddRecordSheet(context, ref, selectedType, isDark),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error, bool isDark) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(
            PhosphorIconsRegular.warning,
            size: 48,
            color: ArchiveColors.archiveRed,
          ),
          const SizedBox(height: Spacing.base),
          Text(
            'Failed to load records',
            style: AppTypography.titleMedium(
              color: isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack,
            ),
          ),
          const SizedBox(height: Spacing.compact),
          Text(
            error.toString(),
            style: AppTypography.bodyMedium(
              color: isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(128),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  PhosphorIconData _getTypeIcon(RecordType type) {
    switch (type) {
      case RecordType.asset:
        return PhosphorIconsRegular.wallet;
      case RecordType.liability:
        return PhosphorIconsRegular.creditCard;
      case RecordType.coverage:
        return PhosphorIconsRegular.shield;
      case RecordType.contact:
        return PhosphorIconsRegular.user;
      case RecordType.medical:
        return PhosphorIconsRegular.firstAidKit;
      case RecordType.credential:
        return PhosphorIconsRegular.key;
      case RecordType.document:
        return PhosphorIconsRegular.file;
      case RecordType.custom:
        return PhosphorIconsRegular.folder;
    }
  }

  void _showAddRecordSheet(
    BuildContext context,
    WidgetRef ref,
    RecordType? preselectedType,
    bool isDark,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddRecordSheet(
        preselectedType: preselectedType,
        isDark: isDark,
      ),
    );
  }

  void _showRecordOptions(
    BuildContext context,
    WidgetRef ref,
    RecordModel record,
    bool isDark,
  ) {
    final backgroundColor = isDark ? ArchiveColors.nightParchment : ArchiveColors.archiveCream;
    final textColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;

    showModalBottomSheet(
      context: context,
      backgroundColor: backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ArchiveSheetHandle(),
            const SizedBox(height: Spacing.compact),
            ListTile(
              leading: PhosphorIcon(PhosphorIconsRegular.pencilSimple, color: textColor),
              title: Text('Edit', style: TextStyle(color: textColor)),
              onTap: () {
                Navigator.pop(context);
                context.push('/binder/record/${record.id}/edit');
              },
            ),
            ListTile(
              leading: PhosphorIcon(PhosphorIconsRegular.link, color: textColor),
              title: Text('Link Cards', style: TextStyle(color: textColor)),
              onTap: () {
                Navigator.pop(context);
                context.push('/binder/record/${record.id}/link');
              },
            ),
            ListTile(
              leading: PhosphorIcon(
                PhosphorIconsRegular.trash,
                color: ArchiveColors.archiveRed,
              ),
              title: Text(
                'Delete',
                style: TextStyle(color: ArchiveColors.archiveRed),
              ),
              onTap: () async {
                Navigator.pop(context);
                final confirmed = await _confirmDelete(context, isDark);
                if (confirmed) {
                  await ref.read(recordNotifierProvider.notifier).deleteRecord(record.id);
                }
              },
            ),
            const SizedBox(height: Spacing.compact),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context, bool isDark) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                PhosphorIcon(
                  PhosphorIconsRegular.warning,
                  size: 24,
                  color: ArchiveColors.archiveRed,
                ),
                const SizedBox(width: 12),
                const Text('Delete Record?'),
              ],
            ),
            content: const Text(
              'This action cannot be undone. The record and its data will be permanently deleted.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(
                  backgroundColor: ArchiveColors.archiveRed,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }
}

/// Category filter row with horizontal scrolling chips.
class _CategoryFilterRow extends StatelessWidget {
  final RecordType? selectedType;
  final Map<RecordType, int> recordCounts;
  final int totalCount;
  final bool isDark;
  final ValueChanged<RecordType?> onTypeSelected;

  const _CategoryFilterRow({
    required this.selectedType,
    required this.recordCounts,
    required this.totalCount,
    required this.isDark,
    required this.onTypeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Spacing.tight),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Spacing.screenPadding),
        child: Row(
          children: [
            // All chip
            _FilterChip(
              label: 'All',
              count: totalCount,
              isSelected: selectedType == null,
              color: isDark ? ArchiveColors.agedBrass : ArchiveColors.brass,
              isDark: isDark,
              onTap: () => onTypeSelected(null),
            ),
            const SizedBox(width: Spacing.compact),
            // Category chips
            ...RecordType.values.map((type) {
              return Padding(
                padding: const EdgeInsets.only(right: Spacing.compact),
                child: _FilterChip(
                  label: type.singularName,
                  count: recordCounts[type] ?? 0,
                  isSelected: selectedType == type,
                  color: _getTypeColor(type),
                  isDark: isDark,
                  onTap: () => onTypeSelected(type),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(RecordType type) {
    switch (type) {
      case RecordType.asset:
        return RecordTypeColors.asset;
      case RecordType.liability:
        return RecordTypeColors.liability;
      case RecordType.coverage:
        return RecordTypeColors.coverage;
      case RecordType.contact:
        return RecordTypeColors.contact;
      case RecordType.medical:
        return RecordTypeColors.medical;
      case RecordType.credential:
        return RecordTypeColors.credential;
      case RecordType.document:
        return RecordTypeColors.document;
      case RecordType.custom:
        return isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(128);
    }
  }
}

/// Individual filter chip.
class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isSelected
        ? color.withAlpha(30)
        : (isDark ? ArchiveColors.wornLeather : ArchiveColors.parchment);
    final textColor = isSelected
        ? color
        : (isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack).withAlpha(178);
    final borderColor = isSelected ? color.withAlpha(76) : Colors.transparent;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.quick,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTypography.sansFamily,
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: textColor,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? color.withAlpha(40) : textColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                    fontFamily: AppTypography.sansFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? color : textColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet for adding a new record.
class _AddRecordSheet extends StatelessWidget {
  final RecordType? preselectedType;
  final bool isDark;

  const _AddRecordSheet({
    this.preselectedType,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isDark ? ArchiveColors.nightParchment : ArchiveColors.archiveCream;
    final textColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.base),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ArchiveSheetHandle(),
              const SizedBox(height: Spacing.base),
              Text(
                'Add New Record',
                style: AppTypography.headline(color: textColor),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Spacing.comfortable),
              // Record type grid - 2 columns for better touch targets
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: Spacing.tight,
                crossAxisSpacing: Spacing.tight,
                childAspectRatio: 2.5,
                children: RecordType.values.map((type) {
                  return _RecordTypeButton(
                    type: type,
                    isHighlighted: preselectedType == type,
                    isDark: isDark,
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/binder/record/new?type=${type.name}');
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: Spacing.base),
            ],
          ),
        ),
      ),
    );
  }
}

/// Record type selection button.
class _RecordTypeButton extends StatelessWidget {
  final RecordType type;
  final bool isHighlighted;
  final bool isDark;
  final VoidCallback onTap;

  const _RecordTypeButton({
    required this.type,
    required this.isHighlighted,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getTypeColor();
    final backgroundColor = isHighlighted
        ? color.withAlpha(25)
        : (isDark ? ArchiveColors.wornLeather : ArchiveColors.parchment);
    final borderColor = isHighlighted
        ? color.withAlpha(76)
        : (isDark ? ArchiveColors.darkBorder : ArchiveColors.warmBorder);
    final textColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: Radii.cardRadius,
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: Radii.cardRadius,
            border: Border.all(color: borderColor, width: isHighlighted ? 2 : 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PhosphorIcon(
                _getTypeIcon(),
                color: color,
                size: 22,
              ),
              const SizedBox(width: Spacing.compact),
              Text(
                type.singularName,
                style: TextStyle(
                  fontFamily: AppTypography.sansFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PhosphorIconData _getTypeIcon() {
    switch (type) {
      case RecordType.asset:
        return PhosphorIconsRegular.wallet;
      case RecordType.liability:
        return PhosphorIconsRegular.creditCard;
      case RecordType.coverage:
        return PhosphorIconsRegular.shield;
      case RecordType.contact:
        return PhosphorIconsRegular.user;
      case RecordType.medical:
        return PhosphorIconsRegular.firstAidKit;
      case RecordType.credential:
        return PhosphorIconsRegular.key;
      case RecordType.document:
        return PhosphorIconsRegular.file;
      case RecordType.custom:
        return PhosphorIconsRegular.folder;
    }
  }

  Color _getTypeColor() {
    switch (type) {
      case RecordType.asset:
        return RecordTypeColors.asset;
      case RecordType.liability:
        return RecordTypeColors.liability;
      case RecordType.coverage:
        return RecordTypeColors.coverage;
      case RecordType.contact:
        return RecordTypeColors.contact;
      case RecordType.medical:
        return RecordTypeColors.medical;
      case RecordType.credential:
        return RecordTypeColors.credential;
      case RecordType.document:
        return RecordTypeColors.document;
      case RecordType.custom:
        return isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(128);
    }
  }
}
