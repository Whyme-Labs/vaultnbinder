import 'package:drift/drift.dart';

/// Life Log entries for timeline view.
///
/// Represents diary entries and life events.
class LifeLogEntries extends Table {
  /// Unique identifier (UUID)
  TextColumn get id => text()();

  /// Entry date (just the date, no time)
  DateTimeColumn get entryDate => dateTime()();

  /// Entry type: 'diary', 'event', 'milestone', 'memory'
  TextColumn get entryType => text().withDefault(const Constant('diary'))();

  /// Encrypted title
  BlobColumn get encryptedTitle => blob()();

  /// Encrypted content/body
  BlobColumn get encryptedContent => blob()();

  /// Encrypted DEK for this entry
  BlobColumn get encryptedDek => blob()();

  /// Optional location (encrypted)
  BlobColumn get encryptedLocation => blob().nullable()();

  /// Optional mood/emotion tag
  TextColumn get mood => text().nullable()();

  /// Optional tags (comma-separated)
  TextColumn get tags => text().nullable()();

  /// Creation timestamp
  DateTimeColumn get createdAt => dateTime()();

  /// Last modification timestamp
  DateTimeColumn get updatedAt => dateTime()();

  /// Soft delete flag
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  /// Sync version
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
