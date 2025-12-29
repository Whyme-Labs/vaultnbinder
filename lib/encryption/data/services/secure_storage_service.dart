import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Service for OS-level secure storage (Keychain/Keystore).
///
/// Stores sensitive data like the Vault Root Key in the platform's
/// secure enclave (iOS Keychain, Android Keystore, etc.).
class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
    mOptions: MacOsOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
    lOptions: LinuxOptions(),
    wOptions: WindowsOptions(),
  );

  // Key names
  static const _vrkKey = 'vault_root_key';
  static const _kdfSaltKey = 'kdf_salt';
  static const _deviceIdKey = 'device_id';
  static const _vaultIdKey = 'vault_id';
  static const _keyVerificationKey = 'key_verification';
  static const _biometricsEnabledKey = 'biometrics_enabled';
  static const _vaultExistsKey = 'vault_exists';

  // ============================================================
  // VAULT ROOT KEY
  // ============================================================

  /// Store the Vault Root Key (only while vault is unlocked).
  Future<void> storeVaultRootKey(Uint8List vrk) async {
    await _storage.write(key: _vrkKey, value: base64Encode(vrk));
  }

  /// Retrieve the Vault Root Key.
  Future<Uint8List?> getVaultRootKey() async {
    final encoded = await _storage.read(key: _vrkKey);
    if (encoded == null) return null;
    return base64Decode(encoded);
  }

  /// Delete the Vault Root Key (lock vault).
  Future<void> deleteVaultRootKey() async {
    await _storage.delete(key: _vrkKey);
  }

  /// Check if VRK exists (vault is unlocked).
  Future<bool> isVaultUnlocked() async {
    return await _storage.containsKey(key: _vrkKey);
  }

  // ============================================================
  // KDF PARAMETERS
  // ============================================================

  /// Store KDF salt (needed to derive key from passcode).
  Future<void> storeKdfSalt(Uint8List salt) async {
    await _storage.write(key: _kdfSaltKey, value: base64Encode(salt));
  }

  /// Get KDF salt.
  Future<Uint8List?> getKdfSalt() async {
    final encoded = await _storage.read(key: _kdfSaltKey);
    if (encoded == null) return null;
    return base64Decode(encoded);
  }

  // ============================================================
  // KEY VERIFICATION
  // ============================================================

  /// Store key verification hash (to verify passcode is correct).
  Future<void> storeKeyVerification(Uint8List verification) async {
    await _storage.write(
      key: _keyVerificationKey,
      value: base64Encode(verification),
    );
  }

  /// Get key verification hash.
  Future<Uint8List?> getKeyVerification() async {
    final encoded = await _storage.read(key: _keyVerificationKey);
    if (encoded == null) return null;
    return base64Decode(encoded);
  }

  // ============================================================
  // VAULT & DEVICE IDS
  // ============================================================

  /// Store vault ID.
  Future<void> storeVaultId(String vaultId) async {
    await _storage.write(key: _vaultIdKey, value: vaultId);
  }

  /// Get vault ID.
  Future<String?> getVaultId() async {
    return await _storage.read(key: _vaultIdKey);
  }

  /// Store device ID.
  Future<void> storeDeviceId(String deviceId) async {
    await _storage.write(key: _deviceIdKey, value: deviceId);
  }

  /// Get device ID.
  Future<String?> getDeviceId() async {
    return await _storage.read(key: _deviceIdKey);
  }

  // ============================================================
  // VAULT EXISTS FLAG
  // ============================================================

  /// Mark that a vault has been created.
  Future<void> setVaultExists(bool exists) async {
    await _storage.write(key: _vaultExistsKey, value: exists.toString());
  }

  /// Check if a vault has been created.
  Future<bool> vaultExists() async {
    final value = await _storage.read(key: _vaultExistsKey);
    return value == 'true';
  }

  // ============================================================
  // BIOMETRICS
  // ============================================================

  /// Set whether biometrics are enabled.
  Future<void> setBiometricsEnabled(bool enabled) async {
    await _storage.write(key: _biometricsEnabledKey, value: enabled.toString());
  }

  /// Check if biometrics are enabled.
  Future<bool> isBiometricsEnabled() async {
    final value = await _storage.read(key: _biometricsEnabledKey);
    return value == 'true';
  }

  // ============================================================
  // CLEANUP
  // ============================================================

  /// Clear all secure storage (factory reset).
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  /// Lock vault (clear only runtime secrets, keep setup data).
  Future<void> lockVault() async {
    await _storage.delete(key: _vrkKey);
  }
}
