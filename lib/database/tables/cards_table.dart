import 'package:drift/drift.dart';

/// Cards table for storing encrypted card content.
///
/// Cards are the atomic unit of capture in VaultNBinder.
/// Content is encrypted client-side with a per-card DEK.
class Cards extends Table {
  /// Unique identifier for the card (UUID)
  TextColumn get id => text()();

  /// Encrypted content (nonce || ciphertext || mac)
  BlobColumn get encryptedContent => blob()();

  /// Encrypted DEK wrapped with VRK (nonce || ciphertext || mac)
  BlobColumn get encryptedDek => blob()();

  /// Card type: 'text', 'voice_memo', 'photo', 'checklist', 'sketch'
  TextColumn get cardType => text().withDefault(const Constant('text'))();

  /// Filing status: 'unfiled', 'filed', 'dismissed'
  TextColumn get filingStatus =>
      text().withDefault(const Constant('unfiled'))();

  /// Creation timestamp
  DateTimeColumn get createdAt => dateTime()();

  /// Last modification timestamp
  DateTimeColumn get updatedAt => dateTime()();

  /// Soft delete flag
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  /// Sync version for conflict resolution
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();

  /// Device ID that last modified this card
  TextColumn get lastModifiedBy => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
