import 'package:drift/drift.dart';

/// Links between Cards and Records.
///
/// Represents the filing relationship where a card's content
/// is used to populate a record's fields.
class CardRecordLinks extends Table {
  /// Unique identifier for the link (UUID)
  TextColumn get id => text()();

  /// Source card ID
  TextColumn get cardId => text()();

  /// Target record ID
  TextColumn get recordId => text()();

  /// Link type: 'filed_to', 'referenced'
  TextColumn get linkType => text().withDefault(const Constant('filed_to'))();

  /// Optional metadata about the link (encrypted JSON)
  BlobColumn get encryptedMetadata => blob().nullable()();

  /// Creation timestamp
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
