import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../database/providers/database_providers.dart';
import '../../../../encryption/providers/crypto_providers.dart';
import '../../../vault/presentation/providers/vault_providers.dart';
import '../../data/repositories/life_log_repository_impl.dart';
import '../../domain/entities/life_log_entry.dart';
import '../../domain/repositories/life_log_repository.dart' hide VaultLockedException;

/// Provider for the LifeLogRepository.
final lifeLogRepositoryProvider = Provider<LifeLogRepository>((ref) {
  final lifeLogDao = ref.watch(lifeLogDaoProvider);
  final cryptoService = ref.watch(cryptoServiceProvider);
  final vaultRootKey = ref.watch(vaultRootKeyProvider);

  if (vaultRootKey == null) {
    throw VaultLockedException();
  }

  return LifeLogRepositoryImpl(
    lifeLogDao: lifeLogDao,
    cryptoService: cryptoService,
    vaultRootKey: vaultRootKey,
  );
});

/// Provider for watching all life log entries.
final allLifeLogEntriesProvider = StreamProvider<List<LifeLogEntryModel>>((ref) {
  final repository = ref.watch(lifeLogRepositoryProvider);
  return repository.watchAllEntries();
});

/// Provider for watching entries for a specific month.
final entriesForMonthProvider =
    StreamProvider.family<List<LifeLogEntryModel>, ({int year, int month})>(
  (ref, date) {
    final repository = ref.watch(lifeLogRepositoryProvider);
    return repository.watchEntriesForMonth(date.year, date.month);
  },
);

/// Provider for getting a single entry by ID.
final entryByIdProvider =
    FutureProvider.family<LifeLogEntryModel?, String>((ref, id) async {
  final repository = ref.watch(lifeLogRepositoryProvider);
  return repository.getEntryById(id);
});

/// Provider for getting entries for a specific date.
final entriesForDateProvider =
    FutureProvider.family<List<LifeLogEntryModel>, DateTime>((ref, date) async {
  final repository = ref.watch(lifeLogRepositoryProvider);
  return repository.getEntriesForDate(date);
});

/// Provider for getting months with entries.
final monthsWithEntriesProvider = FutureProvider<List<DateTime>>((ref) async {
  final repository = ref.watch(lifeLogRepositoryProvider);
  return repository.getMonthsWithEntries();
});

/// Provider for entry counts by date for a month.
final entryCountsForMonthProvider =
    FutureProvider.family<Map<DateTime, int>, ({int year, int month})>(
  (ref, date) async {
    final repository = ref.watch(lifeLogRepositoryProvider);
    return repository.getEntryCountsByDate(date.year, date.month);
  },
);

/// Currently selected date for the life log.
final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

/// Currently selected month/year for calendar navigation.
final selectedMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month);
});

/// Filter for life log entries.
final lifeLogFilterProvider = StateProvider<LifeLogFilter?>((ref) => null);

/// Filtered entries based on the current filter.
final filteredEntriesProvider = Provider<AsyncValue<List<LifeLogEntryModel>>>((ref) {
  final filter = ref.watch(lifeLogFilterProvider);
  final allEntries = ref.watch(allLifeLogEntriesProvider);

  return allEntries.whenData((entries) {
    if (filter == null) return entries;

    return entries.where((entry) {
      // Filter by date range
      if (filter.startDate != null && entry.entryDate.isBefore(filter.startDate!)) {
        return false;
      }
      if (filter.endDate != null && entry.entryDate.isAfter(filter.endDate!)) {
        return false;
      }

      // Filter by entry type
      if (filter.entryType != null && entry.entryType != filter.entryType) {
        return false;
      }

      // Filter by mood
      if (filter.mood != null && entry.mood != filter.mood) {
        return false;
      }

      // Filter by tags
      if (filter.tags != null && filter.tags!.isNotEmpty) {
        final hasMatchingTag = filter.tags!.any((t) => entry.tags.contains(t));
        if (!hasMatchingTag) return false;
      }

      return true;
    }).toList();
  });
});

/// Notifier for life log entry operations.
class LifeLogNotifier extends StateNotifier<AsyncValue<void>> {
  final LifeLogRepository _repository;

  LifeLogNotifier(this._repository) : super(const AsyncValue.data(null));

  /// Create a new entry.
  Future<LifeLogEntryModel?> createEntry(CreateLifeLogEntryInput input) async {
    state = const AsyncValue.loading();
    try {
      final entry = await _repository.createEntry(input);
      state = const AsyncValue.data(null);
      return entry;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  /// Update an entry.
  Future<LifeLogEntryModel?> updateEntry(
    String id,
    UpdateLifeLogEntryInput input,
  ) async {
    state = const AsyncValue.loading();
    try {
      final entry = await _repository.updateEntry(id, input);
      state = const AsyncValue.data(null);
      return entry;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  /// Delete an entry.
  Future<bool> deleteEntry(String id) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.deleteEntry(id);
      state = const AsyncValue.data(null);
      return result;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

/// Provider for life log operations notifier.
final lifeLogNotifierProvider =
    StateNotifierProvider<LifeLogNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(lifeLogRepositoryProvider);
  return LifeLogNotifier(repository);
});

/// Provider for entry type counts.
final entryTypeCountsProvider = Provider<Map<LifeLogEntryType, int>>((ref) {
  final allEntries = ref.watch(allLifeLogEntriesProvider);
  return allEntries.when(
    data: (entries) {
      final counts = <LifeLogEntryType, int>{};
      for (final type in LifeLogEntryType.values) {
        counts[type] = entries.where((e) => e.entryType == type).length;
      }
      return counts;
    },
    loading: () => {},
    error: (_, __) => {},
  );
});

/// Provider for mood counts.
final moodCountsProvider = Provider<Map<Mood, int>>((ref) {
  final allEntries = ref.watch(allLifeLogEntriesProvider);
  return allEntries.when(
    data: (entries) {
      final counts = <Mood, int>{};
      for (final mood in Mood.values) {
        counts[mood] = entries.where((e) => e.mood == mood).length;
      }
      return counts;
    },
    loading: () => {},
    error: (_, __) => {},
  );
});
