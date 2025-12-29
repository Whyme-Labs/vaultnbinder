import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../database/database.dart';
import '../../domain/entities/sync_entities.dart' as sync_entities;

/// Service for managing the offline change queue.
///
/// When the app is offline, changes are queued here and synced
/// when connectivity is restored.
class OfflineQueueService {
  final AppDatabase _db;
  final _uuid = const Uuid();

  OfflineQueueService({required AppDatabase database}) : _db = database;

  // ============================================================
  // QUEUE OPERATIONS
  // ============================================================

  /// Add a change to the queue.
  Future<String> enqueue({
    required String objectId,
    required sync_entities.SyncObjectType objectType,
    required sync_entities.ChangeOperation operation,
    required Uint8List encryptedPayload,
    required Uint8List encryptedDek,
    int version = 1,
    int priority = 0,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();

    await _db.into(_db.pendingChanges).insert(
      PendingChangesCompanion.insert(
        id: id,
        objectId: objectId,
        objectType: objectType.name,
        operation: operation.name,
        encryptedPayload: encryptedPayload,
        encryptedDek: encryptedDek,
        version: Value(version),
        createdAt: now,
        priority: Value(priority),
      ),
    );

    // Update pending count in sync state
    await _updatePendingCount();

    return id;
  }

  /// Get all pending changes, ordered by priority and creation time.
  Future<List<PendingChangeData>> getPendingChanges({
    int? limit,
    int maxRetries = 3,
  }) async {
    final query = _db.select(_db.pendingChanges)
      ..where((t) => t.retryCount.isSmallerThan(Variable(maxRetries)))
      ..orderBy([
        (t) => OrderingTerm.asc(t.priority),
        (t) => OrderingTerm.asc(t.createdAt),
      ]);

    if (limit != null) {
      query.limit(limit);
    }

    final rows = await query.get();
    return rows.map(_rowToData).toList();
  }

  /// Get pending changes for a specific object.
  Future<List<PendingChangeData>> getPendingChangesForObject(
    String objectId,
  ) async {
    final query = _db.select(_db.pendingChanges)
      ..where((t) => t.objectId.equals(objectId))
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);

    final rows = await query.get();
    return rows.map(_rowToData).toList();
  }

  /// Get count of pending changes.
  Future<int> getPendingCount() async {
    final count = _db.pendingChanges.id.count();
    final query = _db.selectOnly(_db.pendingChanges)..addColumns([count]);
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }

  /// Remove a change from the queue (after successful sync).
  Future<void> dequeue(String id) async {
    await (_db.delete(_db.pendingChanges)..where((t) => t.id.equals(id))).go();
    await _updatePendingCount();
  }

  /// Remove all changes for an object.
  Future<void> dequeueForObject(String objectId) async {
    await (_db.delete(_db.pendingChanges)
          ..where((t) => t.objectId.equals(objectId)))
        .go();
    await _updatePendingCount();
  }

