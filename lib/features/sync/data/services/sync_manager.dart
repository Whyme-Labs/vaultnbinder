import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../domain/entities/sync_entities.dart';
import 'auth_service.dart';
import 'sync_orchestrator.dart';

/// Coordinates authentication and sync operations.
///
/// This manager:
/// - Initializes auth service on vault unlock
/// - Authenticates with the server using challenge-response
/// - Initializes sync orchestrator after authentication
/// - Provides unified interface for queuing changes
/// - Exposes sync state for UI
class SyncManager {
  final AuthService _authService;
  final SyncOrchestrator _syncOrchestrator;

  final _stateController = StreamController<SyncManagerState>.broadcast();
  SyncManagerState _currentState = const SyncManagerState();

  bool _isInitialized = false;
  String? _vaultId;
  String? _deviceId;
  Uint8List? _authPrivateKey;

  SyncManager({
    required AuthService authService,
    required SyncOrchestrator syncOrchestrator,
  })  : _authService = authService,
        _syncOrchestrator = syncOrchestrator {
    // Forward sync state changes
    _syncOrchestrator.stateStream.listen((syncState) {
      _updateState(_currentState.copyWith(syncState: syncState));
    });
  }

  /// Stream of manager state changes.
  Stream<SyncManagerState> get stateStream => _stateController.stream;

  /// Current manager state.
  SyncManagerState get currentState => _currentState;

  /// Whether the manager is initialized and ready.
  bool get isInitialized => _isInitialized;

  /// Whether we're authenticated with the server.
  bool get isAuthenticated => _authService.isAuthenticated;

