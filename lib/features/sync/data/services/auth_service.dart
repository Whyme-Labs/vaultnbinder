import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:vaultnbinder_client/vaultnbinder_server_client.dart';

import '../../../../encryption/data/services/seed_phrase_service.dart';

/// Service for challenge-response authentication with the server.
///
/// Uses Ed25519 signatures to prove vault ownership without passwords.
/// Tokens are stored securely and refreshed as needed.
class AuthService {
  final SeedPhraseService _seedPhraseService;
  final FlutterSecureStorage _secureStorage;
  final String _serverUrl;

  Client? _client;
  AuthToken? _currentToken;

  // Storage keys
  static const String _tokenKey = 'auth_access_token';
  static const String _tokenExpiresKey = 'auth_token_expires';
  static const String _vaultIdKey = 'auth_vault_id';
  static const String _deviceIdKey = 'auth_device_id';

  AuthService({
    required SeedPhraseService seedPhraseService,
    required FlutterSecureStorage secureStorage,
    required String serverUrl,
  })  : _seedPhraseService = seedPhraseService,
        _secureStorage = secureStorage,
        _serverUrl = serverUrl;

  /// Initialize the auth service.
  Future<void> initialize() async {
    _client = Client(_serverUrl)
      ..connectivityMonitor = FlutterConnectivityMonitor();

    // Try to load existing token
    await _loadStoredToken();
  }

  /// Dispose resources.
  void dispose() {
    _client?.close();
  }

  /// Whether we have a valid token.
  bool get isAuthenticated => _currentToken != null && !_currentToken!.isExpired;

  /// Current access token (null if not authenticated).
  String? get accessToken => _currentToken?.accessToken;

  /// Authenticate with the server using challenge-response.
  ///
  /// Returns the access token if successful.
  Future<String> authenticate({
    required String vaultId,
    required String deviceId,
    required Uint8List authPrivateKey,
  }) async {
    if (_client == null) {
      throw AuthServiceException(
        code: 'NOT_INITIALIZED',
        message: 'Auth service not initialized',
      );
    }

    // Step 1: Request a challenge
    final challenge = await _client!.auth.requestChallenge(
      vaultId: vaultId,
      deviceId: deviceId,
    );

    // Step 2: Sign the challenge
    // Use proper ByteData extraction to handle offset correctly
    final challengeData = challenge.challenge;
    final challengeBytes = challengeData.buffer.asUint8List(
      challengeData.offsetInBytes,
      challengeData.lengthInBytes,
    );
    final signature = _seedPhraseService.signMessage(
      challengeBytes,
      authPrivateKey,
    );

    // Step 3: Verify the challenge and get token
    final result = await _client!.auth.verifyChallenge(
      vaultId: vaultId,
      deviceId: deviceId,
      challenge: challenge.challenge,
      signature: ByteData.sublistView(signature),
    );

    final accessToken = result.accessToken;
    final expiresIn = result.expiresIn;

    // Store the token
    _currentToken = AuthToken(
      accessToken: accessToken,
      expiresAt: DateTime.now().add(Duration(seconds: expiresIn)),
      vaultId: vaultId,
      deviceId: deviceId,
    );

    await _saveToken();

    return accessToken;
  }

  /// Validate the current token with the server.
  ///
  /// Returns true if the token is valid.
  Future<bool> validateToken() async {
    if (_client == null || _currentToken == null) {
      return false;
    }

    if (_currentToken!.isExpired) {
      return false;
    }

    try {
      await _client!.auth.validateToken(
        accessToken: _currentToken!.accessToken,
      );
      return true;
    } catch (_) {
      // Token is invalid, clear it
      await logout();
      return false;
    }
  }