  /// Mark a change as failed and increment retry count.
  Future<void> markFailed(String id, String errorMessage) async {
    // Get current retry count and increment
    final current = await (_db.select(_db.pendingChanges)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (current != null) {
      await (_db.update(_db.pendingChanges)..where((t) => t.id.equals(id)))
          .write(PendingChangesCompanion(
        retryCount: Value(current.retryCount + 1),
        lastAttemptAt: Value(DateTime.now()),
        errorMessage: Value(errorMessage),
      ));
    }
  }

  /// Clear all pending changes.
  Future<void> clearAll() async {
    await _db.delete(_db.pendingChanges).go();
    await _updatePendingCount();
  }

  /// Clear failed changes (exceeded max retries).
  Future<int> clearFailed({int maxRetries = 3}) async {
    final deleted = await (_db.delete(_db.pendingChanges)
          ..where((t) => t.retryCount.isBiggerOrEqualValue(maxRetries)))
        .go();
    await _updatePendingCount();
    return deleted;
  }

  // ============================================================
  // SYNC STATE OPERATIONS
  // ============================================================

  /// Get current sync state.
  Future<SyncStateData?> getSyncState() async {
    final query = _db.select(_db.syncState)
      ..where((t) => t.key.equals('sync_state'));
    return await query.getSingleOrNull();
  }

  /// Initialize sync state.
  Future<void> initializeSyncState({
    required String vaultId,
    required String deviceId,
    String? serverUrl,
  }) async {
    await _db.into(_db.syncState).insertOnConflictUpdate(
      SyncStateCompanion.insert(
        key: 'sync_state',
        vaultId: vaultId,
        deviceId: deviceId,
        serverUrl: Value(serverUrl),
      ),
    );
  }

  /// Update sync state after successful sync.
  Future<void> updateSyncState({
    DateTime? lastSyncAt,
    DateTime? lastCheckpoint,
    bool? syncEnabled,
    bool? deviceRegistered,
    String? serverUrl,
  }) async {
    await (_db.update(_db.syncState)..where((t) => t.key.equals('sync_state')))
        .write(
      SyncStateCompanion(
        lastSyncAt: lastSyncAt != null ? Value(lastSyncAt) : const Value.absent(),
        lastCheckpoint:
            lastCheckpoint != null ? Value(lastCheckpoint) : const Value.absent(),
        syncEnabled:
            syncEnabled != null ? Value(syncEnabled) : const Value.absent(),
        deviceRegistered:
            deviceRegistered != null ? Value(deviceRegistered) : const Value.absent(),
        serverUrl: serverUrl != null ? Value(serverUrl) : const Value.absent(),
      ),
    );
  }

  /// Record a sync error.
  Future<void> recordSyncError(String errorMessage) async {
    await (_db.update(_db.syncState)..where((t) => t.key.equals('sync_state')))
        .write(
      SyncStateCompanion(
        lastError: Value(errorMessage),
        lastErrorAt: Value(DateTime.now()),
      ),
    );
  }

  /// Clear sync error.
  Future<void> clearSyncError() async {
    await (_db.update(_db.syncState)..where((t) => t.key.equals('sync_state')))
        .write(
      const SyncStateCompanion(
        lastError: Value(null),
        lastErrorAt: Value(null),
      ),
    );
  }

  // ============================================================
  // SYNC METADATA OPERATIONS
  // ============================================================

  /// Get sync metadata for an object.
  Future<SyncMetadataData?> getSyncMetadata(
    String objectId,
    String objectType,
  ) async {
    final query = _db.select(_db.syncMetadata)
      ..where(
        (t) => t.objectId.equals(objectId) & t.objectType.equals(objectType),
      );
    return await query.getSingleOrNull();
  }

  /// Update sync metadata for an object.
  Future<void> updateSyncMetadata({
    required String objectId,
    required String objectType,
    int? localVersion,
    int? serverVersion,
    String? syncStatus,
    DateTime? lastSyncAt,
  }) async {
    await _db.into(_db.syncMetadata).insertOnConflictUpdate(
      SyncMetadataCompanion.insert(
        objectId: objectId,
        objectType: objectType,
        localVersion: localVersion != null ? Value(localVersion) : const Value(1),
        serverVersion: serverVersion != null ? Value(serverVersion) : const Value(0),
        syncStatus: syncStatus != null ? Value(syncStatus) : const Value('pending_upload'),
        lastSyncAt: Value(lastSyncAt),
      ),
    );
  }

  /// Mark object as synced.
  Future<void> markSynced({
    required String objectId,
    required String objectType,
    required int version,
  }) async {
    await updateSyncMetadata(
      objectId: objectId,
      objectType: objectType,
      localVersion: version,
      serverVersion: version,
      syncStatus: 'synced',
      lastSyncAt: DateTime.now(),
    );
  }

  /// Get all objects with pending uploads.
  Future<List<SyncMetadataData>> getPendingUploads() async {
    final query = _db.select(_db.syncMetadata)
      ..where((t) => t.syncStatus.equals('pending_upload'));
    return await query.get();
  }

  /// Get all objects in conflict.
  Future<List<SyncMetadataData>> getConflicts() async {
    final query = _db.select(_db.syncMetadata)
      ..where((t) => t.syncStatus.equals('conflict'));
    return await query.get();
  }

  // ============================================================
  // HELPERS
  // ============================================================

  PendingChangeData _rowToData(PendingChange row) {
    return PendingChangeData(
      id: row.id,
      objectId: row.objectId,
      objectType: sync_entities.SyncObjectType.values.firstWhere((t) => t.name == row.objectType),
      operation: sync_entities.ChangeOperation.values.firstWhere((o) => o.name == row.operation),
      encryptedPayload: row.encryptedPayload,
      encryptedDek: row.encryptedDek,
      version: row.version,
      createdAt: row.createdAt,
      retryCount: row.retryCount,
      lastAttemptAt: row.lastAttemptAt,
      errorMessage: row.errorMessage,
      priority: row.priority,
    );
  }

  Future<void> _updatePendingCount() async {
    final count = await getPendingCount();
    await (_db.update(_db.syncState)..where((t) => t.key.equals('sync_state')))
        .write(SyncStateCompanion(pendingChangesCount: Value(count)));
  }
}

/// Data class for pending changes.
class PendingChangeData {
  final String id;
  final String objectId;
  final sync_entities.SyncObjectType objectType;
  final sync_entities.ChangeOperation operation;
  final Uint8List encryptedPayload;
  final Uint8List encryptedDek;
  final int version;
  final DateTime createdAt;
  final int retryCount;
  final DateTime? lastAttemptAt;
  final String? errorMessage;
  final int priority;

  PendingChangeData({
    required this.id,
    required this.objectId,
    required this.objectType,
    required this.operation,
    required this.encryptedPayload,
    required this.encryptedDek,
    required this.version,
    required this.createdAt,
    required this.retryCount,
    this.lastAttemptAt,
    this.errorMessage,
    required this.priority,
  });
}
