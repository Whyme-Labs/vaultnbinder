import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/records_table.dart';
import '../tables/card_record_links_table.dart';

part 'records_dao.g.dart';

/// DAO for record operations.
@DriftAccessor(tables: [Records, CardRecordLinks])
class RecordsDao extends DatabaseAccessor<AppDatabase> with _$RecordsDaoMixin {
  RecordsDao(super.db);

  /// Get all non-deleted records.
  Future<List<Record>> getAllRecords() {
    return (select(records)..where((r) => r.isDeleted.equals(false))).get();
  }

  /// Get a record by ID.
  Future<Record?> getRecordById(String id) {
    return (select(records)..where((r) => r.id.equals(id))).getSingleOrNull();
  }

  /// Get records by type.
  Future<List<Record>> getRecordsByType(String type) {
    return (select(records)
          ..where((r) => r.isDeleted.equals(false))
          ..where((r) => r.recordType.equals(type))
          ..orderBy([(r) => OrderingTerm.asc(r.sortOrder)]))
        .get();
  }

  /// Get child records of a parent.
  Future<List<Record>> getChildRecords(String parentId) {
    return (select(records)
          ..where((r) => r.isDeleted.equals(false))
          ..where((r) => r.parentId.equals(parentId))
          ..orderBy([(r) => OrderingTerm.asc(r.sortOrder)]))
        .get();
  }

  /// Get top-level records (no parent).
  Future<List<Record>> getTopLevelRecords() {
    return (select(records)
          ..where((r) => r.isDeleted.equals(false))
          ..where((r) => r.parentId.isNull())
          ..orderBy([(r) => OrderingTerm.asc(r.sortOrder)]))
        .get();
  }

  /// Watch all non-deleted records.
  Stream<List<Record>> watchAllRecords() {
    return (select(records)
          ..where((r) => r.isDeleted.equals(false))
          ..orderBy([
            (r) => OrderingTerm.asc(r.recordType),
            (r) => OrderingTerm.asc(r.sortOrder),
          ]))
        .watch();
  }

  /// Watch records by type.
  Stream<List<Record>> watchRecordsByType(String type) {
    return (select(records)
          ..where((r) => r.isDeleted.equals(false))
          ..where((r) => r.recordType.equals(type))
          ..orderBy([(r) => OrderingTerm.asc(r.sortOrder)]))
        .watch();
  }

  /// Insert a new record.
  Future<void> insertRecord(RecordsCompanion record) {
    return into(records).insert(record);
  }

  /// Update a record.
  Future<bool> updateRecord(String id, RecordsCompanion record) {
    return (update(records)..where((r) => r.id.equals(id))).write(record).then(
          (rows) => rows > 0,
        );
  }

  /// Soft delete a record.
  Future<bool> deleteRecord(String id) {
    return updateRecord(
      id,
      RecordsCompanion(
        isDeleted: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Hard delete a record.
  Future<int> hardDeleteRecord(String id) {
    return (delete(records)..where((r) => r.id.equals(id))).go();
  }

  /// Update record sort order.
  Future<bool> updateSortOrder(String id, int sortOrder) {
    return updateRecord(
      id,
      RecordsCompanion(
        sortOrder: Value(sortOrder),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  // ============================================================
  // CARD-RECORD LINKS
  // ============================================================

  /// Get all links for a card.
  Future<List<CardRecordLink>> getLinksForCard(String cardId) {
    return (select(cardRecordLinks)..where((l) => l.cardId.equals(cardId)))
        .get();
  }

  /// Get all links for a record.
  Future<List<CardRecordLink>> getLinksForRecord(String recordId) {
    return (select(cardRecordLinks)..where((l) => l.recordId.equals(recordId)))
        .get();
  }

  /// Get records linked to a card.
  Future<List<Record>> getRecordsLinkedToCard(String cardId) async {
    final links = await getLinksForCard(cardId);
    final recordIds = links.map((l) => l.recordId).toList();

    if (recordIds.isEmpty) return [];

    return (select(records)
          ..where((r) => r.isDeleted.equals(false))
          ..where((r) => r.id.isIn(recordIds)))
        .get();
  }

  /// Insert a link.
  Future<void> insertLink(CardRecordLinksCompanion link) {
    return into(cardRecordLinks).insert(link);
  }

  /// Delete a link.
  Future<int> deleteLink(String id) {
    return (delete(cardRecordLinks)..where((l) => l.id.equals(id))).go();
  }

  /// Delete all links for a card.
  Future<int> deleteLinksForCard(String cardId) {
    return (delete(cardRecordLinks)..where((l) => l.cardId.equals(cardId)))
        .go();
  }

  /// Delete all links for a record.
  Future<int> deleteLinksForRecord(String recordId) {
    return (delete(cardRecordLinks)..where((l) => l.recordId.equals(recordId)))
        .go();
  }

  /// Watch links for a record.
  Stream<List<CardRecordLink>> watchLinksForRecord(String recordId) {
    return (select(cardRecordLinks)..where((l) => l.recordId.equals(recordId)))
        .watch();
  }
}