  /// Re-authenticate if the token is expired or about to expire.
  ///
  /// Returns true if re-authentication was successful or not needed.
  Future<bool> ensureAuthenticated({
    required Uint8List authPrivateKey,
  }) async {
    if (_currentToken == null) {
      return false;
    }

    // If token is still valid with margin, no need to refresh
    if (!_currentToken!.isExpiringSoon) {
      return true;
    }

    try {
      await authenticate(
        vaultId: _currentToken!.vaultId,
        deviceId: _currentToken!.deviceId,
        authPrivateKey: authPrivateKey,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Revoke the current token and logout.
  Future<void> logout() async {
    if (_client != null && _currentToken != null) {
      try {
        await _client!.auth.revokeToken(
          accessToken: _currentToken!.accessToken,
        );
      } catch (_) {
        // Ignore errors, we're logging out anyway
      }
    }

    _currentToken = null;
    await _clearStoredToken();
  }

  /// Revoke all tokens for the vault/device.
  Future<int> revokeAllTokens({
    required String vaultId,
    String? deviceId,
  }) async {
    if (_client == null) {
      throw AuthServiceException(
        code: 'NOT_INITIALIZED',
        message: 'Auth service not initialized',
      );
    }

    final count = await _client!.auth.revokeAllTokens(
      vaultId: vaultId,
      deviceId: deviceId,
    );

    // If we revoked our own tokens, clear local state
    if (_currentToken != null &&
        _currentToken!.vaultId == vaultId &&
        (deviceId == null || _currentToken!.deviceId == deviceId)) {
      _currentToken = null;
      await _clearStoredToken();
    }

    return count;
  }

  /// Load token from secure storage.
  Future<void> _loadStoredToken() async {
    try {
      final accessToken = await _secureStorage.read(key: _tokenKey);
      final expiresAtStr = await _secureStorage.read(key: _tokenExpiresKey);
      final vaultId = await _secureStorage.read(key: _vaultIdKey);
      final deviceId = await _secureStorage.read(key: _deviceIdKey);

      if (accessToken != null &&
          expiresAtStr != null &&
          vaultId != null &&
          deviceId != null) {
        final expiresAt = DateTime.parse(expiresAtStr);

        _currentToken = AuthToken(
          accessToken: accessToken,
          expiresAt: expiresAt,
          vaultId: vaultId,
          deviceId: deviceId,
        );

        // If token is expired, clear it
        if (_currentToken!.isExpired) {
          _currentToken = null;
          await _clearStoredToken();
        }
      }
    } catch (_) {
      // Ignore errors loading token
      _currentToken = null;
    }
  }

  /// Save token to secure storage.
  Future<void> _saveToken() async {
    if (_currentToken == null) return;

    await _secureStorage.write(
      key: _tokenKey,
      value: _currentToken!.accessToken,
    );
    await _secureStorage.write(
      key: _tokenExpiresKey,
      value: _currentToken!.expiresAt.toIso8601String(),
    );
    await _secureStorage.write(
      key: _vaultIdKey,
      value: _currentToken!.vaultId,
    );
    await _secureStorage.write(
      key: _deviceIdKey,
      value: _currentToken!.deviceId,
    );
  }

  /// Clear stored token.
  Future<void> _clearStoredToken() async {
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _tokenExpiresKey);
    await _secureStorage.delete(key: _vaultIdKey);
    await _secureStorage.delete(key: _deviceIdKey);
  }
}

/// Represents an authentication token.
class AuthToken {
  final String accessToken;
  final DateTime expiresAt;
  final String vaultId;
  final String deviceId;

  // Refresh token 5 minutes before expiry
  static const Duration _expiryMargin = Duration(minutes: 5);

  const AuthToken({
    required this.accessToken,
    required this.expiresAt,
    required this.vaultId,
    required this.deviceId,
  });

  /// Whether the token is expired.
  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// Whether the token is about to expire (within margin).
  bool get isExpiringSoon =>
      DateTime.now().isAfter(expiresAt.subtract(_expiryMargin));
}

/// Exception for auth service errors.
class AuthServiceException implements Exception {
  final String code;
  final String message;

  const AuthServiceException({
    required this.code,
    required this.message,
  });

  @override
  String toString() => 'AuthServiceException($code): $message';
}
