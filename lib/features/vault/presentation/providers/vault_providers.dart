import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../encryption/providers/crypto_providers.dart';
import '../../data/repositories/vault_repository_impl.dart';
import '../../domain/entities/vault.dart';
import '../../domain/repositories/vault_repository.dart';

/// Provider for the VaultRepository.
final vaultRepositoryProvider = Provider<VaultRepository>((ref) {
  final cryptoService = ref.watch(cryptoServiceProvider);
  final secureStorage = ref.watch(secureStorageServiceProvider);
  return VaultRepositoryImpl(
    cryptoService: cryptoService,
    secureStorage: secureStorage,
  );
});

/// Provider for the vault state notifier.
final vaultStateProvider =
    StateNotifierProvider<VaultStateNotifier, VaultState>((ref) {
  final repository = ref.watch(vaultRepositoryProvider);
  return VaultStateNotifier(repository);
});

/// Notifier for vault state management.
class VaultStateNotifier extends StateNotifier<VaultState> {
  final VaultRepository _repository;

  VaultStateNotifier(this._repository) : super(const VaultState.initial()) {
    _initialize();
  }

  /// Initialize vault state on startup.
  Future<void> _initialize() async {
    debugPrint('VaultStateNotifier: Initializing...');
    try {
      final exists = await _repository.vaultExists();
      debugPrint('VaultStateNotifier: vaultExists = $exists');

      if (!exists) {
        debugPrint('VaultStateNotifier: Setting state to needsSetup');
        state = const VaultState.needsSetup();
        return;
      }

      // Check if already unlocked (VRK exists in storage)
      final isUnlocked = await _repository.isUnlocked();
      debugPrint('VaultStateNotifier: isUnlocked = $isUnlocked');
      if (isUnlocked) {
        final vaultId = await _repository.getVaultId();
        final vaultRootKey = await _repository.getStoredVaultRootKey();
        debugPrint('VaultStateNotifier: vaultId=$vaultId, vrkExists=${vaultRootKey != null}');
        if (vaultId != null && vaultRootKey != null) {
          debugPrint('VaultStateNotifier: Setting state to unlocked with VRK');
          state = VaultState.unlocked(
            vaultId: vaultId,
            deviceId: '', // Will be set on proper unlock
            vaultRootKey: vaultRootKey,
          );
          return;
        }
      }

      // Vault exists but locked
      final vaultId = await _repository.getVaultId();
      final biometricsAvailable = await _repository.isBiometricsAvailable();
      final biometricsEnabled = await _repository.isBiometricsEnabled();
      debugPrint('VaultStateNotifier: Setting state to locked (vaultId=$vaultId, bioAvail=$biometricsAvailable, bioEnabled=$biometricsEnabled)');

      state = VaultState.locked(
        vaultId: vaultId ?? '',
        biometricsAvailable: biometricsAvailable,
        biometricsEnabled: biometricsEnabled,
      );
    } catch (e, stack) {
      // If secure storage fails (e.g., Keychain error on macOS debug),
      // assume no vault exists and prompt for setup
      debugPrint('VaultStateNotifier: Initialization error (treating as needs setup): $e');
      debugPrint('VaultStateNotifier: Stack trace: $stack');
      state = const VaultState.needsSetup();
    }
  }

  /// Create a new vault (legacy method without seed phrase).
  Future<void> createVault({
    required String passcode,
    bool enableBiometrics = false,
  }) async {
    state = const VaultState.unlocking();

    try {
      final result = await _repository.createVault(
        passcode: passcode,
        enableBiometrics: enableBiometrics,
      );

      state = VaultState.unlocked(
        vaultId: result.vaultId,
        deviceId: result.deviceId,
        vaultRootKey: result.vaultRootKey,
      );
    } catch (e) {
      state = VaultState.error(
        message: e.toString(),
        previousState: const VaultState.needsSetup(),
      );
    }
  }

