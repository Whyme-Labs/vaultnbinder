import 'dart:async';
import 'dart:typed_data';

import 'package:vaultnbinder_client/vaultnbinder_server_client.dart';

import '../../../../database/database.dart';
import '../../../../encryption/data/services/crypto_service.dart';
import '../../domain/entities/sync_entities.dart';
import 'offline_queue_service.dart';
import 'sync_service.dart';

/// Orchestrates sync operations between local database and server.
///
/// Handles:
/// - Automatic sync scheduling
/// - Conflict detection and resolution
/// - Offline queue processing
/// - Background sync
class SyncOrchestrator {
  final SyncService _syncService;
  final OfflineQueueService _queueService;
  final CryptoService _cryptoService;

  Timer? _syncTimer;
  bool _isSyncing = false;

  final _stateController = StreamController<SyncState>.broadcast();

  SyncState _currentState = const SyncState(status: SyncStatus.idle);

  SyncOrchestrator({
    required SyncService syncService,
    required OfflineQueueService queueService,
    required CryptoService cryptoService,
  }) : _syncService = syncService,
       _queueService = queueService,
       _cryptoService = cryptoService;

  /// Stream of sync state changes.
  Stream<SyncState> get stateStream => _stateController.stream;

  /// Current sync state.
  SyncState get currentState => _currentState;

  /// Whether a sync is currently in progress.
  bool get isSyncing => _isSyncing;

  /// Initialize the orchestrator.
  Future<void> initialize({
    required String vaultId,
    required String deviceId,
    required SyncConfig config,
  }) async {
    await _syncService.initialize();

    await _queueService.initializeSyncState(
      vaultId: vaultId,
      deviceId: deviceId,
      serverUrl: config.serverUrl,
    );

    // Start auto-sync timer if enabled
    if (config.autoSync) {
      _startAutoSync(Duration(minutes: config.syncIntervalMinutes));
    }

    _updateState(
      _currentState.copyWith(
        isConnected: _syncService.isConnected,
        lastSyncAt: _syncService.lastSyncAt,
      ),
    );
  }

  /// Dispose resources.
  void dispose() {
    _syncTimer?.cancel();
    _syncService.dispose();
    _stateController.close();
  }

  /// Start automatic sync with the given interval.
  void _startAutoSync(Duration interval) {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(interval, (_) => syncIfNeeded());
  }

  /// Stop automatic sync.
  void stopAutoSync() {
    _syncTimer?.cancel();
    _syncTimer = null;
  }

  /// Perform sync if needed and possible.
  Future<SyncOperationResult> syncIfNeeded() async {
    if (_isSyncing) {
      return const SyncOperationResult(
        success: false,
        errorMessage: 'Sync already in progress',
      );
    }

    if (!_syncService.isConnected) {
      _updateState(
        _currentState.copyWith(status: SyncStatus.offline, isConnected: false),
      );
      return const SyncOperationResult(
        success: false,
        errorMessage: 'No network connection',
      );
    }

    return await performFullSync();
  }

