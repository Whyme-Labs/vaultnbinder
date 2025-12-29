import 'package:drift/drift.dart';

/// Attachments table for storing encrypted files.
///
/// Attachments can be linked to cards or records.
/// File content is stored separately and encrypted with streaming.
class Attachments extends Table {
  /// Unique identifier for the attachment (UUID)
  TextColumn get id => text()();

  /// Encrypted filename (nonce || ciphertext || mac)
  BlobColumn get encryptedFilename => blob()();

  /// MIME type of the file
  TextColumn get mimeType => text()();

  /// Original file size in bytes (before encryption)
  IntColumn get fileSize => integer()();

  /// Encrypted DEK for this attachment
  BlobColumn get encryptedDek => blob()();

  /// Path to encrypted file content on disk (relative to app docs)
  TextColumn get encryptedFilePath => text()();

  /// Thumbnail data for images/videos (encrypted)
  BlobColumn get encryptedThumbnail => blob().nullable()();

  /// Parent card ID (if attached to a card)
  TextColumn get cardId => text().nullable()();

  /// Parent record ID (if attached to a record)
  TextColumn get recordId => text().nullable()();

  /// Creation timestamp
  DateTimeColumn get createdAt => dateTime()();

  /// Last modification timestamp
  DateTimeColumn get updatedAt => dateTime()();

  /// Soft delete flag
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  /// Sync version for conflict resolution
  IntColumn get syncVersion => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
