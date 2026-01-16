import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/archive_components.dart';
import '../../../../routing/shell/main_shell.dart';
import '../../../cards/domain/entities/card_entity.dart';
import '../../../cards/presentation/providers/card_providers.dart';
import '../providers/life_log_providers.dart';
import '../widgets/entry_card.dart';
import '../widgets/month_calendar.dart';

/// Main Life Log screen with timeline and calendar views.
/// Heritage Archive design - a personal chronicle with warm aesthetics.
///
/// Now displays logged cards (cards with loggedAt set) instead of
/// separate LifeLogEntry entities.
class LifeLogScreen extends ConsumerStatefulWidget {
  const LifeLogScreen({super.key});

  @override
  ConsumerState<LifeLogScreen> createState() => _LifeLogScreenState();
}

class _LifeLogScreenState extends ConsumerState<LifeLogScreen> {
  bool _showCalendar = false;

  @override
  Widget build(BuildContext context) {
    final cardsAsync = ref.watch(loggedCardsProvider);
    final selectedDate = ref.watch(selectedDateProvider);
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
                // Space for header (SafeArea + header content + breathing room)
                const SizedBox(height: 120),
                // Calendar section (collapsible)
                if (_showCalendar) ...[
                  ClipRect(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280),
                      child: const MonthCalendar(),
                    ),
                  ),
                  const ArchiveDivider(fullWidth: true),
                ],
                // Date navigation header
                _DateNavigationHeader(
                  selectedDate: selectedDate,
                  showCalendar: _showCalendar,
                  onToggleCalendar: () => setState(() => _showCalendar = !_showCalendar),
                  onPreviousDay: () => _changeDate(-1),
                  onNextDay: () => _changeDate(1),
                  onDateTap: _showDatePicker,
                  onToday: () => ref.read(selectedDateProvider.notifier).state = DateTime.now(),
                  onFilter: _showFilterSheet,
                ),
                // Entries list
                Expanded(
                  child: cardsAsync.when(
                    data: (cards) {
                      // Filter cards for selected date based on loggedAt
                      final dayCards = cards.where((c) {
                        if (c.loggedAt == null) return false;
                        return c.loggedAt!.year == selectedDate.year &&
                            c.loggedAt!.month == selectedDate.month &&
                            c.loggedAt!.day == selectedDate.day;
                      }).toList();

                      // Apply additional filters
                      final filter = ref.watch(lifeLogFilterProvider);
                      final filteredCards = dayCards.where((c) {
                        if (filter == null) return true;
                        if (filter.category != null && c.logCategory != filter.category) {
                          return false;
                        }
                        if (filter.mood != null && c.mood != filter.mood) {
                          return false;
                        }
                        return true;
                      }).toList();

                      if (filteredCards.isEmpty) {
                        return _buildEmptyState(selectedDate, isDark);
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.only(
                          left: Spacing.screenPadding,
                          right: Spacing.screenPadding,
                          top: Spacing.screenPadding,
                          bottom: 100, // Space for floating nav
                        ),
                        itemCount: filteredCards.length,
                        separatorBuilder: (_, __) => const SizedBox(height: Spacing.base),
                        itemBuilder: (context, index) {
                          final card = filteredCards[index];
                          return EntryCard(
                            card: card,
                            onTap: () => _openCard(card),
                          );
                        },
                      );
                    },
                    loading: () => const ArchiveLoadingState(message: 'Loading entries...'),
                    error: (error, _) => _buildErrorState(error, isDark),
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
            child: ArchiveHeader(title: 'Life Log'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(DateTime date, bool isDark) {
    final isToday = _isToday(date);
    return ArchiveEmptyState(
      icon: PhosphorIconsRegular.bookOpen,
      title: isToday ? 'No entries today' : 'No entries for this day',
      subtitle: isToday
          ? 'Tap + to add your first entry'
          : 'Try selecting a different date',
      buttonLabel: isToday ? 'Add Entry' : null,
      onButtonPressed: isToday ? _createEntry : null,
    );
  }

  Widget _buildErrorState(Object error, bool isDark) {
    final errorColor = ArchiveColors.archiveRed;
    final textColor = isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(153);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.spacious),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: errorColor.withAlpha(20),
                shape: BoxShape.circle,
                border: Border.all(color: errorColor.withAlpha(40)),
              ),
              child: Center(
                child: PhosphorIcon(
                  PhosphorIconsRegular.warning,
                  size: 32,
                  color: errorColor,
                ),
              ),
            ),
            const SizedBox(height: Spacing.comfortable),
            Text(
              'Failed to load entries',
              style: AppTypography.headline(color: errorColor),
            ),
            const SizedBox(height: Spacing.compact),
            Text(
              '$error',
              style: AppTypography.bodyMedium(color: textColor),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  void _changeDate(int days) {
    final current = ref.read(selectedDateProvider);
    ref.read(selectedDateProvider.notifier).state =
        current.add(Duration(days: days));
  }

  Future<void> _showDatePicker() async {
    final current = ref.read(selectedDateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final brassColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;

    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: brassColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      ref.read(selectedDateProvider.notifier).state = picked;
    }
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const _FilterSheet(),
    );
  }

  void _openCard(CardModel card) {
    context.push('/card/edit/${card.id}');
  }

  void _createEntry() {
    final selectedDate = ref.read(selectedDateProvider);
    context.push(
      '/card/new',
      extra: {
        'lifeLog': true,
        'date': selectedDate,
      },
    );
  }
}

