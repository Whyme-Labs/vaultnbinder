import 'package:flutter/material.dart';

import '../../domain/entities/record_entity.dart';

/// A chip widget for selecting record categories.
class CategoryChip extends StatelessWidget {
  final RecordType type;
  final bool isSelected;
  final int count;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.type,
    required this.isSelected,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final typeColor = _getTypeColor();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? typeColor.withAlpha(30)
                : colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? typeColor : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getTypeIcon(),
                size: 18,
                color: isSelected ? typeColor : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                type.displayName,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? typeColor : colorScheme.onSurfaceVariant,
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? typeColor.withAlpha(50)
                        : colorScheme.outline.withAlpha(30),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    count.toString(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? typeColor : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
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

/// An "All" chip for showing all records.
class AllCategoryChip extends StatelessWidget {
  final bool isSelected;
  final int totalCount;
  final VoidCallback onTap;

  const AllCategoryChip({
    super.key,
    required this.isSelected,
    required this.totalCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primary.withAlpha(30)
                : colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? colorScheme.primary : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.grid_view_rounded,
                size: 18,
                color: isSelected
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                'All',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
              ),
              if (totalCount > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colorScheme.primary.withAlpha(50)
                        : colorScheme.outline.withAlpha(30),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    totalCount.toString(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
