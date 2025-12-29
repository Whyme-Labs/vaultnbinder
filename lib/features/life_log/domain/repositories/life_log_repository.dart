import '../entities/life_log_entry.dart';

/// Repository interface for life log operations.
abstract class LifeLogRepository {
  /// Get all entries.
  Future<List<LifeLogEntryModel>> getAllEntries();

  /// Get an entry by ID.
  Future<LifeLogEntryModel?> getEntryById(String id);

  /// Get entries for a specific date.
  Future<List<LifeLogEntryModel>> getEntriesForDate(DateTime date);

  /// Get entries for a date range.
  Future<List<LifeLogEntryModel>> getEntriesByDateRange(
    DateTime start,
    DateTime end,
  );

  /// Get entries for a month.
  Future<List<LifeLogEntryModel>> getEntriesForMonth(int year, int month);

  /// Get entries by type.
  Future<List<LifeLogEntryModel>> getEntriesByType(LifeLogEntryType type);

  /// Get entries by mood.
  Future<List<LifeLogEntryModel>> getEntriesByMood(Mood mood);

  /// Watch all entries (newest first).
  Stream<List<LifeLogEntryModel>> watchAllEntries();

  /// Watch entries for a month.
  Stream<List<LifeLogEntryModel>> watchEntriesForMonth(int year, int month);

  /// Create a new entry.
  Future<LifeLogEntryModel> createEntry(CreateLifeLogEntryInput input);

  /// Update an entry.
  Future<LifeLogEntryModel?> updateEntry(String id, UpdateLifeLogEntryInput input);

  /// Delete an entry (soft delete).
  Future<bool> deleteEntry(String id);

  /// Get months that have entries (for calendar navigation).
  Future<List<DateTime>> getMonthsWithEntries();

  /// Get entry count by date (for calendar dots).
  Future<Map<DateTime, int>> getEntryCountsByDate(int year, int month);
}

/// Exception thrown when vault is locked.
class VaultLockedException implements Exception {
  @override
  String toString() => 'VaultLockedException: Vault is locked';
}

/// Exception thrown when entry is not found.
class EntryNotFoundException implements Exception {
  final String entryId;

  EntryNotFoundException(this.entryId);

  @override
  String toString() => 'EntryNotFoundException: Entry $entryId not found';
}