/// Date navigation header with Heritage Archive styling.
class _DateNavigationHeader extends StatelessWidget {
  final DateTime selectedDate;
  final bool showCalendar;
  final VoidCallback onToggleCalendar;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;
  final VoidCallback onDateTap;
  final VoidCallback onToday;
  final VoidCallback onFilter;

  const _DateNavigationHeader({
    required this.selectedDate,
    required this.showCalendar,
    required this.onToggleCalendar,
    required this.onPreviousDay,
    required this.onNextDay,
    required this.onDateTap,
    required this.onToday,
    required this.onFilter,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final mutedColor = isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(153);
    final brassColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;

    // Inline date navigation - no app bar styling
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.screenPadding,
        vertical: Spacing.compact,
      ),
      child: Row(
        children: [
          // Calendar toggle
          _NavIconButton(
            icon: showCalendar ? PhosphorIconsFill.calendarDots : PhosphorIconsRegular.calendarDots,
            onPressed: onToggleCalendar,
            isActive: showCalendar,
          ),
          const SizedBox(width: Spacing.compact),
          // Previous day
          _NavIconButton(
            icon: PhosphorIconsRegular.caretLeft,
            onPressed: onPreviousDay,
          ),
          // Date display
          Expanded(
            child: GestureDetector(
              onTap: onDateTap,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.base, vertical: Spacing.compact),
                child: Column(
                  children: [
                    Text(
                      _formatDateHeader(selectedDate),
                      style: AppTypography.titleMedium(color: textColor),
                      textAlign: TextAlign.center,
                    ),
                    if (!_isToday(selectedDate))
                      Text(
                        _getDaysAgo(selectedDate),
                        style: AppTypography.caption(color: mutedColor),
                      ),
                  ],
                ),
              ),
            ),
          ),
          // Next day
          _NavIconButton(
            icon: PhosphorIconsRegular.caretRight,
            onPressed: onNextDay,
          ),
          const SizedBox(width: Spacing.compact),
          // Today button
          if (!_isToday(selectedDate)) ...[
            TextButton(
              onPressed: onToday,
              style: TextButton.styleFrom(
                foregroundColor: brassColor,
                padding: const EdgeInsets.symmetric(horizontal: Spacing.base),
                minimumSize: const Size(48, 36),
              ),
              child: Text(
                'Today',
                style: AppTypography.sans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: brassColor,
                ),
              ),
            ),
          ],
          // Filter button
          _NavIconButton(
            icon: PhosphorIconsRegular.funnel,
            onPressed: onFilter,
          ),
        ],
      ),
    );
  }

  String _formatDateHeader(DateTime date) {
    if (_isToday(date)) {
      return 'Today, ${DateFormat.MMMd().format(date)}';
    }
    if (_isYesterday(date)) {
      return 'Yesterday, ${DateFormat.MMMd().format(date)}';
    }
    return DateFormat.yMMMd().format(date);
  }

  String _getDaysAgo(DateTime date) {
    final now = DateTime.now();
    final diff = DateTime(now.year, now.month, now.day)
        .difference(DateTime(date.year, date.month, date.day))
        .inDays;
    if (diff > 0) {
      return '$diff ${diff == 1 ? 'day' : 'days'} ago';
    } else if (diff < 0) {
      return '${-diff} ${diff == -1 ? 'day' : 'days'} from now';
    }
    return '';
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool _isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day;
  }
}

/// Compact navigation icon button.
class _NavIconButton extends StatelessWidget {
  final PhosphorIconData icon;
  final VoidCallback onPressed;
  final bool isActive;

  const _NavIconButton({
    required this.icon,
    required this.onPressed,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final inactiveColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;

    return IconButton(
      onPressed: onPressed,
      icon: PhosphorIcon(
        icon,
        size: 20,
        color: isActive ? activeColor : inactiveColor.withAlpha(178),
      ),
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.all(8),
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
    );
  }
}

/// Filter model for life log cards.
class LifeLogCardFilter {
  final LifeLogCategory? category;
  final Mood? mood;

