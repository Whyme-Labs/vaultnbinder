import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/sync_metadata_table.dart';

part 'sync_dao.g.dart';

/// DAO for sync metadata operations.
@DriftAccessor(tables: [SyncMetadata])
class SyncDao extends DatabaseAccessor<AppDatabase> with _$SyncDaoMixin {
  SyncDao(super.db);

  /// Get sync metadata for an object.
  Future<SyncMetadataData?> getSyncMetadata(String objectId, String objectType) {
    return (select(syncMetadata)
          ..where((s) => s.objectId.equals(objectId))
          ..where((s) => s.objectType.equals(objectType)))
        .getSingleOrNull();
  }

  /// Get all objects pending upload.
  Future<List<SyncMetadataData>> getPendingUploads() {
    return (select(syncMetadata)
          ..where((s) => s.syncStatus.equals('pending_upload')))
        .get();
  }

  /// Get all objects pending download.
  Future<List<SyncMetadataData>> getPendingDownloads() {
    return (select(syncMetadata)
          ..where((s) => s.syncStatus.equals('pending_download')))
        .get();
  }

  /// Get all conflicted objects.
  Future<List<SyncMetadataData>> getConflicts() {
    return (select(syncMetadata)
          ..where((s) => s.syncStatus.equals('conflict')))
        .get();
  }

  /// Watch conflicts count.
  Stream<int> watchConflictsCount() {
    final countExpression = syncMetadata.objectId.count();
    final query = selectOnly(syncMetadata)
      ..addColumns([countExpression])
      ..where(syncMetadata.syncStatus.equals('conflict'));

    return query.map((row) => row.read(countExpression) ?? 0).watchSingle();
  }

  /// Upsert sync metadata.
  Future<void> upsertSyncMetadata(SyncMetadataCompanion metadata) {
    return into(syncMetadata).insertOnConflictUpdate(metadata);
  }

  /// Mark object as synced.
  Future<void> markAsSynced(
    String objectId,
    String objectType, {
    required int serverVersion,
  }) {
    return upsertSyncMetadata(SyncMetadataCompanion(
      objectId: Value(objectId),
      objectType: Value(objectType),
      syncStatus: const Value('synced'),
      serverVersion: Value(serverVersion),
      lastSyncAt: Value(DateTime.now()),
      conflictServerBlob: const Value(null),
      conflictServerTimestamp: const Value(null),
    ));
  }

  /// Mark object as pending upload.
  Future<void> markAsPendingUpload(String objectId, String objectType) async {
    final existing = await getSyncMetadata(objectId, objectType);
    final localVersion = (existing?.localVersion ?? 0) + 1;

    await upsertSyncMetadata(SyncMetadataCompanion(
      objectId: Value(objectId),
      objectType: Value(objectType),
      syncStatus: const Value('pending_upload'),
      localVersion: Value(localVersion),
    ));
  }

  /// Mark object as having a conflict.
  Future<void> markAsConflict(
    String objectId,
    String objectType, {
    required Uint8List serverBlob,
    required DateTime serverTimestamp,
  }) {
    return upsertSyncMetadata(SyncMetadataCompanion(
      objectId: Value(objectId),
      objectType: Value(objectType),
      syncStatus: const Value('conflict'),
      conflictServerBlob: Value(serverBlob),
      conflictServerTimestamp: Value(serverTimestamp),
    ));
  }

  /// Resolve conflict by keeping local version.
  Future<void> resolveConflictKeepLocal(
      String objectId, String objectType) async {
    final existing = await getSyncMetadata(objectId, objectType);
    if (existing == null) return;

    await upsertSyncMetadata(SyncMetadataCompanion(
      objectId: Value(objectId),
      objectType: Value(objectType),
      syncStatus: const Value('pending_upload'),
      localVersion: Value(existing.localVersion + 1),
      conflictServerBlob: const Value(null),
      conflictServerTimestamp: const Value(null),
    ));
  }

  /// Resolve conflict by keeping server version.
  Future<void> resolveConflictKeepServer(String objectId, String objectType) {
    return upsertSyncMetadata(SyncMetadataCompanion(
      objectId: Value(objectId),
      objectType: Value(objectType),
      syncStatus: const Value('pending_download'),
      conflictServerBlob: const Value(null),
      conflictServerTimestamp: const Value(null),
    ));
  }

  /// Delete sync metadata for an object.
  Future<int> deleteSyncMetadata(String objectId, String objectType) {
    return (delete(syncMetadata)
          ..where((s) => s.objectId.equals(objectId))
          ..where((s) => s.objectType.equals(objectType)))
        .go();
  }

  /// Get last sync timestamp.
  Future<DateTime?> getLastSyncTimestamp() async {
    final result = await customSelect(
      'SELECT MAX(last_sync_at) as last_sync FROM sync_metadata',
    ).getSingleOrNull();

    final timestamp = result?.read<String?>('last_sync');
    return timestamp != null ? DateTime.parse(timestamp) : null;
  }
}
