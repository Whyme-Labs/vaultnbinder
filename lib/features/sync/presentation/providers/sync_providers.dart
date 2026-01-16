import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../database/database.dart';
import '../../../../database/providers/database_providers.dart';
import '../../../../encryption/providers/crypto_providers.dart';
import '../../../vault/domain/entities/vault.dart';
import '../../../vault/presentation/providers/vault_providers.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/offline_queue_service.dart';
import '../../data/services/sync_manager.dart';
import '../../data/services/sync_orchestrator.dart';
import '../../data/services/sync_service.dart';
import '../../domain/entities/sync_entities.dart';

part 'sync_providers.g.dart';

/// Default server URL (Serverpod Cloud).
const String defaultServerUrl = 'https://vaultnbinder.api.serverpod.space/';

/// Provider for sync configuration.
@riverpod
class SyncConfigNotifier extends _$SyncConfigNotifier {
  @override
  SyncConfig build() {
    return const SyncConfig(
      serverUrl: defaultServerUrl,
      autoSync: true,
      syncIntervalMinutes: 5,
      syncOnMobileData: true,
      backgroundSync: true,
      maxRetryAttempts: 3,
    );
  }

  void updateConfig(SyncConfig config) {
    state = config;
  }

  void setServerUrl(String url) {
    state = state.copyWith(serverUrl: url);
  }

  void setAutoSync(bool enabled) {
    state = state.copyWith(autoSync: enabled);
  }

  void setSyncInterval(int minutes) {
    state = state.copyWith(syncIntervalMinutes: minutes);
  }

  void setSyncOnMobileData(bool enabled) {
    state = state.copyWith(syncOnMobileData: enabled);
  }

  void setBackgroundSync(bool enabled) {
    state = state.copyWith(backgroundSync: enabled);
  }
}

/// Provider for SyncService.
@riverpod
SyncService syncService(Ref ref) {
  final cryptoService = ref.watch(cryptoServiceProvider);
  final config = ref.watch(syncConfigNotifierProvider);

  return SyncService(
    cryptoService: cryptoService,
    serverUrl: config.serverUrl,
  );
}

/// Provider for AuthService.
@riverpod
AuthService authService(Ref ref) {
  final seedPhraseService = ref.watch(seedPhraseServiceProvider);
  final config = ref.watch(syncConfigNotifierProvider);

  return AuthService(
    seedPhraseService: seedPhraseService,
    secureStorage: const FlutterSecureStorage(),
    serverUrl: config.serverUrl,
  );
}

/// Provider for OfflineQueueService.
@riverpod
OfflineQueueService offlineQueueService(Ref ref) {
  final database = ref.watch(appDatabaseProvider);

  return database.when(
    data: (db) {
      if (db == null) throw Exception('Vault is locked');
      return OfflineQueueService(database: db);
    },
    loading: () => throw Exception('Database not ready'),
    error: (e, _) => throw e,
  );
}

/// Provider for SyncOrchestrator.
@riverpod
SyncOrchestrator syncOrchestrator(Ref ref) {
  final syncService = ref.watch(syncServiceProvider);
  final queueService = ref.watch(offlineQueueServiceProvider);
  final cryptoService = ref.watch(cryptoServiceProvider);

  return SyncOrchestrator(
    syncService: syncService,
    queueService: queueService,
    cryptoService: cryptoService,
  );
}

/// Provider for SyncManager (coordinates auth + sync).
@riverpod
SyncManager syncManager(Ref ref) {
  final authService = ref.watch(authServiceProvider);
  final syncOrchestrator = ref.watch(syncOrchestratorProvider);

  final manager = SyncManager(
    authService: authService,
    syncOrchestrator: syncOrchestrator,
  );

  ref.onDispose(() => manager.dispose());

  return manager;
}

