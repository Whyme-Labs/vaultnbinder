import 'package:drift/drift.dart';

/// Sync metadata for tracking sync state and conflicts.
class SyncMetadata extends Table {
  /// Object ID (card, record, or attachment ID)
  TextColumn get objectId => text()();

  /// Object type: 'card', 'record', 'attachment', 'life_log'
  TextColumn get objectType => text()();

  /// Local version number
  IntColumn get localVersion => integer().withDefault(const Constant(0))();

  /// Server version number (last known)
  IntColumn get serverVersion => integer().withDefault(const Constant(0))();

  /// Last sync timestamp
  DateTimeColumn get lastSyncAt => dateTime().nullable()();

  /// Sync status: 'synced', 'pending_upload', 'pending_download', 'conflict'
  TextColumn get syncStatus =>
      text().withDefault(const Constant('pending_upload'))();

  /// For conflicts: the server's ciphertext blob
  BlobColumn get conflictServerBlob => blob().nullable()();

  /// For conflicts: the server's timestamp
  DateTimeColumn get conflictServerTimestamp => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {objectId, objectType};
}
