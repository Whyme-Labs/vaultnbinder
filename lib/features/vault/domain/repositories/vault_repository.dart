import '../entities/vault.dart';

/// Repository for vault operations.
abstract class VaultRepository {
  /// Check if a vault exists on this device.
  Future<bool> vaultExists();

  /// Get the vault ID if it exists.
  Future<String?> getVaultId();

  /// Check if biometrics are available on this device.
  Future<bool> isBiometricsAvailable();

  /// Check if biometrics are enabled for this vault.
  Future<bool> isBiometricsEnabled();

  /// Create a new vault with the given passcode.
  ///
  /// Returns the vault creation result with IDs and root key.
  Future<VaultCreationResult> createVault({
    required String passcode,
    bool enableBiometrics = false,
  });

  /// Unlock an existing vault with passcode.
  Future<VaultUnlockResult> unlockVault({
    required String passcode,
  });

  /// Unlock vault using biometrics.
  ///
  /// Throws if biometrics are not available or not enabled.
  Future<VaultUnlockResult> unlockWithBiometrics();

  /// Lock the vault (clear the root key from memory).
  Future<void> lockVault();

  /// Check if the vault is currently unlocked.
  Future<bool> isUnlocked();

  /// Change the vault passcode.
  ///
  /// Requires the current passcode for verification.
  Future<void> changePasscode({
    required String currentPasscode,
    required String newPasscode,
  });

  /// Enable or disable biometrics.
  Future<void> setBiometricsEnabled(bool enabled);

  /// Delete the vault and all data.
  ///
  /// This is irreversible!
  Future<void> deleteVault();
}
