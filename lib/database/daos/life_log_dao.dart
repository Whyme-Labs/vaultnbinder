import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/life_log_entries_table.dart';

part 'life_log_dao.g.dart';

/// DAO for Life Log entry operations.
@DriftAccessor(tables: [LifeLogEntries])
class LifeLogDao extends DatabaseAccessor<AppDatabase> with _$LifeLogDaoMixin {
  LifeLogDao(super.db);

  /// Get all non-deleted entries.
  Future<List<LifeLogEntry>> getAllEntries() {
    return (select(lifeLogEntries)..where((e) => e.isDeleted.equals(false)))
        .get();
  }

  /// Get an entry by ID.
  Future<LifeLogEntry?> getEntryById(String id) {
    return (select(lifeLogEntries)..where((e) => e.id.equals(id)))
        .getSingleOrNull();
  }

  /// Get entries by date range.
  Future<List<LifeLogEntry>> getEntriesByDateRange(
    DateTime start,
    DateTime end,
  ) {
    return (select(lifeLogEntries)
          ..where((e) => e.isDeleted.equals(false))
          ..where((e) => e.entryDate.isBiggerOrEqualValue(start))
          ..where((e) => e.entryDate.isSmallerOrEqualValue(end))
          ..orderBy([(e) => OrderingTerm.desc(e.entryDate)]))
        .get();
  }

  /// Get entries for a specific date.
  Future<List<LifeLogEntry>> getEntriesForDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return getEntriesByDateRange(startOfDay, endOfDay);
  }

  /// Get entries by type.
  Future<List<LifeLogEntry>> getEntriesByType(String type) {
    return (select(lifeLogEntries)
          ..where((e) => e.isDeleted.equals(false))
          ..where((e) => e.entryType.equals(type))
          ..orderBy([(e) => OrderingTerm.desc(e.entryDate)]))
        .get();
  }

  /// Get entries by mood.
  Future<List<LifeLogEntry>> getEntriesByMood(String mood) {
    return (select(lifeLogEntries)
          ..where((e) => e.isDeleted.equals(false))
          ..where((e) => e.mood.equals(mood))
          ..orderBy([(e) => OrderingTerm.desc(e.entryDate)]))
        .get();
  }

  /// Watch all entries ordered by date (newest first).
  Stream<List<LifeLogEntry>> watchAllEntries() {
    return (select(lifeLogEntries)
          ..where((e) => e.isDeleted.equals(false))
          ..orderBy([(e) => OrderingTerm.desc(e.entryDate)]))
        .watch();
  }

  /// Watch entries for a month.
  Stream<List<LifeLogEntry>> watchEntriesForMonth(int year, int month) {
    final startOfMonth = DateTime(year, month, 1);
    final endOfMonth = DateTime(year, month + 1, 1);

    return (select(lifeLogEntries)
          ..where((e) => e.isDeleted.equals(false))
          ..where((e) => e.entryDate.isBiggerOrEqualValue(startOfMonth))
          ..where((e) => e.entryDate.isSmallerThanValue(endOfMonth))
          ..orderBy([(e) => OrderingTerm.desc(e.entryDate)]))
        .watch();
  }

  /// Insert a new entry.
  Future<void> insertEntry(LifeLogEntriesCompanion entry) {
    return into(lifeLogEntries).insert(entry);
  }

  /// Update an entry.
  Future<bool> updateEntry(String id, LifeLogEntriesCompanion entry) {
    return (update(lifeLogEntries)..where((e) => e.id.equals(id)))
        .write(entry)
        .then((rows) => rows > 0);
  }

  /// Soft delete an entry.
  Future<bool> deleteEntry(String id) {
    return updateEntry(
      id,
      LifeLogEntriesCompanion(
        isDeleted: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Hard delete an entry.
  Future<int> hardDeleteEntry(String id) {
    return (delete(lifeLogEntries)..where((e) => e.id.equals(id))).go();
  }

  /// Get unique months that have entries (for calendar navigation).
  Future<List<DateTime>> getMonthsWithEntries() async {
    final result = await customSelect(
      'SELECT DISTINCT strftime(\'%Y-%m-01\', entry_date) as month '
      'FROM life_log_entries WHERE is_deleted = 0 ORDER BY month DESC',
    ).get();

    return result
        .map((row) => DateTime.parse(row.read<String>('month')))
        .toList();
  }
}
