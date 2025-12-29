import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../database/daos/attachments_dao.dart';
import '../../../../database/database.dart';
import '../../../../encryption/data/services/crypto_service.dart';
import '../../domain/entities/attachment_entity.dart';
import '../../domain/repositories/attachment_repository.dart';
import '../services/file_storage_service.dart';

/// Implementation of AttachmentRepository with encryption.
class AttachmentRepositoryImpl implements AttachmentRepository {
  final AttachmentsDao _attachmentsDao;
  final CryptoService _cryptoService;
  final FileStorageService _fileStorageService;
  final Uint8List _vaultRootKey;

  AttachmentRepositoryImpl({
    required AttachmentsDao attachmentsDao,
    required CryptoService cryptoService,
    required FileStorageService fileStorageService,
    required Uint8List vaultRootKey,
  })  : _attachmentsDao = attachmentsDao,
        _cryptoService = cryptoService,
        _fileStorageService = fileStorageService,
        _vaultRootKey = vaultRootKey;

  @override
  Future<List<AttachmentModel>> getAllAttachments() async {
    final rows = await _attachmentsDao.getAllAttachments();
    return Future.wait(rows.map(_decryptAttachment));
  }

  @override
  Future<AttachmentModel?> getAttachmentById(String id) async {
    final row = await _attachmentsDao.getAttachmentById(id);
    if (row == null) return null;
    return _decryptAttachment(row);
  }

  @override
  Future<List<AttachmentModel>> getAttachmentsForCard(String cardId) async {
    final rows = await _attachmentsDao.getAttachmentsForCard(cardId);
    return Future.wait(rows.map(_decryptAttachment));
  }

  @override
  Future<List<AttachmentModel>> getAttachmentsForRecord(String recordId) async {
    final rows = await _attachmentsDao.getAttachmentsForRecord(recordId);
    return Future.wait(rows.map(_decryptAttachment));
  }

  @override
  Stream<List<AttachmentModel>> watchAttachmentsForCard(String cardId) {
    return _attachmentsDao.watchAttachmentsForCard(cardId).asyncMap(
          (rows) => Future.wait(rows.map(_decryptAttachment)),
        );
  }

  @override
  Stream<List<AttachmentModel>> watchAttachmentsForRecord(String recordId) {
    return _attachmentsDao.watchAttachmentsForRecord(recordId).asyncMap(
          (rows) => Future.wait(rows.map(_decryptAttachment)),
        );
  }

