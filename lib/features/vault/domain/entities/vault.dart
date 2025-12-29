import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';

part 'vault.freezed.dart';

/// Represents the vault's unlocked state with access to the root key.
@freezed
sealed class VaultState with _$VaultState {
  /// Initial state - checking if vault exists.
  const factory VaultState.initial() = VaultStateInitial;

  /// Vault exists but is locked.
  const factory VaultState.locked({
    required String vaultId,
    required bool biometricsAvailable,
    required bool biometricsEnabled,
  }) = VaultStateLocked;

  /// No vault exists yet - needs setup.
  const factory VaultState.needsSetup() = VaultStateNeedsSetup;

  /// Currently unlocking the vault.
  const factory VaultState.unlocking() = VaultStateUnlocking;

  /// Vault is unlocked and ready to use.
  const factory VaultState.unlocked({
    required String vaultId,
    required String deviceId,
    @Default(null) Uint8List? vaultRootKey,
  }) = VaultStateUnlocked;

  /// Error state.
  const factory VaultState.error({
    required String message,
    @Default(null) VaultState? previousState,
  }) = VaultStateError;
}

/// Result of creating a new vault.
class VaultCreationResult {
  final String vaultId;
  final String deviceId;
  final Uint8List vaultRootKey;

  const VaultCreationResult({
    required this.vaultId,
    required this.deviceId,
    required this.vaultRootKey,
  });
}

/// Result of unlocking an existing vault.
class VaultUnlockResult {
  final String vaultId;
  final String deviceId;
  final Uint8List vaultRootKey;

  const VaultUnlockResult({
    required this.vaultId,
    required this.deviceId,
    required this.vaultRootKey,
  });
}
