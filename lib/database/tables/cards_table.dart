import 'package:drift/drift.dart';

/// Cards table for storing encrypted card content.
///
/// Cards are the atomic unit of capture in VaultNBinder.
/// Content is encrypted client-side with a per-card DEK.
///
/// Cards can optionally be "logged" to appear in the Life Log view.
/// A card is logged if [loggedAt] is not null.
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

  // ===== Life Log fields (all nullable) =====

  /// When this card was added to the life log.
  /// Null means the card is not in the life log.
  DateTimeColumn get loggedAt => dateTime().nullable()();

  /// Encrypted title for life log display (nonce || ciphertext || mac)
  BlobColumn get encryptedLogTitle => blob().nullable()();

  /// Encrypted location (nonce || ciphertext || mac)
  BlobColumn get encryptedLocation => blob().nullable()();

  /// Mood: 'happy', 'excited', 'grateful', 'calm', 'neutral', 'tired', 'anxious', 'sad', 'angry'
  TextColumn get mood => text().nullable()();

  /// Tags stored as JSON array string
  TextColumn get tags => text().nullable()();

  /// Life log category: 'diary', 'event', 'milestone', 'memory'
  TextColumn get logCategory => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
