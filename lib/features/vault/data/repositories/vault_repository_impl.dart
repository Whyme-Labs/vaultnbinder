import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:uuid/uuid.dart';

import '../../../../encryption/data/services/crypto_service.dart';
import '../../../../encryption/data/services/secure_storage_service.dart';
import '../../../../encryption/data/services/seed_phrase_service.dart';
import '../../domain/entities/vault.dart';
import '../../domain/repositories/vault_repository.dart';

/// Implementation of [VaultRepository].
class VaultRepositoryImpl implements VaultRepository {
  final CryptoService _cryptoService;
  final SecureStorageService _secureStorage;
  final SeedPhraseService _seedPhraseService;
  final LocalAuthentication _localAuth;

  VaultRepositoryImpl({
    required CryptoService cryptoService,
    required SecureStorageService secureStorage,
    SeedPhraseService? seedPhraseService,
    LocalAuthentication? localAuth,
  })  : _cryptoService = cryptoService,
        _secureStorage = secureStorage,
        _seedPhraseService = seedPhraseService ?? SeedPhraseService(),
        _localAuth = localAuth ?? LocalAuthentication();

  @override
  Future<bool> vaultExists() async {
    final exists = await _secureStorage.vaultExists();
    debugPrint('VaultRepository: vaultExists() = $exists');
    return exists;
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
    debugPrint('VaultRepository: Creating vault...');

    // Generate salt for key derivation
    final salt = _cryptoService.generateSalt();
    debugPrint('VaultRepository: Generated salt: ${salt.length} bytes');

    // Derive vault root key from passcode
    final vaultRootKey = await _cryptoService.deriveKeyFromPasscode(
      passcode: passcode,
      salt: salt,
    );
    debugPrint('VaultRepository: Derived VRK: ${vaultRootKey.length} bytes');

    // Generate key verification hash
    final keyVerification =
        await _cryptoService.generateKeyVerification(vaultRootKey);
    debugPrint('VaultRepository: Generated verification: ${keyVerification.length} bytes');

    // Generate IDs
    const uuid = Uuid();
    final vaultId = uuid.v4();
    final deviceId = uuid.v4();
    debugPrint('VaultRepository: Generated IDs - vault: $vaultId, device: $deviceId');

    // Store everything in secure storage
    debugPrint('VaultRepository: Storing to secure storage...');
    await _secureStorage.storeKdfSalt(salt);
    debugPrint('VaultRepository: Stored salt');
    await _secureStorage.storeKeyVerification(keyVerification);
    debugPrint('VaultRepository: Stored verification');
    await _secureStorage.storeVaultId(vaultId);
    debugPrint('VaultRepository: Stored vaultId');
    await _secureStorage.storeDeviceId(deviceId);
    debugPrint('VaultRepository: Stored deviceId');
    await _secureStorage.setVaultExists(true);
    debugPrint('VaultRepository: Set vaultExists=true');
    await _secureStorage.setBiometricsEnabled(enableBiometrics);
    debugPrint('VaultRepository: Set biometrics=$enableBiometrics');

    // Store VRK for immediate use (vault is unlocked after creation)
    await _secureStorage.storeVaultRootKey(vaultRootKey);
    debugPrint('VaultRepository: Stored VRK, vault creation complete!');

    return VaultCreationResult(
      vaultId: vaultId,
      deviceId: deviceId,
      vaultRootKey: vaultRootKey,
    );
  }