/// Provider for device info.
@riverpod
Future<SyncDeviceInfo> deviceInfo(Ref ref) async {
  final deviceInfoPlugin = DeviceInfoPlugin();
  String deviceId;
  String deviceName;
  String platform;

  if (Platform.isIOS) {
    final iosInfo = await deviceInfoPlugin.iosInfo;
    deviceId = iosInfo.identifierForVendor ?? 'unknown';
    deviceName = iosInfo.name;
    platform = 'ios';
  } else if (Platform.isAndroid) {
    final androidInfo = await deviceInfoPlugin.androidInfo;
    deviceId = androidInfo.id;
    deviceName = '${androidInfo.brand} ${androidInfo.model}';
    platform = 'android';
  } else if (Platform.isMacOS) {
    final macInfo = await deviceInfoPlugin.macOsInfo;
    deviceId = macInfo.systemGUID ?? 'unknown';
    deviceName = macInfo.computerName;
    platform = 'macos';
  } else if (Platform.isWindows) {
    final windowsInfo = await deviceInfoPlugin.windowsInfo;
    deviceId = windowsInfo.deviceId;
    deviceName = windowsInfo.computerName;
    platform = 'windows';
  } else if (Platform.isLinux) {
    final linuxInfo = await deviceInfoPlugin.linuxInfo;
    deviceId = linuxInfo.machineId ?? 'unknown';
    deviceName = linuxInfo.prettyName;
    platform = 'linux';
  } else {
    deviceId = 'unknown';
    deviceName = 'Unknown Device';
    platform = 'unknown';
  }

  return SyncDeviceInfo(
    deviceId: deviceId,
    deviceName: deviceName,
    platform: platform,
  );
}

/// Notifier for sync manager state.
///
/// This notifier:
/// - Watches vault state and initializes sync on unlock
/// - Provides methods for manual sync and change queuing
/// - Exposes sync status for UI
class SyncManagerNotifier extends StateNotifier<SyncManagerState> {
  final SyncManager _manager;
  final Ref _ref;
  bool _hasInitialized = false;

  SyncManagerNotifier({
    required SyncManager manager,
    required Ref ref,
  })  : _manager = manager,
        _ref = ref,
        super(const SyncManagerState()) {
    // Listen to manager state changes
    _manager.stateStream.listen((newState) {
      state = newState;
    });

    // Watch vault state and initialize on unlock
    ref.listen<VaultState>(vaultStateProvider, (previous, next) {
      if (next is VaultStateUnlocked && !_hasInitialized) {
        _initializeSync(next);
      } else if (next is! VaultStateUnlocked) {
        _hasInitialized = false;
      }
    });

    // Check if already unlocked
    final vaultState = ref.read(vaultStateProvider);
    if (vaultState is VaultStateUnlocked) {
      _initializeSync(vaultState);
    }
  }

  /// Initialize sync for the unlocked vault.
  Future<void> _initializeSync(VaultStateUnlocked vaultState) async {
    if (_hasInitialized) return;
    _hasInitialized = true;

    debugPrint('SyncManagerNotifier: Vault unlocked, initializing sync...');

    try {
      final config = _ref.read(syncConfigNotifierProvider);
      final deviceInfo = await _ref.read(deviceInfoProvider.future);

      // Get auth private key from secure storage
      final secureStorage = _ref.read(secureStorageServiceProvider);
      final authPrivateKey = await secureStorage.getAuthPrivateKey();

      await _manager.initialize(
        vaultId: vaultState.vaultId,
        deviceId: deviceInfo.deviceId,
        config: config,
        authPrivateKey: authPrivateKey,
      );
    } catch (e) {
      debugPrint('SyncManagerNotifier: Failed to initialize sync: $e');
    }
  }

  /// Perform a manual sync.
  Future<SyncOperationResult> sync() async {
    return await _manager.performSync();
  }

  /// Reload auth key from storage and re-authenticate.
  ///
  /// Call this after vault upgrade to pick up the new auth key.
  Future<bool> reloadAuthAndAuthenticate() async {
    debugPrint('SyncManagerNotifier: Reloading auth key...');
    final secureStorage = _ref.read(secureStorageServiceProvider);
    final authPrivateKey = await secureStorage.getAuthPrivateKey();

    if (authPrivateKey == null) {
      debugPrint('SyncManagerNotifier: No auth key found');
      return false;
    }

    _manager.updateAuthPrivateKey(authPrivateKey);
    return await _manager.reauthenticate();
  }

  /// Queue a card change for sync.
  Future<void> queueCardChange({
    required String cardId,
    required ChangeOperation operation,
    required Map<String, dynamic> cardData,
  }) async {
    final vaultRootKey = _ref.read(vaultRootKeyProvider);
    if (vaultRootKey == null) {
      debugPrint('SyncManagerNotifier: Vault locked, cannot queue change');
      return;
    }

    await _manager.queueCardChange(
      cardId: cardId,
      operation: operation,
      cardData: cardData,
      vaultRootKey: vaultRootKey,
    );
  }

