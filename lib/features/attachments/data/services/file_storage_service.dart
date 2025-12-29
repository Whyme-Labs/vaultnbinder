import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

/// Service for managing encrypted file storage on disk.
class FileStorageService {
  static const String _attachmentsDir = 'encrypted_attachments';

  /// Get the base directory for encrypted attachments.
  Future<Directory> getAttachmentsDirectory() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final attachmentsDir = Directory(p.join(appDocDir.path, _attachmentsDir));

    if (!await attachmentsDir.exists()) {
      await attachmentsDir.create(recursive: true);
    }

    return attachmentsDir;
  }

  /// Generate a unique file path for a new attachment.
  Future<String> generateFilePath(String attachmentId) async {
    final dir = await getAttachmentsDirectory();
    return p.join(dir.path, '$attachmentId.enc');
  }

  /// Get relative path for storage in database.
  String getRelativePath(String attachmentId) {
    return '$_attachmentsDir/$attachmentId.enc';
  }

  /// Write encrypted data to disk.
  Future<void> writeEncryptedFile({
    required String attachmentId,
    required Uint8List encryptedData,
  }) async {
    final filePath = await generateFilePath(attachmentId);
    final file = File(filePath);
    await file.writeAsBytes(encryptedData, flush: true);
  }

  /// Read encrypted data from disk.
  Future<Uint8List> readEncryptedFile(String attachmentId) async {
    final filePath = await generateFilePath(attachmentId);
    final file = File(filePath);

    if (!await file.exists()) {
      throw FileNotFoundException(attachmentId);
    }

    return await file.readAsBytes();
  }

  /// Delete encrypted file from disk.
  Future<void> deleteEncryptedFile(String attachmentId) async {
    final filePath = await generateFilePath(attachmentId);
    final file = File(filePath);

    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Check if encrypted file exists.
  Future<bool> fileExists(String attachmentId) async {
    final filePath = await generateFilePath(attachmentId);
    return File(filePath).exists();
  }

  /// Get file size on disk.
  Future<int> getFileSize(String attachmentId) async {
    final filePath = await generateFilePath(attachmentId);
    final file = File(filePath);

    if (!await file.exists()) {
      return 0;
    }

    return await file.length();
  }

  /// Clean up orphaned files (files without database entries).
  Future<void> cleanupOrphanedFiles(Set<String> validAttachmentIds) async {
    final dir = await getAttachmentsDirectory();
    final files = await dir.list().toList();

    for (final file in files) {
      if (file is File) {
        final filename = p.basenameWithoutExtension(file.path);
        if (!validAttachmentIds.contains(filename)) {
          await file.delete();
        }
      }
    }
  }

  /// Get total disk usage for attachments.
  Future<int> getTotalDiskUsage() async {
    final dir = await getAttachmentsDirectory();
    int totalSize = 0;

    await for (final file in dir.list()) {
      if (file is File) {
        totalSize += await file.length();
      }
    }

    return totalSize;
  }
}

/// Exception thrown when a file is not found.
class FileNotFoundException implements Exception {
  final String attachmentId;

  FileNotFoundException(this.attachmentId);

  @override
  String toString() => 'FileNotFoundException: File for attachment $attachmentId not found';
}