  @override
  Future<AttachmentModel> createAttachment(CreateAttachmentInput input) async {
    final id = _cryptoService.generateId();
    final now = DateTime.now();

    // Generate DEK for this attachment
    final dek = _cryptoService.generateDek();

    // Encrypt filename
    final encryptedFilename = await _cryptoService.encryptContent(
      plaintext: Uint8List.fromList(utf8.encode(input.filename)),
      dek: dek,
    );

    // Encrypt file data using streaming encryption
    final encryptedFileData = await _cryptoService.encryptFileStreaming(
      plaintext: input.fileData,
      dek: dek,
    );

    // Write encrypted file to disk
    await _fileStorageService.writeEncryptedFile(
      attachmentId: id,
      encryptedData: encryptedFileData,
    );

    // Encrypt thumbnail if provided
    Uint8List? encryptedThumbnail;
    if (input.thumbnail != null) {
      encryptedThumbnail = await _cryptoService.encryptContent(
        plaintext: input.thumbnail!,
        dek: dek,
      );
    }

    // Encrypt DEK with VRK
    final encryptedDek = await _cryptoService.encryptDek(
      dek: dek,
      vaultRootKey: _vaultRootKey,
    );

    // Get relative file path for database
    final relativePath = _fileStorageService.getRelativePath(id);

    // Insert into database
    final companion = AttachmentsCompanion.insert(
      id: id,
      encryptedFilename: encryptedFilename,
      mimeType: input.mimeType,
      fileSize: input.fileData.length,
      encryptedDek: encryptedDek,
      encryptedFilePath: relativePath,
      encryptedThumbnail: Value(encryptedThumbnail),
      cardId: Value(input.cardId),
      recordId: Value(input.recordId),
      createdAt: now,
      updatedAt: now,
    );

    await _attachmentsDao.insertAttachment(companion);

    return AttachmentModel(
      id: id,
      filename: input.filename,
      mimeType: input.mimeType,
      fileSize: input.fileData.length,
      encryptedFilePath: relativePath,
      thumbnail: input.thumbnail,
      cardId: input.cardId,
      recordId: input.recordId,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  Future<AttachmentModel?> updateAttachment(
    String id,
    UpdateAttachmentInput input,
  ) async {
    final existing = await _attachmentsDao.getAttachmentById(id);
    if (existing == null) return null;

    // Decrypt DEK to re-encrypt filename if needed
    final dek = await _cryptoService.decryptDek(
      encryptedDek: existing.encryptedDek,
      vaultRootKey: _vaultRootKey,
    );

    Uint8List? newEncryptedFilename;
    if (input.filename != null) {
      newEncryptedFilename = await _cryptoService.encryptContent(
        plaintext: Uint8List.fromList(utf8.encode(input.filename!)),
        dek: dek,
      );
    }

    final companion = AttachmentsCompanion(
      encryptedFilename: newEncryptedFilename != null
          ? Value(newEncryptedFilename)
          : const Value.absent(),
      cardId: input.cardId != null ? Value(input.cardId) : const Value.absent(),
      recordId:
          input.recordId != null ? Value(input.recordId) : const Value.absent(),
      updatedAt: Value(DateTime.now()),
    );

    await _attachmentsDao.updateAttachment(id, companion);
    return getAttachmentById(id);
  }

  @override
  Future<bool> deleteAttachment(String id) async {
    // Soft delete in database
    final result = await _attachmentsDao.deleteAttachment(id);

    // Note: We don't delete the file immediately in case of sync
    // File cleanup can be done periodically for soft-deleted attachments

    return result;
  }

  @override
  Future<Uint8List> getFileContent(String attachmentId) async {
    final attachment = await _attachmentsDao.getAttachmentById(attachmentId);
    if (attachment == null) {
      throw AttachmentNotFoundException(attachmentId);
    }

    // Decrypt DEK
    final dek = await _cryptoService.decryptDek(
      encryptedDek: attachment.encryptedDek,
      vaultRootKey: _vaultRootKey,
    );

    // Read encrypted file from disk
    final encryptedFileData = await _fileStorageService.readEncryptedFile(
      attachmentId,
    );

    // Decrypt file data
    final decrypted = await _cryptoService.decryptFileStreaming(
      ciphertext: encryptedFileData,
      dek: dek,
    );

    return decrypted;
  }

  @override
  Future<int> getTotalSizeForCard(String cardId) {
    return _attachmentsDao.getTotalSizeForCard(cardId);
  }

  @override
  Future<int> getTotalSizeForRecord(String recordId) {
    return _attachmentsDao.getTotalSizeForRecord(recordId);
  }

  /// Decrypt an attachment row into a model.
  Future<AttachmentModel> _decryptAttachment(Attachment row) async {
    // Decrypt DEK
    final dek = await _cryptoService.decryptDek(
      encryptedDek: row.encryptedDek,
      vaultRootKey: _vaultRootKey,
    );

    // Decrypt filename
    final filenameBytes = await _cryptoService.decryptContent(
      ciphertext: row.encryptedFilename,
      dek: dek,
    );
    final filename = utf8.decode(filenameBytes);

    // Decrypt thumbnail if present
    Uint8List? thumbnail;
    if (row.encryptedThumbnail != null) {
      thumbnail = await _cryptoService.decryptContent(
        ciphertext: row.encryptedThumbnail!,
        dek: dek,
      );
    }

    return AttachmentModel(
      id: row.id,
      filename: filename,
      mimeType: row.mimeType,
      fileSize: row.fileSize,
      encryptedFilePath: row.encryptedFilePath,
      thumbnail: thumbnail,
      cardId: row.cardId,
      recordId: row.recordId,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
