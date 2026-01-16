import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keys for secure storage access.
class SecureStorageKeys {
  static const String authPrivateKey = 'auth_private_key';
  static const String authPublicKey = 'auth_public_key';
  static const String encryptedVrkBackup = 'encrypted_vrk_backup';
  static const String vaultUpgraded = 'vault_upgraded';
}

/// Service for OS-level secure storage (Keychain/Keystore).
///
/// Stores sensitive data like the Vault Root Key in the platform's
/// secure enclave (iOS Keychain, Android Keystore, etc.).
///
/// On macOS debug builds without code signing, falls back to SharedPreferences.
/// WARNING: SharedPreferences is NOT secure - only use for development.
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

  /// Whether to use SharedPreferences fallback (detected on first use)
  static bool? _useSharedPrefsFallback;
  static SharedPreferences? _prefs;

  /// Check if we should use SharedPreferences fallback
  static Future<bool> _shouldUseFallback() async {
    if (_useSharedPrefsFallback != null) return _useSharedPrefsFallback!;

    // Only consider fallback on macOS in debug mode
    if (!kDebugMode || !Platform.isMacOS) {
      _useSharedPrefsFallback = false;
      return false;
    }

    // Always use SharedPreferences for macOS debug builds to ensure consistency
    // Keychain can fail intermittently on unsigned debug builds, causing data loss
    debugPrint('SecureStorage: Using SharedPreferences fallback (macOS debug)');
    _useSharedPrefsFallback = true;
    _prefs = await SharedPreferences.getInstance();
    return _useSharedPrefsFallback!;
  }

  /// Get SharedPreferences instance for fallback
  static Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  /// Read from storage with fallback
  static Future<String?> _read(String key) async {
    if (await _shouldUseFallback()) {
      final prefs = await _getPrefs();
      final value = prefs.getString('secure_$key');
      debugPrint('SecureStorage: Read $key = ${value != null ? '${value.length} chars' : 'null'}');
      return value;
    }
    final value = await _storage.read(key: key);
    debugPrint('SecureStorage: Read (Keychain) $key = ${value != null ? '${value.length} chars' : 'null'}');
    return value;
  }

  /// Write to storage with fallback
  static Future<void> _write(String key, String value) async {
    if (await _shouldUseFallback()) {
      final prefs = await _getPrefs();
      await prefs.setString('secure_$key', value);
      debugPrint('SecureStorage: Wrote $key (${value.length} chars)');
      return;
    }
    await _storage.write(key: key, value: value);
    debugPrint('SecureStorage: Wrote (Keychain) $key (${value.length} chars)');
  }

  /// Delete from storage with fallback
  static Future<void> _delete(String key) async {
    if (await _shouldUseFallback()) {
      final prefs = await _getPrefs();
      await prefs.remove('secure_$key');
      return;
    }
    await _storage.delete(key: key);
  }

  /// Check if key exists with fallback
  static Future<bool> _containsKey(String key) async {
    if (await _shouldUseFallback()) {
      final prefs = await _getPrefs();
      return prefs.containsKey('secure_$key');
    }
    return await _storage.containsKey(key: key);
  }

  /// Delete all with fallback
  static Future<void> _deleteAll() async {
    if (await _shouldUseFallback()) {
      final prefs = await _getPrefs();
      final keys = prefs.getKeys().where((k) => k.startsWith('secure_')).toList();
      for (final key in keys) {
        await prefs.remove(key);
      }
      return;
    }
    await _storage.deleteAll();
  }

  // Key names
  static const _vrkKey = 'vault_root_key';
  static const _kdfSaltKey = 'kdf_salt';
  static const _deviceIdKey = 'device_id';
  static const _vaultIdKey = 'vault_id';
  static const _keyVerificationKey = 'key_verification';
  static const _biometricsEnabledKey = 'biometrics_enabled';
  static const _vaultExistsKey = 'vault_exists';
  static const _vrkVerificationKey = 'vrk_verification';
  static const _authPublicKeyKey = 'auth_public_key';
  static const _authPrivateKeyKey = 'auth_private_key';
  static const _encryptedVrkBackupKey = 'encrypted_vrk_backup';
  static const _vaultUpgradedKey = 'vault_upgraded';

  // ============================================================
  // VAULT ROOT KEY
  // ============================================================

  /// Store the Vault Root Key (only while vault is unlocked).
  Future<void> storeVaultRootKey(Uint8List vrk) async {
    await _write(_vrkKey, base64Encode(vrk));
  }

  /// Retrieve the Vault Root Key.
  Future<Uint8List?> getVaultRootKey() async {
    final encoded = await _read(_vrkKey);
    if (encoded == null) return null;
    return base64Decode(encoded);
  }

  /// Delete the Vault Root Key (lock vault).
  Future<void> deleteVaultRootKey() async {
    await _delete(_vrkKey);
  }

  /// Check if VRK exists (vault is unlocked).
  Future<bool> isVaultUnlocked() async {
    return await _containsKey(_vrkKey);
  }

  // ============================================================
  // KDF PARAMETERS
  // ============================================================

  /// Store KDF salt (needed to derive key from passcode).
  Future<void> storeKdfSalt(Uint8List salt) async {
    await _write(_kdfSaltKey, base64Encode(salt));
  }

  /// Get KDF salt.
  Future<Uint8List?> getKdfSalt() async {
    final encoded = await _read(_kdfSaltKey);
    if (encoded == null) return null;
    return base64Decode(encoded);
  }

  // ============================================================
  // KEY VERIFICATION
  // ============================================================

  /// Store key verification hash (to verify passcode is correct).
  Future<void> storeKeyVerification(Uint8List verification) async {
    await _write(_keyVerificationKey, base64Encode(verification));
  }

  /// Get key verification hash.
  Future<Uint8List?> getKeyVerification() async {
    final encoded = await _read(_keyVerificationKey);
    if (encoded == null) return null;
    return base64Decode(encoded);
  }

  // ============================================================
  // VAULT & DEVICE IDS
  // ============================================================

  /// Store vault ID.
  Future<void> storeVaultId(String vaultId) async {
    await _write(_vaultIdKey, vaultId);
  }

  /// Get vault ID.
  Future<String?> getVaultId() async {
    return await _read(_vaultIdKey);
  }

  /// Store device ID.
  Future<void> storeDeviceId(String deviceId) async {
    await _write(_deviceIdKey, deviceId);
  }

  /// Get device ID.
  Future<String?> getDeviceId() async {
    return await _read(_deviceIdKey);
  }

  // ============================================================
  // VAULT EXISTS FLAG
  // ============================================================

  /// Mark that a vault has been created.
  Future<void> setVaultExists(bool exists) async {
    await _write(_vaultExistsKey, exists.toString());
  }

  /// Check if a vault has been created.
  Future<bool> vaultExists() async {
    final value = await _read(_vaultExistsKey);
    return value == 'true';
  }

  // ============================================================
  // BIOMETRICS
  // ============================================================

  /// Set whether biometrics are enabled.
  Future<void> setBiometricsEnabled(bool enabled) async {
    await _write(_biometricsEnabledKey, enabled.toString());
  }

  /// Check if biometrics are enabled.
  Future<bool> isBiometricsEnabled() async {
    final value = await _read(_biometricsEnabledKey);
    return value == 'true';
  }

  // ============================================================
  // VRK VERIFICATION (for seed phrase recovery)
  // ============================================================

  /// Store VRK verification (to verify seed phrase restores correct VRK).
  Future<void> storeVrkVerification(Uint8List verification) async {
    await _write(_vrkVerificationKey, base64Encode(verification));
  }

  /// Get VRK verification.
  Future<Uint8List?> getVrkVerification() async {
    final encoded = await _read(_vrkVerificationKey);
    if (encoded == null) return null;
    return base64Decode(encoded);
  }

  // ============================================================
  // AUTH KEYS (Ed25519 for server auth)
  // ============================================================

  /// Store Ed25519 public key for server authentication.
  Future<void> storeAuthPublicKey(Uint8List publicKey) async {
    await _write(_authPublicKeyKey, base64Encode(publicKey));
  }

  /// Get Ed25519 public key.
  Future<Uint8List?> getAuthPublicKey() async {
    final encoded = await _read(_authPublicKeyKey);
    if (encoded == null) return null;
    return base64Decode(encoded);
  }

  /// Store Ed25519 private key for server authentication.
  Future<void> storeAuthPrivateKey(Uint8List privateKey) async {
    await _write(_authPrivateKeyKey, base64Encode(privateKey));
  }

  /// Get Ed25519 private key.
  Future<Uint8List?> getAuthPrivateKey() async {
    final encoded = await _read(_authPrivateKeyKey);
    if (encoded == null) return null;
    return base64Decode(encoded);
  }

  // ============================================================
  // ENCRYPTED VRK BACKUP (for seed phrase recovery)
  // ============================================================

  /// Store encrypted VRK backup (for legacy vault upgrades).
  Future<void> storeEncryptedVrkBackup(Uint8List encryptedVrk) async {
    await _write(_encryptedVrkBackupKey, base64Encode(encryptedVrk));
  }

  /// Get encrypted VRK backup.
  Future<Uint8List?> getEncryptedVrkBackup() async {
    final encoded = await _read(_encryptedVrkBackupKey);
    if (encoded == null) return null;
    return base64Decode(encoded);
  }

  // ============================================================
  // VAULT UPGRADED FLAG
  // ============================================================

  /// Mark vault as upgraded to seed phrase system.
  Future<void> setVaultUpgraded(bool upgraded) async {
    await _write(_vaultUpgradedKey, upgraded.toString());
  }

  /// Check if vault has been upgraded.
  Future<bool> isVaultUpgraded() async {
    final value = await _read(_vaultUpgradedKey);
    return value == 'true';
  }

  // ============================================================
  // GENERIC KEY-VALUE (for settings/flags)
  // ============================================================

  /// Read a string value by key.
  Future<String?> read(String key) async {
    return await _read(key);
  }

  /// Write a string value by key.
  Future<void> write(String key, String value) async {
    await _write(key, value);
  }

  /// Delete a value by key.
  Future<void> delete(String key) async {
    await _delete(key);
  }

  // ============================================================
  // CLEANUP
  // ============================================================

  /// Clear all secure storage (factory reset).
  Future<void> clearAll() async {
    await _deleteAll();
  }

  /// Lock vault (clear only runtime secrets, keep setup data).
  Future<void> lockVault() async {
    await _delete(_vrkKey);
  }
}
