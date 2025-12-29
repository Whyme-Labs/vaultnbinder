import 'package:drift/drift.dart';

/// Pending changes in the offline queue awaiting sync.
class PendingChanges extends Table {
  /// Unique ID for the pending change
  TextColumn get id => text()();

  /// Object ID (card, record, attachment, etc.)
  TextColumn get objectId => text()();

  /// Object type: 'card', 'record', 'attachment', 'life_log', 'link'
  TextColumn get objectType => text()();

  /// Operation type: 'create', 'update', 'delete'
  TextColumn get operation => text()();

  /// Encrypted payload (the full object data)
  BlobColumn get encryptedPayload => blob()();

  /// Encrypted DEK for the payload
  BlobColumn get encryptedDek => blob()();

  /// Local version number
  IntColumn get version => integer().withDefault(const Constant(1))();

  /// When the change was created
  DateTimeColumn get createdAt => dateTime()();

  /// Number of sync retry attempts
  IntColumn get retryCount => integer().withDefault(const Constant(0))();

  /// Last retry attempt timestamp
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();

  /// Error message from last failed attempt
  TextColumn get errorMessage => text().nullable()();

  /// Priority (lower = higher priority)
  IntColumn get priority => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
