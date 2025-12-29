import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/life_log_entry.dart';
import '../providers/life_log_providers.dart';
import '../widgets/entry_card.dart';
import '../widgets/month_calendar.dart';

/// Main Life Log screen with timeline and calendar views.
class LifeLogScreen extends ConsumerStatefulWidget {
  const LifeLogScreen({super.key});

  @override
  ConsumerState<LifeLogScreen> createState() => _LifeLogScreenState();
}

class _LifeLogScreenState extends ConsumerState<LifeLogScreen> {
  bool _showCalendar = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entriesAsync = ref.watch(allLifeLogEntriesProvider);
    final selectedDate = ref.watch(selectedDateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Life Log'),
        actions: [
          IconButton(
            icon: Icon(_showCalendar ? Icons.list : Icons.calendar_month),
            onPressed: () => setState(() => _showCalendar = !_showCalendar),
            tooltip: _showCalendar ? 'Show list' : 'Show calendar',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterSheet,
            tooltip: 'Filter',
          ),
        ],
      ),
      body: Column(
        children: [
          // Calendar section (collapsible)
          if (_showCalendar) ...[
            const MonthCalendar(),
            const Divider(height: 1),
          ],
          // Date header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: theme.colorScheme.surfaceContainerHighest,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _changeDate(-1),
                  iconSize: 20,
                  visualDensity: VisualDensity.compact,
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: _showDatePicker,
                    child: Text(
                      _formatDateHeader(selectedDate),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _changeDate(1),
                  iconSize: 20,
                  visualDensity: VisualDensity.compact,
                ),
                TextButton(
                  onPressed: () => ref.read(selectedDateProvider.notifier).state =
                      DateTime.now(),
                  child: const Text('Today'),
                ),
              ],
            ),
          ),
          // Entries list
          Expanded(
            child: entriesAsync.when(
              data: (entries) {
                // Filter entries for selected date
                final dayEntries = entries.where((e) {
                  return e.entryDate.year == selectedDate.year &&
                      e.entryDate.month == selectedDate.month &&
                      e.entryDate.day == selectedDate.day;
                }).toList();

                if (dayEntries.isEmpty) {
                  return _buildEmptyState(theme, selectedDate);
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: dayEntries.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final entry = dayEntries[index];
                    return EntryCard(
                      entry: entry,
                      onTap: () => _openEntry(entry),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline,
                        size: 48, color: theme.colorScheme.error),
                    const SizedBox(height: 16),
                    Text('Failed to load entries: $error'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createEntry(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, DateTime date) {
    final isToday = _isToday(date);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_stories_outlined,
            size: 64,
            color: theme.colorScheme.primary.withAlpha(128),
          ),
          const SizedBox(height: 16),
          Text(
            isToday ? 'No entries today' : 'No entries for this day',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            isToday
                ? 'Tap + to add your first entry'
                : 'Try selecting a different date',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (isToday) ...[
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _createEntry,
              icon: const Icon(Icons.add),
              label: const Text('Add Entry'),
            ),
          ],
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

  void _changeDate(int days) {
    final current = ref.read(selectedDateProvider);
    ref.read(selectedDateProvider.notifier).state =
        current.add(Duration(days: days));
  }

  Future<void> _showDatePicker() async {
    final current = ref.read(selectedDateProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      ref.read(selectedDateProvider.notifier).state = picked;
    }
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => const _FilterSheet(),
    );
  }

  void _openEntry(LifeLogEntryModel entry) {
    context.push('/life-log/entry/${entry.id}');
  }

  void _createEntry() {
    context.push('/life-log/entry/new');
  }
}

/// Bottom sheet for filtering entries.
class _FilterSheet extends ConsumerWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final filter = ref.watch(lifeLogFilterProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter Entries',
                style: theme.textTheme.titleLarge,
              ),
              if (filter != null)
                TextButton(
                  onPressed: () {
                    ref.read(lifeLogFilterProvider.notifier).state = null;
                  },
                  child: const Text('Clear'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Entry Type',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: LifeLogEntryType.values.map((type) {
              final isSelected = filter?.entryType == type;
              return FilterChip(
                label: Text(type.displayName),
                selected: isSelected,
                onSelected: (selected) {
                  ref.read(lifeLogFilterProvider.notifier).state = LifeLogFilter(
                    entryType: selected ? type : null,
                    mood: filter?.mood,
                  );
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(
            'Mood',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: Mood.values.map((mood) {
              final isSelected = filter?.mood == mood;
              return FilterChip(
                label: Text('${mood.emoji} ${mood.displayName}'),
                selected: isSelected,
                onSelected: (selected) {
                  ref.read(lifeLogFilterProvider.notifier).state = LifeLogFilter(
                    entryType: filter?.entryType,
                    mood: selected ? mood : null,
                  );
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