  /// Queue a generic change for sync.
  Future<void> queueChange({
    required String objectId,
    required SyncObjectType objectType,
    required ChangeOperation operation,
    required Uint8List data,
  }) async {
    final vaultRootKey = _ref.read(vaultRootKeyProvider);
    if (vaultRootKey == null) {
      debugPrint('SyncManagerNotifier: Vault locked, cannot queue change');
      return;
    }

    await _manager.queueChange(
      objectId: objectId,
      objectType: objectType,
      operation: operation,
      data: data,
      vaultRootKey: vaultRootKey,
    );
  }

  @override
  void dispose() {
    _manager.dispose();
    super.dispose();
  }
}

/// Provider for sync manager notifier.
final syncManagerNotifierProvider =
    StateNotifierProvider<SyncManagerNotifier, SyncManagerState>((ref) {
  final manager = ref.watch(syncManagerProvider);

  return SyncManagerNotifier(
    manager: manager,
    ref: ref,
  );
});

/// Legacy sync state notifier (for backwards compatibility).
/// @deprecated Use syncManagerNotifierProvider instead.
class SyncStateNotifier extends StateNotifier<SyncState> {
  final SyncOrchestrator _orchestrator;
  final OfflineQueueService _queueService;
  final Ref _ref;

  SyncStateNotifier({
    required SyncOrchestrator orchestrator,
    required OfflineQueueService queueService,
    required Ref ref,
  })  : _orchestrator = orchestrator,
        _queueService = queueService,
        _ref = ref,
        super(const SyncState(status: SyncStatus.idle)) {
    // Listen to orchestrator state changes
    _orchestrator.stateStream.listen((newState) {
      state = newState;
    });
  }

  /// Initialize sync for the current vault.
  Future<void> initialize() async {
    final vaultState = _ref.read(vaultStateProvider);
    if (vaultState is! VaultStateUnlocked) {
      return;
    }

    final config = _ref.read(syncConfigNotifierProvider);
    final deviceInfo = await _ref.read(deviceInfoProvider.future);

    await _orchestrator.initialize(
      vaultId: vaultState.vaultId,
      deviceId: deviceInfo.deviceId,
      config: config,
    );

    state = _orchestrator.currentState;
  }

  /// Perform a manual sync.
  Future<SyncOperationResult> sync() async {
    return await _orchestrator.performFullSync();
  }

  /// Queue a change for sync.
  Future<void> queueChange({
    required String objectId,
    required SyncObjectType objectType,
    required ChangeOperation operation,
    required List<int> data,
  }) async {
    final vaultRootKey = _ref.read(vaultRootKeyProvider);
    if (vaultRootKey == null) {
      throw Exception('Vault is locked');
    }

    await _orchestrator.queueChange(
      objectId: objectId,
      objectType: objectType,
      operation: operation,
      data: Uint8List.fromList(data),
      vaultRootKey: vaultRootKey,
    );
  }

  /// Get pending changes count.
  Future<int> getPendingCount() async {
    return await _queueService.getPendingCount();
  }

  /// Get conflicts.
  Future<List<SyncMetadataData>> getConflicts() async {
    return await _orchestrator.getConflicts();
  }

  /// Resolve conflict keeping local version.
  Future<void> resolveKeepLocal(String objectId, String objectType) async {
    await _orchestrator.resolveKeepLocal(objectId, objectType);
  }

  /// Resolve conflict keeping server version.
  Future<void> resolveKeepServer(String objectId, String objectType) async {
    await _orchestrator.resolveKeepServer(objectId, objectType);
  }

  @override
  void dispose() {
    _orchestrator.dispose();
    super.dispose();
  }
}

/// Provider for sync state notifier.
final syncStateNotifierProvider =
    StateNotifierProvider<SyncStateNotifier, SyncState>((ref) {
  final orchestrator = ref.watch(syncOrchestratorProvider);
  final queueService = ref.watch(offlineQueueServiceProvider);

  return SyncStateNotifier(
    orchestrator: orchestrator,
    queueService: queueService,
    ref: ref,
  );
});

/// Provider for whether sync is enabled.
@riverpod
bool syncEnabled(Ref ref) {
  final config = ref.watch(syncConfigNotifierProvider);
  return config.autoSync;
}

/// Provider for pending sync count.
@riverpod
Future<int> pendingSyncCount(Ref ref) async {
  final queueService = ref.watch(offlineQueueServiceProvider);
  return await queueService.getPendingCount();
}

/// Provider for sync conflicts.
@riverpod
Future<List<SyncMetadataData>> syncConflicts(Ref ref) async {
  final queueService = ref.watch(offlineQueueServiceProvider);
  return await queueService.getConflicts();
}
