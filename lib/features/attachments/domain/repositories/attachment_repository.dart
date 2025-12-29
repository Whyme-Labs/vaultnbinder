import 'dart:typed_data';

import '../entities/attachment_entity.dart';

/// Repository interface for attachment operations.
abstract class AttachmentRepository {
  /// Get all attachments.
  Future<List<AttachmentModel>> getAllAttachments();

  /// Get an attachment by ID.
  Future<AttachmentModel?> getAttachmentById(String id);

  /// Get attachments for a card.
  Future<List<AttachmentModel>> getAttachmentsForCard(String cardId);

  /// Get attachments for a record.
  Future<List<AttachmentModel>> getAttachmentsForRecord(String recordId);

  /// Watch attachments for a card.
  Stream<List<AttachmentModel>> watchAttachmentsForCard(String cardId);

  /// Watch attachments for a record.
  Stream<List<AttachmentModel>> watchAttachmentsForRecord(String recordId);

  /// Create a new attachment with file data.
  ///
  /// The file data is encrypted and stored on disk.
  /// Returns the created attachment model.
  Future<AttachmentModel> createAttachment(CreateAttachmentInput input);

  /// Update attachment metadata (not file content).
  Future<AttachmentModel?> updateAttachment(String id, UpdateAttachmentInput input);

  /// Delete an attachment (soft delete).
  Future<bool> deleteAttachment(String id);

  /// Get decrypted file content for an attachment.
  Future<Uint8List> getFileContent(String attachmentId);

  /// Get total attachment size for a card.
  Future<int> getTotalSizeForCard(String cardId);

  /// Get total attachment size for a record.
  Future<int> getTotalSizeForRecord(String recordId);
}

/// Exception thrown when vault is locked.
class VaultLockedException implements Exception {
  @override
  String toString() => 'VaultLockedException: Vault is locked';
}

/// Exception thrown when attachment file is not found.
class AttachmentNotFoundException implements Exception {
  final String attachmentId;

  AttachmentNotFoundException(this.attachmentId);

  @override
  String toString() =>
      'AttachmentNotFoundException: Attachment $attachmentId not found';
}

/// Exception thrown when file operations fail.
class FileOperationException implements Exception {
  final String message;

  FileOperationException(this.message);

  @override
  String toString() => 'FileOperationException: $message';
}
