import 'package:drift/drift.dart';

/// Records table for storing structured Binder items.
///
/// Records are typed, structured entries that represent real-world
/// assets, liabilities, coverage, contacts, etc.
class Records extends Table {
  /// Unique identifier for the record (UUID)
  TextColumn get id => text()();

  /// Record type: 'asset', 'liability', 'coverage', 'contact',
  /// 'medical', 'credential', 'document', 'custom'
  TextColumn get recordType => text()();

  /// Human-readable label for the record
  TextColumn get label => text()();

  /// Encrypted structured data as JSON (nonce || ciphertext || mac)
  BlobColumn get encryptedData => blob()();

  /// Encrypted DEK wrapped with VRK
  BlobColumn get encryptedDek => blob()();

  /// Optional parent record ID for hierarchical organization
  TextColumn get parentId => text().nullable()();

  /// Sort order within the same type/parent
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Creation timestamp
  DateTimeColumn get createdAt => dateTime()();

  /// Last modification timestamp
  DateTimeColumn get updatedAt => dateTime()();

  /// Soft delete flag
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  /// Sync version for conflict resolution
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();

  /// Device ID that last modified this record
  TextColumn get lastModifiedBy => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