  const LifeLogCardFilter({
    this.category,
    this.mood,
  });
}

/// Provider for life log card filter.
final lifeLogFilterProvider = StateProvider<LifeLogCardFilter?>((ref) => null);

/// Bottom sheet for filtering entries with Heritage Archive styling.
class _FilterSheet extends ConsumerWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? ArchiveColors.nightParchment : ArchiveColors.archiveCream;
    final textColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final mutedColor = isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(153);
    final brassColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;
    final filter = ref.watch(lifeLogFilterProvider);

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ArchiveSheetHandle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.screenPadding,
              Spacing.compact,
              Spacing.screenPadding,
              Spacing.comfortable,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Filter Entries',
                      style: AppTypography.headline(color: textColor),
                    ),
                    if (filter != null)
                      TextButton(
                        onPressed: () {
                          ref.read(lifeLogFilterProvider.notifier).state = null;
                        },
                        style: TextButton.styleFrom(foregroundColor: brassColor),
                        child: Text(
                          'Clear',
                          style: AppTypography.sans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: brassColor,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: Spacing.comfortable),

                // Category section
                Text(
                  'Category',
                  style: AppTypography.labelLarge(color: mutedColor),
                ),
                const SizedBox(height: Spacing.base),
                Wrap(
                  spacing: Spacing.compact,
                  runSpacing: Spacing.compact,
                  children: LifeLogCategory.values.map((category) {
                    final isSelected = filter?.category == category;
                    return _CategoryFilterChip(
                      category: category,
                      isSelected: isSelected,
                      onTap: () {
                        ref.read(lifeLogFilterProvider.notifier).state = LifeLogCardFilter(
                          category: isSelected ? null : category,
                          mood: filter?.mood,
                        );
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: Spacing.comfortable),

                // Mood section
                Text(
                  'Mood',
                  style: AppTypography.labelLarge(color: mutedColor),
                ),
                const SizedBox(height: Spacing.base),
                Wrap(
                  spacing: Spacing.compact,
                  runSpacing: Spacing.compact,
                  children: Mood.values.map((mood) {
                    final isSelected = filter?.mood == mood;
                    return _MoodFilterChip(
                      mood: mood,
                      isSelected: isSelected,
                      onTap: () {
                        ref.read(lifeLogFilterProvider.notifier).state = LifeLogCardFilter(
                          category: filter?.category,
                          mood: isSelected ? null : mood,
                        );
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: Spacing.comfortable),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Category filter chip with semantic colors.
class _CategoryFilterChip extends StatelessWidget {
  final LifeLogCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryFilterChip({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = _getCategoryColor(category);
    final backgroundColor = isSelected
        ? color.withAlpha(30)
        : (isDark ? ArchiveColors.wornLeather : ArchiveColors.parchment);
    final borderColor = isSelected ? color.withAlpha(76) : Colors.transparent;
    final textColor = isSelected
        ? color
        : (isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack).withAlpha(178);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.quick,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: Radii.chipRadius,
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(
              _getCategoryIcon(category),
              size: 16,
              color: isSelected ? color : textColor,
            ),
            const SizedBox(width: 6),
            Text(
              category.displayName,
              style: AppTypography.sans(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  PhosphorIconData _getCategoryIcon(LifeLogCategory category) {
    switch (category) {
      case LifeLogCategory.diary:
        return PhosphorIconsRegular.bookOpen;
      case LifeLogCategory.event:
        return PhosphorIconsRegular.calendarCheck;
      case LifeLogCategory.milestone:
        return PhosphorIconsRegular.flag;
      case LifeLogCategory.memory:
        return PhosphorIconsRegular.camera;
    }
  }

  Color _getCategoryColor(LifeLogCategory category) {
    switch (category) {
      case LifeLogCategory.diary:
        return LifeLogColors.diary;
      case LifeLogCategory.event:
        return LifeLogColors.event;
      case LifeLogCategory.milestone:
        return LifeLogColors.milestone;
      case LifeLogCategory.memory:
        return LifeLogColors.memory;
    }
  }
}

/// Mood filter chip.
class _MoodFilterChip extends StatelessWidget {
  final Mood mood;
  final bool isSelected;
  final VoidCallback onTap;

  const _MoodFilterChip({
    required this.mood,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = MoodColors.fromMood(mood);
    final backgroundColor = isSelected
        ? color.withAlpha(30)
        : (isDark ? ArchiveColors.wornLeather : ArchiveColors.parchment);
    final borderColor = isSelected ? color.withAlpha(76) : Colors.transparent;
    final textColor = isSelected
        ? color
        : (isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack).withAlpha(178);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.quick,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: Radii.chipRadius,
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              mood.emoji,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 6),
            Text(
              mood.displayName,
              style: AppTypography.sans(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
