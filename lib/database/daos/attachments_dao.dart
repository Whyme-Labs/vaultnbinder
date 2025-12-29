import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/attachments_table.dart';

part 'attachments_dao.g.dart';

/// DAO for attachment operations.
@DriftAccessor(tables: [Attachments])
class AttachmentsDao extends DatabaseAccessor<AppDatabase>
    with _$AttachmentsDaoMixin {
  AttachmentsDao(super.db);

  /// Get all non-deleted attachments.
  Future<List<Attachment>> getAllAttachments() {
    return (select(attachments)..where((a) => a.isDeleted.equals(false))).get();
  }

  /// Get an attachment by ID.
  Future<Attachment?> getAttachmentById(String id) {
    return (select(attachments)..where((a) => a.id.equals(id)))
        .getSingleOrNull();
  }

  /// Get attachments for a card.
  Future<List<Attachment>> getAttachmentsForCard(String cardId) {
    return (select(attachments)
          ..where((a) => a.isDeleted.equals(false))
          ..where((a) => a.cardId.equals(cardId))
          ..orderBy([(a) => OrderingTerm.desc(a.createdAt)]))
        .get();
  }

  /// Get attachments for a record.
  Future<List<Attachment>> getAttachmentsForRecord(String recordId) {
    return (select(attachments)
          ..where((a) => a.isDeleted.equals(false))
          ..where((a) => a.recordId.equals(recordId))
          ..orderBy([(a) => OrderingTerm.desc(a.createdAt)]))
        .get();
  }

  /// Watch attachments for a card.
  Stream<List<Attachment>> watchAttachmentsForCard(String cardId) {
    return (select(attachments)
          ..where((a) => a.isDeleted.equals(false))
          ..where((a) => a.cardId.equals(cardId))
          ..orderBy([(a) => OrderingTerm.desc(a.createdAt)]))
        .watch();
  }

  /// Watch attachments for a record.
  Stream<List<Attachment>> watchAttachmentsForRecord(String recordId) {
    return (select(attachments)
          ..where((a) => a.isDeleted.equals(false))
          ..where((a) => a.recordId.equals(recordId))
          ..orderBy([(a) => OrderingTerm.desc(a.createdAt)]))
        .watch();
  }

  /// Insert a new attachment.
  Future<void> insertAttachment(AttachmentsCompanion attachment) {
    return into(attachments).insert(attachment);
  }

  /// Update an attachment.
  Future<bool> updateAttachment(String id, AttachmentsCompanion attachment) {
    return (update(attachments)..where((a) => a.id.equals(id)))
        .write(attachment)
        .then((rows) => rows > 0);
  }

  /// Soft delete an attachment.
  Future<bool> deleteAttachment(String id) {
    return updateAttachment(
      id,
      AttachmentsCompanion(
        isDeleted: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Hard delete an attachment.
  Future<int> hardDeleteAttachment(String id) {
    return (delete(attachments)..where((a) => a.id.equals(id))).go();
  }

  /// Get total attachment size for a card.
  Future<int> getTotalSizeForCard(String cardId) async {
    final result = await customSelect(
      'SELECT SUM(file_size) as total FROM attachments '
      'WHERE card_id = ? AND is_deleted = 0',
      variables: [Variable.withString(cardId)],
    ).getSingleOrNull();

    return result?.read<int?>('total') ?? 0;
  }

  /// Get total attachment size for a record.
  Future<int> getTotalSizeForRecord(String recordId) async {
    final result = await customSelect(
      'SELECT SUM(file_size) as total FROM attachments '
      'WHERE record_id = ? AND is_deleted = 0',
      variables: [Variable.withString(recordId)],
    ).getSingleOrNull();

    return result?.read<int?>('total') ?? 0;
  }

  /// Get all orphaned attachments (no card or record).
  Future<List<Attachment>> getOrphanedAttachments() {
    return (select(attachments)
          ..where((a) => a.isDeleted.equals(false))
          ..where((a) => a.cardId.isNull())
          ..where((a) => a.recordId.isNull()))
        .get();
  }
}
