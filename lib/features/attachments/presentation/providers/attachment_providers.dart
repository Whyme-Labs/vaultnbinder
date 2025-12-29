import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../database/providers/database_providers.dart';
import '../../../../encryption/providers/crypto_providers.dart';
import '../../../vault/presentation/providers/vault_providers.dart';
import '../../data/repositories/attachment_repository_impl.dart';
import '../../data/services/file_storage_service.dart';
import '../../domain/entities/attachment_entity.dart';
import '../../domain/repositories/attachment_repository.dart' hide VaultLockedException;

/// Provider for the FileStorageService.
final fileStorageServiceProvider = Provider<FileStorageService>((ref) {
  return FileStorageService();
});

/// Provider for the AttachmentRepository.
final attachmentRepositoryProvider = Provider<AttachmentRepository>((ref) {
  final attachmentsDao = ref.watch(attachmentsDaoProvider);
  final cryptoService = ref.watch(cryptoServiceProvider);
  final fileStorageService = ref.watch(fileStorageServiceProvider);
  final vaultRootKey = ref.watch(vaultRootKeyProvider);

  if (vaultRootKey == null) {
    throw VaultLockedException();
  }

  return AttachmentRepositoryImpl(
    attachmentsDao: attachmentsDao,
    cryptoService: cryptoService,
    fileStorageService: fileStorageService,
    vaultRootKey: vaultRootKey,
  );
});

/// Provider for watching attachments for a card.
final attachmentsForCardProvider =
    StreamProvider.family<List<AttachmentModel>, String>((ref, cardId) {
  final repository = ref.watch(attachmentRepositoryProvider);
  return repository.watchAttachmentsForCard(cardId);
});

/// Provider for watching attachments for a record.
final attachmentsForRecordProvider =
    StreamProvider.family<List<AttachmentModel>, String>((ref, recordId) {
  final repository = ref.watch(attachmentRepositoryProvider);
  return repository.watchAttachmentsForRecord(recordId);
});

/// Provider for getting a single attachment by ID.
final attachmentByIdProvider =
    FutureProvider.family<AttachmentModel?, String>((ref, id) async {
  final repository = ref.watch(attachmentRepositoryProvider);
  return repository.getAttachmentById(id);
});

/// Provider for getting attachment file content.
final attachmentContentProvider =
    FutureProvider.family<Uint8List, String>((ref, attachmentId) async {
  final repository = ref.watch(attachmentRepositoryProvider);
  return repository.getFileContent(attachmentId);
});

/// Notifier for attachment operations.
class AttachmentNotifier extends StateNotifier<AsyncValue<void>> {
  final AttachmentRepository _repository;

  AttachmentNotifier(this._repository) : super(const AsyncValue.data(null));

  /// Create a new attachment.
  Future<AttachmentModel?> createAttachment(CreateAttachmentInput input) async {
    state = const AsyncValue.loading();
    try {
      final attachment = await _repository.createAttachment(input);
      state = const AsyncValue.data(null);
      return attachment;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  /// Update an attachment.
  Future<AttachmentModel?> updateAttachment(
    String id,
    UpdateAttachmentInput input,
  ) async {
    state = const AsyncValue.loading();
    try {
      final attachment = await _repository.updateAttachment(id, input);
      state = const AsyncValue.data(null);
      return attachment;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  /// Delete an attachment.
  Future<bool> deleteAttachment(String id) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.deleteAttachment(id);
      state = const AsyncValue.data(null);
      return result;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }
}

/// Provider for attachment operations notifier.
final attachmentNotifierProvider =
    StateNotifierProvider<AttachmentNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(attachmentRepositoryProvider);
  return AttachmentNotifier(repository);
});

/// Provider for total attachment size for a card.
final attachmentSizeForCardProvider =
    FutureProvider.family<int, String>((ref, cardId) async {
  final repository = ref.watch(attachmentRepositoryProvider);
  return repository.getTotalSizeForCard(cardId);
});

/// Provider for total attachment size for a record.
final attachmentSizeForRecordProvider =
    FutureProvider.family<int, String>((ref, recordId) async {
  final repository = ref.watch(attachmentRepositoryProvider);
  return repository.getTotalSizeForRecord(recordId);
});
