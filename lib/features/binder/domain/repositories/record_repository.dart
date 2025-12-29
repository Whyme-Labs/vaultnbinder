import '../entities/record_entity.dart';

/// Repository interface for record operations.
abstract class RecordRepository {
  /// Get all records.
  Future<List<RecordModel>> getAllRecords();

  /// Get a record by ID.
  Future<RecordModel?> getRecordById(String id);

  /// Get records by type.
  Future<List<RecordModel>> getRecordsByType(RecordType type);

  /// Get child records of a parent.
  Future<List<RecordModel>> getChildRecords(String parentId);

  /// Get top-level records (no parent).
  Future<List<RecordModel>> getTopLevelRecords();

  /// Watch all records.
  Stream<List<RecordModel>> watchAllRecords();

  /// Watch records by type.
  Stream<List<RecordModel>> watchRecordsByType(RecordType type);

  /// Create a new record.
  Future<RecordModel> createRecord(CreateRecordInput input);

  /// Update a record.
  Future<RecordModel?> updateRecord(String id, UpdateRecordInput input);

  /// Delete a record (soft delete).
  Future<bool> deleteRecord(String id);

  /// Update record sort order.
  Future<bool> updateSortOrder(String id, int sortOrder);

  // ============================================================
  // CARD-RECORD LINKS
  // ============================================================

  /// Get all records linked to a card.
  Future<List<RecordModel>> getRecordsLinkedToCard(String cardId);

  /// Get all card IDs linked to a record.
  Future<List<String>> getCardIdsLinkedToRecord(String recordId);

  /// Link a card to a record.
  Future<CardRecordLinkModel> linkCardToRecord({
    required String cardId,
    required String recordId,
    String? fieldMapping,
  });

  /// Unlink a card from a record.
  Future<bool> unlinkCardFromRecord(String linkId);

  /// Unlink all cards from a record.
  Future<int> unlinkAllCardsFromRecord(String recordId);

  /// Watch links for a record.
  Stream<List<CardRecordLinkModel>> watchLinksForRecord(String recordId);
}

/// Exception thrown when vault is locked.
class VaultLockedException implements Exception {
  final String message;

  VaultLockedException([this.message = 'Vault is locked']);

  @override
  String toString() => 'VaultLockedException: $message';
}
