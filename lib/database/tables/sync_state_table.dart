import 'package:drift/drift.dart';

/// Global sync state for the vault.
class SyncState extends Table {
  /// Key identifier (always 'sync_state' for singleton)
  TextColumn get key => text()();

  /// Vault ID
  TextColumn get vaultId => text()();

  /// Device ID
  TextColumn get deviceId => text()();

  /// Last successful sync timestamp
  DateTimeColumn get lastSyncAt => dateTime().nullable()();

  /// Last sync checkpoint from server
  DateTimeColumn get lastCheckpoint => dateTime().nullable()();

  /// Whether sync is currently enabled
  BoolColumn get syncEnabled => boolean().withDefault(const Constant(false))();

  /// Whether device is registered with server
  BoolColumn get deviceRegistered =>
      boolean().withDefault(const Constant(false))();

  /// Server URL
  TextColumn get serverUrl => text().nullable()();

  /// Number of pending changes
  IntColumn get pendingChangesCount =>
      integer().withDefault(const Constant(0))();

  /// Number of unresolved conflicts
  IntColumn get conflictCount => integer().withDefault(const Constant(0))();

  /// Last error message
  TextColumn get lastError => text().nullable()();

  /// Last error timestamp
  DateTimeColumn get lastErrorAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}