  /// Perform a full sync operation.
  Future<SyncOperationResult> performFullSync() async {
    if (_isSyncing) {
      return const SyncOperationResult(
        success: false,
        errorMessage: 'Sync already in progress',
      );
    }

    _isSyncing = true;
    _updateState(
      _currentState.copyWith(
        status: SyncStatus.syncing,
        progress: 0.0,
        currentOperation: 'Starting sync...',
      ),
    );

    try {
      final syncState = await _queueService.getSyncState();
      if (syncState == null) {
        throw Exception('Sync not initialized');
      }

      var pushedCount = 0;
      var pulledCount = 0;
      final conflictIds = <String>[];

      // Phase 1: Push local changes
      _updateState(
        _currentState.copyWith(
          progress: 0.2,
          currentOperation: 'Pushing local changes...',
        ),
      );

      final pushResult = await _pushLocalChanges(
        vaultId: syncState.vaultId,
        deviceId: syncState.deviceId,
      );
      pushedCount = pushResult.pushedCount;
      conflictIds.addAll(pushResult.conflictIds);

      // Phase 2: Pull remote changes
      _updateState(
        _currentState.copyWith(
          progress: 0.5,
          currentOperation: 'Pulling server changes...',
        ),
      );

      final pullResult = await _pullRemoteChanges(
        vaultId: syncState.vaultId,
        deviceId: syncState.deviceId,
        lastSyncAt: syncState.lastSyncAt,
      );
      pulledCount = pullResult.pulledCount;
      conflictIds.addAll(pullResult.conflictIds);

      // Phase 3: Update sync state
      _updateState(
        _currentState.copyWith(
          progress: 0.9,
          currentOperation: 'Finalizing...',
        ),
      );

      final now = DateTime.now();
      await _queueService.updateSyncState(lastSyncAt: now, lastCheckpoint: now);

      await _queueService.clearSyncError();

      _updateState(
        _currentState.copyWith(
          status: SyncStatus.completed,
          lastSyncAt: now,
          pendingChanges: await _queueService.getPendingCount(),
          conflictCount: conflictIds.length,
          progress: 1.0,
          currentOperation: null,
        ),
      );

      _isSyncing = false;

      return SyncOperationResult(
        success: conflictIds.isEmpty,
        pushedCount: pushedCount,
        pulledCount: pulledCount,
        conflictIds: conflictIds,
        completedAt: now,
      );
    } catch (e) {
      await _queueService.recordSyncError(e.toString());

      _updateState(
        _currentState.copyWith(
          status: SyncStatus.error,
          errorMessage: e.toString(),
          progress: 0.0,
          currentOperation: null,
        ),
      );

      _isSyncing = false;

      return SyncOperationResult(success: false, errorMessage: e.toString());
    }
  }

  /// Push local changes to server.
  Future<SyncOperationResult> _pushLocalChanges({
    required String vaultId,
    required String deviceId,
  }) async {
    final pendingChanges = await _queueService.getPendingChanges(limit: 50);

    if (pendingChanges.isEmpty) {
      return const SyncOperationResult(success: true, pushedCount: 0);
    }

    // Convert pending changes to CipherBlobs
    final blobs = pendingChanges.map((change) {
      return CipherBlob(
        vaultId: vaultId,
        objectId: change.objectId,
        objectType: change.objectType.name,
        ciphertext: ByteData.sublistView(change.encryptedPayload),
        encryptedDek: ByteData.sublistView(change.encryptedDek),
        version: change.version,
        lastModified: change.createdAt,
        lastModifiedBy: deviceId,
        isDeleted: change.operation == ChangeOperation.delete,
      );
    }).toList();

    // Push to server
    final result = await _syncService.pushChanges(
      vaultId: vaultId,
      deviceId: deviceId,
      blobs: blobs,
    );

    // Dequeue successful changes
    final conflictSet = result.conflictIds.toSet();
    for (final change in pendingChanges) {
      if (!conflictSet.contains(change.objectId)) {
        await _queueService.dequeue(change.id);
        await _queueService.markSynced(
          objectId: change.objectId,
          objectType: change.objectType.name,
          version: change.version,
        );
      }
    }

    // Mark conflicts
    for (final conflictId in result.conflictIds) {
      await _queueService.updateSyncMetadata(
        objectId: conflictId,
        objectType: '', // Will be determined from pending change
        syncStatus: 'conflict',
      );
    }

    return SyncOperationResult(
      success: result.conflictIds.isEmpty,
      pushedCount: result.pushedCount,
      conflictIds: result.conflictIds,
    );
  }