  /// Create a new vault from a seed phrase.
  ///
  /// This derives all keys from the mnemonic and stores them securely.
  Future<void> createVaultWithSeed({
    required String mnemonic,
    required String passcode,
    bool enableBiometrics = false,
  }) async {
    state = const VaultState.unlocking();

    try {
      final result = await _repository.createVaultFromSeed(
        mnemonic: mnemonic,
        passcode: passcode,
        enableBiometrics: enableBiometrics,
      );

      state = VaultState.unlocked(
        vaultId: result.vaultId,
        deviceId: result.deviceId,
        vaultRootKey: result.vaultRootKey,
      );
    } catch (e) {
      state = VaultState.error(
        message: e.toString(),
        previousState: const VaultState.needsSetup(),
      );
    }
  }

  /// Unlock vault with passcode.
  Future<void> unlock({required String passcode}) async {
    final previousState = state;
    state = const VaultState.unlocking();

    try {
      final result = await _repository.unlockVault(passcode: passcode);

      state = VaultState.unlocked(
        vaultId: result.vaultId,
        deviceId: result.deviceId,
        vaultRootKey: result.vaultRootKey,
      );
    } on VaultException catch (e) {
      state = VaultState.error(
        message: e.message,
        previousState: previousState,
      );
    } catch (e) {
      state = VaultState.error(
        message: 'Failed to unlock vault',
        previousState: previousState,
      );
    }
  }

  /// Unlock vault with biometrics.
  Future<void> unlockWithBiometrics() async {
    final previousState = state;
    state = const VaultState.unlocking();

    try {
      final result = await _repository.unlockWithBiometrics();

      state = VaultState.unlocked(
        vaultId: result.vaultId,
        deviceId: result.deviceId,
        vaultRootKey: result.vaultRootKey,
      );
    } on VaultException catch (e) {
      state = VaultState.error(
        message: e.message,
        previousState: previousState,
      );
    } catch (e) {
      state = VaultState.error(
        message: 'Biometric authentication failed',
        previousState: previousState,
      );
    }
  }

  /// Lock the vault.
  Future<void> lock() async {
    try {
      await _repository.lockVault();

      final vaultId = await _repository.getVaultId();
      final biometricsAvailable = await _repository.isBiometricsAvailable();
      final biometricsEnabled = await _repository.isBiometricsEnabled();

      state = VaultState.locked(
        vaultId: vaultId ?? '',
        biometricsAvailable: biometricsAvailable,
        biometricsEnabled: biometricsEnabled,
      );
    } catch (e) {
      state = VaultState.error(message: e.toString());
    }
  }

  /// Clear error state and return to previous state.
  void clearError() {
    final currentState = state;
    if (currentState is VaultStateError) {
      state = currentState.previousState ?? const VaultState.initial();
      _initialize();
    }
  }

  /// Reset vault (delete all data).
  Future<void> deleteVault() async {
    try {
      await _repository.deleteVault();
      state = const VaultState.needsSetup();
    } catch (e) {
      state = VaultState.error(message: e.toString());
    }
  }
}

/// Provider for the Vault Root Key (only available when unlocked).
final vaultRootKeyProvider = Provider<Uint8List?>((ref) {
  final vaultState = ref.watch(vaultStateProvider);

  return switch (vaultState) {
    VaultStateUnlocked(vaultRootKey: final vrk) => vrk,
    _ => null,
  };
});

/// Provider to check if vault is unlocked.
final isVaultUnlockedProvider = Provider<bool>((ref) {
  final vaultState = ref.watch(vaultStateProvider);
  return vaultState is VaultStateUnlocked;
});

/// Provider for vault ID (when available).
final vaultIdProvider = Provider<String?>((ref) {
  final vaultState = ref.watch(vaultStateProvider);

  return switch (vaultState) {
    VaultStateUnlocked(vaultId: final id) => id,
    VaultStateLocked(vaultId: final id) => id,
    _ => null,
  };
});
