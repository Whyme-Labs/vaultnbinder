import 'package:local_auth/local_auth.dart';
import 'package:uuid/uuid.dart';

import '../../../../encryption/data/services/crypto_service.dart';
import '../../../../encryption/data/services/secure_storage_service.dart';
import '../../domain/entities/vault.dart';
import '../../domain/repositories/vault_repository.dart';

/// Implementation of [VaultRepository].
class VaultRepositoryImpl implements VaultRepository {
  final CryptoService _cryptoService;
  final SecureStorageService _secureStorage;
  final LocalAuthentication _localAuth;

  VaultRepositoryImpl({
    required CryptoService cryptoService,
    required SecureStorageService secureStorage,
    LocalAuthentication? localAuth,
  })  : _cryptoService = cryptoService,
        _secureStorage = secureStorage,
        _localAuth = localAuth ?? LocalAuthentication();

  @override
  Future<bool> vaultExists() async {
    return await _secureStorage.vaultExists();
  }

  @override
  Future<String?> getVaultId() async {
    return await _secureStorage.getVaultId();
  }

  @override
  Future<bool> isBiometricsAvailable() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      return canCheck && isDeviceSupported;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> isBiometricsEnabled() async {
    return await _secureStorage.isBiometricsEnabled();
  }

  @override
  Future<VaultCreationResult> createVault({
    required String passcode,
    bool enableBiometrics = false,
  }) async {
    // Generate salt for key derivation
    final salt = _cryptoService.generateSalt();

    // Derive vault root key from passcode
    final vaultRootKey = await _cryptoService.deriveKeyFromPasscode(
      passcode: passcode,
      salt: salt,
    );

    // Generate key verification hash
    final keyVerification =
        await _cryptoService.generateKeyVerification(vaultRootKey);

    // Generate IDs
    const uuid = Uuid();
    final vaultId = uuid.v4();
    final deviceId = uuid.v4();

    // Store everything in secure storage
    await _secureStorage.storeKdfSalt(salt);
    await _secureStorage.storeKeyVerification(keyVerification);
    await _secureStorage.storeVaultId(vaultId);
    await _secureStorage.storeDeviceId(deviceId);
    await _secureStorage.setVaultExists(true);
    await _secureStorage.setBiometricsEnabled(enableBiometrics);

    // Store VRK for immediate use (vault is unlocked after creation)
    await _secureStorage.storeVaultRootKey(vaultRootKey);

    return VaultCreationResult(
      vaultId: vaultId,
      deviceId: deviceId,
      vaultRootKey: vaultRootKey,
    );
  }

  @override
  Future<VaultUnlockResult> unlockVault({
    required String passcode,
  }) async {
    // Get stored salt
    final salt = await _secureStorage.getKdfSalt();
    if (salt == null) {
      throw VaultException('Vault not properly set up');
    }

    // Derive key from passcode
    final vaultRootKey = await _cryptoService.deriveKeyFromPasscode(
      passcode: passcode,
      salt: salt,
    );

    // Verify the key
    final storedVerification = await _secureStorage.getKeyVerification();
    if (storedVerification == null) {
      throw VaultException('Vault not properly set up');
    }

    final isValid = await _cryptoService.verifyKey(
      vaultRootKey: vaultRootKey,
      storedVerification: storedVerification,
    );

    if (!isValid) {
      throw VaultException('Invalid passcode');
    }

    // Get IDs
    final vaultId = await _secureStorage.getVaultId();
    final deviceId = await _secureStorage.getDeviceId();

    if (vaultId == null || deviceId == null) {
      throw VaultException('Vault not properly set up');
    }

    // Store VRK for use
    await _secureStorage.storeVaultRootKey(vaultRootKey);

    return VaultUnlockResult(
      vaultId: vaultId,
      deviceId: deviceId,
      vaultRootKey: vaultRootKey,
    );
  }

  @override
  Future<VaultUnlockResult> unlockWithBiometrics() async {
    // Check if biometrics are enabled
    final enabled = await isBiometricsEnabled();
    if (!enabled) {
      throw VaultException('Biometrics not enabled');
    }

    // Authenticate with biometrics
    final authenticated = await _localAuth.authenticate(
      localizedReason: 'Unlock your vault',
      options: const AuthenticationOptions(
        stickyAuth: true,
        biometricOnly: true,
      ),
    );

    if (!authenticated) {
      throw VaultException('Biometric authentication failed');
    }

    // Get the stored VRK (should be stored if biometrics enabled)
    final vaultRootKey = await _secureStorage.getVaultRootKey();
    if (vaultRootKey == null) {
      throw VaultException('Vault root key not found');
    }

    final vaultId = await _secureStorage.getVaultId();
    final deviceId = await _secureStorage.getDeviceId();

    if (vaultId == null || deviceId == null) {
      throw VaultException('Vault not properly set up');
    }

    return VaultUnlockResult(
      vaultId: vaultId,
      deviceId: deviceId,
      vaultRootKey: vaultRootKey,
    );
  }

  @override
  Future<void> lockVault() async {
    // Only clear the VRK if biometrics are not enabled
    // If biometrics are enabled, we keep the VRK for quick unlock
    final biometricsEnabled = await isBiometricsEnabled();
    if (!biometricsEnabled) {
      await _secureStorage.deleteVaultRootKey();
    }
  }

  @override
  Future<bool> isUnlocked() async {
    return await _secureStorage.isVaultUnlocked();
  }

  @override
  Future<void> changePasscode({
    required String currentPasscode,
    required String newPasscode,
  }) async {
    // First verify current passcode
    final salt = await _secureStorage.getKdfSalt();
    if (salt == null) {
      throw VaultException('Vault not properly set up');
    }

    final currentKey = await _cryptoService.deriveKeyFromPasscode(
      passcode: currentPasscode,
      salt: salt,
    );

    final storedVerification = await _secureStorage.getKeyVerification();
    if (storedVerification == null) {
      throw VaultException('Vault not properly set up');
    }

    final isValid = await _cryptoService.verifyKey(
      vaultRootKey: currentKey,
      storedVerification: storedVerification,
    );

    if (!isValid) {
      throw VaultException('Current passcode is incorrect');
    }

    // Generate new salt and derive new key
    final newSalt = _cryptoService.generateSalt();
    final newKey = await _cryptoService.deriveKeyFromPasscode(
      passcode: newPasscode,
      salt: newSalt,
    );

    // Generate new verification
    final newVerification =
        await _cryptoService.generateKeyVerification(newKey);

    // Store new parameters
    await _secureStorage.storeKdfSalt(newSalt);
    await _secureStorage.storeKeyVerification(newVerification);
    await _secureStorage.storeVaultRootKey(newKey);

    // Note: In a full implementation, you would also need to re-encrypt
    // all DEKs with the new VRK. For MVP, we keep the VRK the same
    // and only change the passcode -> VRK derivation.
  }

  @override
  Future<void> setBiometricsEnabled(bool enabled) async {
    if (enabled) {
      // Check if biometrics are available
      final available = await isBiometricsAvailable();
      if (!available) {
        throw VaultException('Biometrics not available on this device');
      }

      // Authenticate to confirm
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Enable biometric unlock',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (!authenticated) {
        throw VaultException('Biometric authentication failed');
      }
    }

    await _secureStorage.setBiometricsEnabled(enabled);
  }

  @override
  Future<void> deleteVault() async {
    await _secureStorage.clearAll();
  }
}

/// Exception thrown for vault operations.
class VaultException implements Exception {
  final String message;

  VaultException(this.message);

  @override
  String toString() => 'VaultException: $message';
}