  /// Pull remote changes from server.
  Future<SyncOperationResult> _pullRemoteChanges({
    required String vaultId,
    required String deviceId,
    DateTime? lastSyncAt,
  }) async {
    final response = await _syncService.getChanges(
      vaultId: vaultId,
      deviceId: deviceId,
      lastSyncAt: lastSyncAt,
    );

    if (!response.success || response.changedBlobs.isEmpty) {
      return const SyncOperationResult(success: true, pulledCount: 0);
    }

    final conflictIds = <String>[];

    // Process each changed blob
    for (final blob in response.changedBlobs) {
      // Check for local modifications
      final localMeta = await _queueService.getSyncMetadata(
        blob.objectId,
        blob.objectType,
      );

      if (localMeta != null &&
          localMeta.syncStatus == 'pending_upload' &&
          localMeta.localVersion >= blob.version) {
        // Conflict: local change exists
        conflictIds.add(blob.objectId);
        await _queueService.updateSyncMetadata(
          objectId: blob.objectId,
          objectType: blob.objectType,
          syncStatus: 'conflict',
          serverVersion: blob.version,
        );
        continue;
      }

      // Apply remote change
      // Note: The actual data processing would be done by feature-specific services
      // Here we just update sync metadata
      await _queueService.updateSyncMetadata(
        objectId: blob.objectId,
        objectType: blob.objectType,
        localVersion: blob.version,
        serverVersion: blob.version,
        syncStatus: 'synced',
        lastSyncAt: DateTime.now(),
      );
    }

    return SyncOperationResult(
      success: conflictIds.isEmpty,
      pulledCount: response.changedBlobs.length - conflictIds.length,
      conflictIds: conflictIds,
    );
  }

  // ============================================================
  // CHANGE TRACKING
  // ============================================================

  /// Queue a local change for sync.
  Future<void> queueChange({
    required String objectId,
    required SyncObjectType objectType,
    required ChangeOperation operation,
    required Uint8List data,
    required Uint8List vaultRootKey,
  }) async {
    // Encrypt the data
    final dek = _cryptoService.generateDek();
    final encryptedPayload = await _cryptoService.encryptContent(
      plaintext: data,
      dek: dek,
    );
    final encryptedDek = await _cryptoService.encryptDek(
      dek: dek,
      vaultRootKey: vaultRootKey,
    );

    // Get current version
    final meta = await _queueService.getSyncMetadata(objectId, objectType.name);
    final version = (meta?.localVersion ?? 0) + 1;

    // Add to queue
    await _queueService.enqueue(
      objectId: objectId,
      objectType: objectType,
      operation: operation,
      encryptedPayload: encryptedPayload,
      encryptedDek: encryptedDek,
      version: version,
    );

    // Update sync metadata
    await _queueService.updateSyncMetadata(
      objectId: objectId,
      objectType: objectType.name,
      localVersion: version,
      syncStatus: 'pending_upload',
    );

    _updateState(
      _currentState.copyWith(
        pendingChanges: await _queueService.getPendingCount(),
      ),
    );
  }

  // ============================================================
  // CONFLICT RESOLUTION
  // ============================================================

  /// Get all unresolved conflicts.
  Future<List<SyncMetadataData>> getConflicts() async {
    return await _queueService.getConflicts();
  }

  /// Resolve a conflict by keeping local version.
  Future<void> resolveKeepLocal(String objectId, String objectType) async {
    // The local version stays, we just mark it as pending upload
    await _queueService.updateSyncMetadata(
      objectId: objectId,
      objectType: objectType,
      syncStatus: 'pending_upload',
    );

    _updateState(
      _currentState.copyWith(
        conflictCount: (await _queueService.getConflicts()).length,
      ),
    );
  }

  /// Resolve a conflict by keeping server version.
  Future<void> resolveKeepServer(String objectId, String objectType) async {
    // Remove local pending changes
    await _queueService.dequeueForObject(objectId);

    // Mark as needing download
    await _queueService.updateSyncMetadata(
      objectId: objectId,
      objectType: objectType,
      syncStatus: 'pending_download',
    );

    _updateState(
      _currentState.copyWith(
        conflictCount: (await _queueService.getConflicts()).length,
        pendingChanges: await _queueService.getPendingCount(),
      ),
    );
  }

  // ============================================================
  // HELPERS
  // ============================================================

  void _updateState(SyncState newState) {
    _currentState = newState;
    _stateController.add(newState);
  }
}