  /// Initialize the sync manager after vault unlock.
  ///
  /// This will:
  /// 1. Initialize auth service
  /// 2. Authenticate with server (if auth private key provided)
  /// 3. Initialize sync orchestrator
  /// 4. Start sync
  Future<void> initialize({
    required String vaultId,
    required String deviceId,
    required SyncConfig config,
    Uint8List? authPrivateKey,
  }) async {
    if (_isInitialized) {
      debugPrint('SyncManager: Already initialized');
      return;
    }

    _vaultId = vaultId;
    _deviceId = deviceId;
    _authPrivateKey = authPrivateKey;

    _updateState(_currentState.copyWith(
      status: SyncManagerStatus.initializing,
    ));

    try {
      // Step 1: Initialize auth service
      debugPrint('SyncManager: Initializing auth service...');
      await _authService.initialize();

      // Step 2: Authenticate with server (if we have auth keys)
      if (authPrivateKey != null) {
        debugPrint('SyncManager: Authenticating with server...');
        _updateState(_currentState.copyWith(
          status: SyncManagerStatus.authenticating,
        ));

        try {
          await _authService.authenticate(
            vaultId: vaultId,
            deviceId: deviceId,
            authPrivateKey: authPrivateKey,
          );
          debugPrint('SyncManager: Authentication successful');
        } catch (e) {
          debugPrint('SyncManager: Authentication failed: $e');
          // Continue without auth - will work offline
        }
      }

      // Step 3: Initialize sync orchestrator
      debugPrint('SyncManager: Initializing sync orchestrator...');
      await _syncOrchestrator.initialize(
        vaultId: vaultId,
        deviceId: deviceId,
        config: config,
      );

      _isInitialized = true;
      _updateState(_currentState.copyWith(
        status: SyncManagerStatus.ready,
        isAuthenticated: _authService.isAuthenticated,
        syncState: _syncOrchestrator.currentState,
      ));

      // Step 4: Perform initial sync if authenticated
      if (_authService.isAuthenticated && config.autoSync) {
        debugPrint('SyncManager: Starting initial sync...');
        await performSync();
      }
    } catch (e) {
      debugPrint('SyncManager: Initialization failed: $e');
      _updateState(_currentState.copyWith(
        status: SyncManagerStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  /// Perform a full sync.
  Future<SyncOperationResult> performSync() async {
    if (!_isInitialized) {
      return const SyncOperationResult(
        success: false,
        errorMessage: 'Sync manager not initialized',
      );
    }

    // Ensure we're authenticated
    if (_authPrivateKey != null && !_authService.isAuthenticated) {
      try {
        await _authService.authenticate(
          vaultId: _vaultId!,
          deviceId: _deviceId!,
          authPrivateKey: _authPrivateKey!,
        );
      } catch (e) {
        debugPrint('SyncManager: Re-authentication failed: $e');
        return SyncOperationResult(
          success: false,
          errorMessage: 'Authentication failed: $e',
        );
      }
    }

    // Refresh token if needed
    if (_authPrivateKey != null) {
      await _authService.ensureAuthenticated(
        authPrivateKey: _authPrivateKey!,
      );
    }

    _updateState(_currentState.copyWith(
      status: SyncManagerStatus.syncing,
    ));

    final result = await _syncOrchestrator.performFullSync();

    _updateState(_currentState.copyWith(
      status: SyncManagerStatus.ready,
      syncState: _syncOrchestrator.currentState,
    ));

    return result;
  }

  /// Queue a change for sync.
  Future<void> queueChange({
    required String objectId,
    required SyncObjectType objectType,
    required ChangeOperation operation,
    required Uint8List data,
    required Uint8List vaultRootKey,
  }) async {
    if (!_isInitialized) {
      debugPrint('SyncManager: Not initialized, skipping queue');
      return;
    }

    await _syncOrchestrator.queueChange(
      objectId: objectId,
      objectType: objectType,
      operation: operation,
      data: data,
      vaultRootKey: vaultRootKey,
    );
  }

  /// Queue a card change for sync.
  Future<void> queueCardChange({
    required String cardId,
    required ChangeOperation operation,
    required Map<String, dynamic> cardData,
    required Uint8List vaultRootKey,
  }) async {
    final jsonBytes = Uint8List.fromList(utf8.encode(jsonEncode(cardData)));

    await queueChange(
      objectId: cardId,
      objectType: SyncObjectType.card,
      operation: operation,
      data: jsonBytes,
      vaultRootKey: vaultRootKey,
    );
  }

  /// Update the auth private key (e.g., after vault upgrade).
  ///
  /// This allows re-authentication with newly stored keys.
  void updateAuthPrivateKey(Uint8List? authPrivateKey) {
    debugPrint('SyncManager: Updating auth private key');
    _authPrivateKey = authPrivateKey;
  }

  /// Re-authenticate with the server using the current auth key.
  Future<bool> reauthenticate() async {
    if (_authPrivateKey == null || _vaultId == null || _deviceId == null) {
      debugPrint('SyncManager: Cannot reauthenticate - missing credentials');
      return false;
    }

    try {
      _updateState(_currentState.copyWith(
        status: SyncManagerStatus.authenticating,
      ));

      await _authService.authenticate(
        vaultId: _vaultId!,
        deviceId: _deviceId!,
        authPrivateKey: _authPrivateKey!,
      );

      _updateState(_currentState.copyWith(
        status: SyncManagerStatus.ready,
        isAuthenticated: true,
      ));

      debugPrint('SyncManager: Re-authentication successful');
      return true;
    } catch (e) {
      debugPrint('SyncManager: Re-authentication failed: $e');
      _updateState(_currentState.copyWith(
        status: SyncManagerStatus.error,
        errorMessage: 'Authentication failed: $e',
      ));
      return false;
    }
  }

  /// Dispose resources.
  void dispose() {
    _syncOrchestrator.dispose();
    _authService.dispose();
    _stateController.close();
    _isInitialized = false;
  }

  void _updateState(SyncManagerState newState) {
    _currentState = newState;
    _stateController.add(newState);
  }
}

/// Status of the sync manager.
enum SyncManagerStatus {
  idle,
  initializing,
  authenticating,
  syncing,
  ready,
  error,
}

/// State of the sync manager.
class SyncManagerState {
  final SyncManagerStatus status;
  final bool isAuthenticated;
  final SyncState syncState;
  final String? errorMessage;

  const SyncManagerState({
    this.status = SyncManagerStatus.idle,
    this.isAuthenticated = false,
    this.syncState = const SyncState(status: SyncStatus.idle),
    this.errorMessage,
  });

  SyncManagerState copyWith({
    SyncManagerStatus? status,
    bool? isAuthenticated,
    SyncState? syncState,
    String? errorMessage,
  }) {
    return SyncManagerState(
      status: status ?? this.status,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      syncState: syncState ?? this.syncState,
      errorMessage: errorMessage,
    );
  }

  /// Whether the manager is ready for sync operations.
  bool get isReady => status == SyncManagerStatus.ready;

  /// Whether a sync is in progress.
  bool get isSyncing =>
      status == SyncManagerStatus.syncing ||
      syncState.status == SyncStatus.syncing;

  /// Pending changes count.
  int get pendingChanges => syncState.pendingChanges;

  /// Conflict count.
  int get conflictCount => syncState.conflictCount;
}