  @override
  Future<VaultCreationResult> createVaultFromSeed({
    required String mnemonic,
    required String passcode,
    bool enableBiometrics = false,
  }) async {
    debugPrint('VaultRepository: Creating vault from seed phrase...');

    // Validate mnemonic
    if (!_seedPhraseService.validateMnemonic(mnemonic)) {
      throw VaultException('Invalid recovery phrase');
    }

    // Derive keys from mnemonic
    final derivedKeys = await _seedPhraseService.deriveKeysFromMnemonic(mnemonic);
    debugPrint('VaultRepository: Derived keys from seed - vaultId: ${derivedKeys.vaultId}');

    // Use the seed-derived VRK
    final vaultRootKey = derivedKeys.vaultRootKey;
    final vaultId = derivedKeys.vaultId;

    // Generate salt for passcode-based key derivation
    // This is used for local unlock only, not for the actual VRK
    final salt = _cryptoService.generateSalt();
    debugPrint('VaultRepository: Generated salt for passcode: ${salt.length} bytes');

    // Derive a passcode verification key
    final passcodeKey = await _cryptoService.deriveKeyFromPasscode(
      passcode: passcode,
      salt: salt,
    );

    // Generate verification from passcode key (not VRK)
    final passcodeVerification = await _cryptoService.generateKeyVerification(passcodeKey);
    debugPrint('VaultRepository: Generated passcode verification');

    // Generate verification from VRK for recovery
    final vrkVerification = await _cryptoService.generateKeyVerification(vaultRootKey);

    // Generate device ID
    const uuid = Uuid();
    final deviceId = uuid.v4();
    debugPrint('VaultRepository: Generated device ID: $deviceId');

    // Store everything in secure storage
    debugPrint('VaultRepository: Storing to secure storage...');
    await _secureStorage.storeKdfSalt(salt);
    await _secureStorage.storeKeyVerification(passcodeVerification);
    await _secureStorage.storeVaultId(vaultId);
    await _secureStorage.storeDeviceId(deviceId);
    await _secureStorage.setVaultExists(true);
    await _secureStorage.setBiometricsEnabled(enableBiometrics);

    // Store the actual VRK (seed-derived)
    await _secureStorage.storeVaultRootKey(vaultRootKey);

    // Store the VRK verification for recovery scenarios
    await _secureStorage.storeVrkVerification(vrkVerification);

    // Store the auth public key for server authentication
    await _secureStorage.storeAuthPublicKey(derivedKeys.authKeyPair.publicKey);
    await _secureStorage.storeAuthPrivateKey(derivedKeys.authKeyPair.privateKey);

    debugPrint('VaultRepository: Vault creation from seed complete!');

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
    debugPrint('VaultRepository: Starting unlock...');

    // Get stored salt
    final salt = await _secureStorage.getKdfSalt();
    debugPrint('VaultRepository: Salt retrieved: ${salt != null ? '${salt.length} bytes' : 'null'}');
    if (salt == null) {
      throw VaultException('Vault not properly set up (no salt)');
    }

    // Derive key from passcode
    debugPrint('VaultRepository: Deriving key from passcode...');
    final vaultRootKey = await _cryptoService.deriveKeyFromPasscode(
      passcode: passcode,
      salt: salt,
    );
    debugPrint('VaultRepository: Key derived: ${vaultRootKey.length} bytes');

    // Verify the key
    final storedVerification = await _secureStorage.getKeyVerification();
    debugPrint('VaultRepository: Verification retrieved: ${storedVerification != null ? '${storedVerification.length} bytes' : 'null'}');
    if (storedVerification == null) {
      throw VaultException('Vault not properly set up (no verification)');
    }

    final isValid = await _cryptoService.verifyKey(
      vaultRootKey: vaultRootKey,
      storedVerification: storedVerification,
    );
    debugPrint('VaultRepository: Key valid: $isValid');

    if (!isValid) {
      throw VaultException('Invalid passcode');
    }

    // Get IDs
    final vaultId = await _secureStorage.getVaultId();
    final deviceId = await _secureStorage.getDeviceId();
    debugPrint('VaultRepository: VaultId: $vaultId, DeviceId: $deviceId');

    if (vaultId == null || deviceId == null) {
      throw VaultException('Vault not properly set up (no IDs)');
    }

    // Store VRK for use
    debugPrint('VaultRepository: Storing VRK...');
    await _secureStorage.storeVaultRootKey(vaultRootKey);
    debugPrint('VaultRepository: Unlock complete!');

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
    final isUnlocked = await _secureStorage.isVaultUnlocked();
    debugPrint('VaultRepository: isUnlocked() = $isUnlocked');
    return isUnlocked;
  }

  @override
  Future<Uint8List?> getStoredVaultRootKey() async {
    return await _secureStorage.getVaultRootKey();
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
