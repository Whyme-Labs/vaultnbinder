import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:ed25519_edwards/ed25519_edwards.dart' as ed25519;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Endpoint for permissionless challenge-response authentication.
///
/// Uses Ed25519 signatures to verify vault ownership without passwords.
class AuthEndpoint extends Endpoint {
  static const int _challengeBytes = 32;
  static const Duration _challengeExpiry = Duration(minutes: 5);
  static const Duration _tokenExpiry = Duration(hours: 1);

  /// Request an authentication challenge.
  ///
  /// The client must sign this challenge with their Ed25519 private key
  /// and return it via [verifyChallenge].
  Future<AuthChallenge> requestChallenge(
    Session session, {
    required String vaultId,
    required String deviceId,
  }) async {
    // Verify vault exists
    final vault = await Vault.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId) & t.isActive.equals(true),
    );

    if (vault == null) {
      throw AuthException(
        code: 'VAULT_NOT_FOUND',
        message: 'Vault not found or inactive',
      );
    }

    // Generate random challenge
    final random = Random.secure();
    final challengeBytes = Uint8List(_challengeBytes);
    for (var i = 0; i < _challengeBytes; i++) {
      challengeBytes[i] = random.nextInt(256);
    }

    final now = DateTime.now().toUtc();
    final expiresAt = now.add(_challengeExpiry);

    // Clean up old challenges for this vault/device
    await AuthChallenge.db.deleteWhere(
      session,
      where: (t) =>
          (t.vaultId.equals(vaultId) & t.deviceId.equals(deviceId)) |
          (t.expiresAt < now),
    );

    // Create new challenge
    final challenge = AuthChallenge(
      vaultId: vaultId,
      deviceId: deviceId,
      challenge: ByteData.sublistView(challengeBytes),
      expiresAt: expiresAt,
      isUsed: false,
      createdAt: now,
    );

    await AuthChallenge.db.insertRow(session, challenge);
    return challenge;
  }

  /// Verify a signed challenge and issue an access token.
  ///
  /// The client signs the challenge bytes with their Ed25519 private key.
  /// If the signature is valid, an access token is issued.
  Future<AuthResponse> verifyChallenge(
    Session session, {
    required String vaultId,
    required String deviceId,
    required ByteData challenge,
    required ByteData signature,
  }) async {
    final now = DateTime.now().toUtc();

    // Find the challenge
    final storedChallenge = await AuthChallenge.db.findFirstRow(
      session,
      where: (t) =>
          t.vaultId.equals(vaultId) &
          t.deviceId.equals(deviceId) &
          t.isUsed.equals(false) &
          (t.expiresAt > now),
    );

    if (storedChallenge == null) {
      throw AuthException(
        code: 'CHALLENGE_INVALID',
        message: 'Challenge not found, expired, or already used',
      );
    }

    // Verify challenge matches (handle ByteData offset correctly)
    final storedData = storedChallenge.challenge;
    final storedBytes = storedData.buffer.asUint8List(
      storedData.offsetInBytes,
      storedData.lengthInBytes,
    );
    final providedBytes = challenge.buffer.asUint8List(
      challenge.offsetInBytes,
      challenge.lengthInBytes,
    );
    if (!_constantTimeCompare(storedBytes, providedBytes)) {
      throw AuthException(
        code: 'CHALLENGE_MISMATCH',
        message: 'Challenge does not match',
      );
    }

    // Get vault to retrieve public key
    final vault = await Vault.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId),
    );

    if (vault == null || vault.publicKey == null) {
      throw AuthException(
        code: 'VAULT_NO_PUBLIC_KEY',
        message: 'Vault does not have a public key registered',
      );
    }

    // Verify signature (handle ByteData offset correctly)
    final pubKeyData = vault.publicKey!;
    final publicKeyBytes = pubKeyData.buffer.asUint8List(
      pubKeyData.offsetInBytes,
      pubKeyData.lengthInBytes,
    );
    final signatureBytes = signature.buffer.asUint8List(
      signature.offsetInBytes,
      signature.lengthInBytes,
    );

    final isValid = _verifySignature(
      storedBytes,
      signatureBytes,
      publicKeyBytes,
    );

    if (!isValid) {
      throw AuthException(
        code: 'SIGNATURE_INVALID',
        message: 'Signature verification failed',
      );
    }

    // Mark challenge as used
    await AuthChallenge.db.updateRow(
      session,
      storedChallenge.copyWith(isUsed: true),
    );

    // Generate access token (simple JWT-like structure)
    final tokenData = {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'iat': now.millisecondsSinceEpoch,
      'exp': now.add(_tokenExpiry).millisecondsSinceEpoch,
    };

    final tokenJson = jsonEncode(tokenData);
    final tokenBytes = utf8.encode(tokenJson);
    final tokenBase64 = base64Url.encode(tokenBytes);

    // Hash token for storage
    final tokenHash = sha256.convert(utf8.encode(tokenBase64)).toString();

    // Store token
    final authToken = AuthToken(
      vaultId: vaultId,
      deviceId: deviceId,
      tokenHash: tokenHash,
      expiresAt: now.add(_tokenExpiry),
      isRevoked: false,
      issuedAt: now,
    );

    await AuthToken.db.insertRow(session, authToken);

    // Update vault last accessed
    await Vault.db.updateRow(
      session,
      vault.copyWith(lastAccessedAt: now),
    );

    return AuthResponse(
      accessToken: tokenBase64,
      expiresIn: _tokenExpiry.inSeconds,
      tokenType: 'Bearer',
    );
  }

  /// Validate an access token.
  ///
  /// Returns the vault and device IDs if valid, throws if invalid.
  Future<TokenInfo> validateToken(
    Session session, {
    required String accessToken,
  }) async {
    final now = DateTime.now().toUtc();

    // Hash token to look up
    final tokenHash = sha256.convert(utf8.encode(accessToken)).toString();

    // Find token
    final storedToken = await AuthToken.db.findFirstRow(
      session,
      where: (t) =>
          t.tokenHash.equals(tokenHash) &
          t.isRevoked.equals(false) &
          (t.expiresAt > now),
    );

    if (storedToken == null) {
      throw AuthException(
        code: 'TOKEN_INVALID',
        message: 'Token not found, expired, or revoked',
      );
    }

    return TokenInfo(
      vaultId: storedToken.vaultId,
      deviceId: storedToken.deviceId,
    );
  }

  /// Revoke an access token.
  Future<bool> revokeToken(
    Session session, {
    required String accessToken,
  }) async {
    final tokenHash = sha256.convert(utf8.encode(accessToken)).toString();

    final token = await AuthToken.db.findFirstRow(
      session,
      where: (t) => t.tokenHash.equals(tokenHash),
    );

    if (token == null) {
      return false;
    }

    await AuthToken.db.updateRow(
      session,
      token.copyWith(isRevoked: true),
    );

    return true;
  }

  /// Revoke all tokens for a vault/device.
  Future<int> revokeAllTokens(
    Session session, {
    required String vaultId,
    String? deviceId,
  }) async {
    final tokens = await AuthToken.db.find(
      session,
      where: (t) {
        var condition = t.vaultId.equals(vaultId) & t.isRevoked.equals(false);
        if (deviceId != null) {
          condition = condition & t.deviceId.equals(deviceId);
        }
        return condition;
      },
    );

    for (final token in tokens) {
      await AuthToken.db.updateRow(
        session,
        token.copyWith(isRevoked: true),
      );
    }

    return tokens.length;
  }

  /// Verify Ed25519 signature.
  bool _verifySignature(
    Uint8List message,
    Uint8List signature,
    Uint8List publicKeyBytes,
  ) {
    try {
      final publicKey = ed25519.PublicKey(publicKeyBytes);
      return ed25519.verify(publicKey, message, signature);
    } catch (_) {
      return false;
    }
  }

  /// Constant-time comparison to prevent timing attacks.
  bool _constantTimeCompare(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a[i] ^ b[i];
    }
    return result == 0;
  }
}
