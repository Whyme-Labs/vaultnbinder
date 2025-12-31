import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Endpoint for vault creation and management.
///
/// The server stores encrypted key material but never sees the plaintext VRK.
class VaultEndpoint extends Endpoint {
  /// Create a new vault.
  ///
  /// The client must provide:
  /// - keySalt: Random salt used for Argon2id key derivation
  /// - keyVerification: Hash of VRK for password verification
  /// - publicKey: Ed25519 public key for challenge-response auth
  Future<Vault> createVault(
    Session session, {
    required String vaultId,
    required ByteData keySalt,
    required ByteData keyVerification,
    required ByteData publicKey,
    String? email,
  }) async {
    // Check if vault already exists
    final existing = await Vault.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId),
    );

    if (existing != null) {
      throw AuthException(
        code: 'VAULT_EXISTS',
        message: 'A vault with this ID already exists',
      );
    }

    final now = DateTime.now().toUtc();

    final vault = Vault(
      vaultId: vaultId,
      publicKey: publicKey,
      email: email,
      keySalt: keySalt,
      keyVerification: keyVerification,
      createdAt: now,
      lastAccessedAt: now,
      isActive: true,
    );

    await Vault.db.insertRow(session, vault);

    // Create VaultAccount for usage tracking
    final account = VaultAccount(
      vaultId: vaultId,
      tier: 'free',
      storageUsedBytes: 0,
      blobCount: 0,
      deviceCount: 0,
      maxStorageBytes: 104857600, // 100 MB for free tier
      maxDevices: 2,
      maxBlobsPerDay: 100,
      createdAt: now,
      lastActiveAt: now,
    );

    await VaultAccount.db.insertRow(session, account);

    return vault;
  }

  /// Get vault metadata (for recovery/verification).
  ///
  /// Returns the vault's salt and verification hash so the client
  /// can verify the user's password locally.
  Future<Vault?> getVault(
    Session session, {
    required String vaultId,
  }) async {
    return await Vault.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId) & t.isActive.equals(true),
    );
  }

  /// Get vault by email (for recovery).
  Future<Vault?> getVaultByEmail(
    Session session, {
    required String email,
  }) async {
    return await Vault.db.findFirstRow(
      session,
      where: (t) => t.email.equals(email) & t.isActive.equals(true),
    );
  }

  /// Update key verification (password change).
  ///
  /// This is called when the user changes their password.
  /// The client re-encrypts all DEKs with the new VRK.
  Future<bool> updateKeyVerification(
    Session session, {
    required String vaultId,
    required String deviceId,
    required ByteData keySalt,
    required ByteData keyVerification,
  }) async {
    // Validate device
    final device = await Device.db.findFirstRow(
      session,
      where: (t) =>
        t.vaultId.equals(vaultId) &
        t.deviceId.equals(deviceId) &
        t.isAuthorized.equals(true),
    );

    if (device == null) {
      throw AuthException(
        code: 'DEVICE_NOT_AUTHORIZED',
        message: 'Device is not authorized for this vault',
      );
    }

    final vault = await Vault.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId),
    );

    if (vault == null) {
      return false;
    }

    await Vault.db.updateRow(
      session,
      vault.copyWith(
        keySalt: keySalt,
        keyVerification: keyVerification,
        lastAccessedAt: DateTime.now().toUtc(),
      ),
    );

    return true;
  }

  /// Deactivate a vault (soft delete).
  Future<bool> deactivateVault(
    Session session, {
    required String vaultId,
    required String deviceId,
  }) async {
    // Validate device
    final device = await Device.db.findFirstRow(
      session,
      where: (t) =>
        t.vaultId.equals(vaultId) &
        t.deviceId.equals(deviceId) &
        t.isAuthorized.equals(true),
    );

    if (device == null) {
      throw AuthException(
        code: 'DEVICE_NOT_AUTHORIZED',
        message: 'Device is not authorized for this vault',
      );
    }

    final vault = await Vault.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId),
    );

    if (vault == null) {
      return false;
    }

    await Vault.db.updateRow(
      session,
      vault.copyWith(isActive: false),
    );

    // Deauthorize all devices
    final devices = await Device.db.find(
      session,
      where: (t) => t.vaultId.equals(vaultId),
    );

    for (final d in devices) {
      await Device.db.updateRow(
        session,
        d.copyWith(isAuthorized: false),
      );
    }

    return true;
  }

  /// Check if a vault exists and is active.
  Future<bool> vaultExists(
    Session session, {
    required String vaultId,
  }) async {
    final vault = await Vault.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId) & t.isActive.equals(true),
    );
    return vault != null;
  }

  /// Update last accessed time (called on sync).
  Future<void> touchVault(
    Session session, {
    required String vaultId,
  }) async {
    final vault = await Vault.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId),
    );

    if (vault != null) {
      await Vault.db.updateRow(
        session,
        vault.copyWith(lastAccessedAt: DateTime.now().toUtc()),
      );
    }
  }
}
