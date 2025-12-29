import 'dart:typed_data';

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
    try {
      final exists = await _repository.vaultExists();

      if (!exists) {
        state = const VaultState.needsSetup();
        return;
      }

      // Check if already unlocked (biometrics mode)
      final isUnlocked = await _repository.isUnlocked();
      if (isUnlocked) {
        final vaultId = await _repository.getVaultId();
        // In a real app, we'd get the device ID too
        if (vaultId != null) {
          // Try to get VRK if biometrics unlocked
          state = VaultState.unlocked(
            vaultId: vaultId,
            deviceId: '', // Will be set on proper unlock
          );
          return;
        }
      }

      // Vault exists but locked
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

  /// Create a new vault.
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
