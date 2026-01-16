/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i1;
import 'package:serverpod_client/serverpod_client.dart' as _i2;
import 'dart:async' as _i3;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i4;
import 'package:vaultnbinder_client/src/protocol/auth_challenge.dart' as _i5;
import 'package:vaultnbinder_client/src/protocol/auth_response.dart' as _i6;
import 'dart:typed_data' as _i7;
import 'package:vaultnbinder_client/src/protocol/token_info.dart' as _i8;
import 'package:vaultnbinder_client/src/protocol/cloud_backup.dart' as _i9;
import 'package:vaultnbinder_client/src/protocol/device.dart' as _i10;
import 'package:vaultnbinder_client/src/protocol/model_download_info.dart'
    as _i11;
import 'package:vaultnbinder_client/src/protocol/sync_response.dart' as _i12;
import 'package:vaultnbinder_client/src/protocol/sync_result.dart' as _i13;
import 'package:vaultnbinder_client/src/protocol/cipher_blob.dart' as _i14;
import 'package:vaultnbinder_client/src/protocol/vault.dart' as _i15;
import 'package:vaultnbinder_client/src/protocol/greetings/greeting.dart'
    as _i16;
import 'protocol.dart' as _i17;

/// By extending [EmailIdpBaseEndpoint], the email identity provider endpoints
/// are made available on the server and enable the corresponding sign-in widget
/// on the client.
/// {@category Endpoint}
class EndpointEmailIdp extends _i1.EndpointEmailIdpBase {
  EndpointEmailIdp(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _i3.Future<_i4.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_i4.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Always returns a account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  @override
  _i3.Future<_i2.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_i2.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _i3.Future<String> verifyRegistrationCode({
    required _i2.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _i3.Future<_i4.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_i4.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _i3.Future<_i2.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_i2.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _i3.Future<String> verifyPasswordResetCode({
    required _i2.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _i3.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _i4.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _i3.Future<_i4.AuthSuccess> refreshAccessToken({
    required String refreshToken,
  }) => caller.callServerEndpoint<_i4.AuthSuccess>(
    'jwtRefresh',
    'refreshAccessToken',
    {'refreshToken': refreshToken},
    authenticated: false,
  );
}

/// Endpoint for permissionless challenge-response authentication.
///
/// Uses Ed25519 signatures to verify vault ownership without passwords.
/// {@category Endpoint}
class EndpointAuth extends _i2.EndpointRef {
  EndpointAuth(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'auth';

  /// Request an authentication challenge.
  ///
  /// The client must sign this challenge with their Ed25519 private key
  /// and return it via [verifyChallenge].
  _i3.Future<_i5.AuthChallenge> requestChallenge({
    required String vaultId,
    required String deviceId,
  }) => caller.callServerEndpoint<_i5.AuthChallenge>(
    'auth',
    'requestChallenge',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
    },
  );

  /// Verify a signed challenge and issue an access token.
  ///
  /// The client signs the challenge bytes with their Ed25519 private key.
  /// If the signature is valid, an access token is issued.
  _i3.Future<_i6.AuthResponse> verifyChallenge({
    required String vaultId,
    required String deviceId,
    required _i7.ByteData challenge,
    required _i7.ByteData signature,
  }) => caller.callServerEndpoint<_i6.AuthResponse>(
    'auth',
    'verifyChallenge',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'challenge': challenge,
      'signature': signature,
    },
  );

  /// Validate an access token.
  ///
  /// Returns the vault and device IDs if valid, throws if invalid.
  _i3.Future<_i8.TokenInfo> validateToken({required String accessToken}) =>
      caller.callServerEndpoint<_i8.TokenInfo>(
        'auth',
        'validateToken',
        {'accessToken': accessToken},
      );

  /// Revoke an access token.
  _i3.Future<bool> revokeToken({required String accessToken}) =>
      caller.callServerEndpoint<bool>(
        'auth',
        'revokeToken',
        {'accessToken': accessToken},
      );

  /// Revoke all tokens for a vault/device.
  _i3.Future<int> revokeAllTokens({
    required String vaultId,
    String? deviceId,
  }) => caller.callServerEndpoint<int>(
    'auth',
    'revokeAllTokens',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
    },
  );
}

/// Endpoint for cloud backup operations.
///
/// Stores encrypted vault snapshots in the cloud.
/// {@category Endpoint}
class EndpointBackup extends _i2.EndpointRef {
  EndpointBackup(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'backup';

  /// Create a cloud backup.
  ///
  /// The backup is a complete encrypted snapshot of the vault.
  _i3.Future<_i9.CloudBackup> createBackup({
    required String vaultId,
    required String deviceId,
    required String backupId,
    required _i7.ByteData encryptedData,
    String? label,
  }) => caller.callServerEndpoint<_i9.CloudBackup>(
    'backup',
    'createBackup',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'backupId': backupId,
      'encryptedData': encryptedData,
      'label': label,
    },
  );

  /// List all backups for a vault.
  _i3.Future<List<_i9.CloudBackup>> listBackups({
    required String vaultId,
    required String deviceId,
  }) => caller.callServerEndpoint<List<_i9.CloudBackup>>(
    'backup',
    'listBackups',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
    },
  );

  /// Get a specific backup.
  _i3.Future<_i9.CloudBackup?> getBackup({
    required String vaultId,
    required String deviceId,
    required String backupId,
  }) => caller.callServerEndpoint<_i9.CloudBackup?>(
    'backup',
    'getBackup',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'backupId': backupId,
    },
  );

  /// Download backup data (returns just the encrypted data).
  _i3.Future<_i7.ByteData?> downloadBackup({
    required String vaultId,
    required String deviceId,
    required String backupId,
  }) => caller.callServerEndpoint<_i7.ByteData?>(
    'backup',
    'downloadBackup',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'backupId': backupId,
    },
  );

  /// Delete a specific backup.
  _i3.Future<bool> deleteBackup({
    required String vaultId,
    required String deviceId,
    required String backupId,
  }) => caller.callServerEndpoint<bool>(
    'backup',
    'deleteBackup',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'backupId': backupId,
    },
  );

  /// Get backup count and total size for a vault.
  _i3.Future<Map<String, dynamic>> getBackupStats({
    required String vaultId,
    required String deviceId,
  }) => caller.callServerEndpoint<Map<String, dynamic>>(
    'backup',
    'getBackupStats',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
    },
  );
}

/// Endpoint for device registration and management.
/// {@category Endpoint}
class EndpointDevice extends _i2.EndpointRef {
  EndpointDevice(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'device';

  /// Register a new device for a vault.
  ///
  /// Returns the registered device if successful.
  _i3.Future<_i10.Device> registerDevice({
    required String vaultId,
    required String deviceId,
    required String deviceName,
    required String platform,
    String? pushToken,
  }) => caller.callServerEndpoint<_i10.Device>(
    'device',
    'registerDevice',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'deviceName': deviceName,
      'platform': platform,
      'pushToken': pushToken,
    },
  );

  /// Update device information.
  _i3.Future<_i10.Device> updateDevice({
    required String vaultId,
    required String deviceId,
    String? deviceName,
    String? pushToken,
  }) => caller.callServerEndpoint<_i10.Device>(
    'device',
    'updateDevice',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'deviceName': deviceName,
      'pushToken': pushToken,
    },
  );

  /// Get all devices registered to a vault.
  _i3.Future<List<_i10.Device>> getDevices({required String vaultId}) =>
      caller.callServerEndpoint<List<_i10.Device>>(
        'device',
        'getDevices',
        {'vaultId': vaultId},
      );

  /// Deauthorize a device (revoke access).
  _i3.Future<bool> deauthorizeDevice({
    required String vaultId,
    required String deviceId,
    required String requestingDeviceId,
  }) => caller.callServerEndpoint<bool>(
    'device',
    'deauthorizeDevice',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'requestingDeviceId': requestingDeviceId,
    },
  );

  /// Remove a device completely.
  _i3.Future<bool> removeDevice({
    required String vaultId,
    required String deviceId,
    required String requestingDeviceId,
  }) => caller.callServerEndpoint<bool>(
    'device',
    'removeDevice',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'requestingDeviceId': requestingDeviceId,
    },
  );

  /// Check if a device is authorized.
  _i3.Future<bool> isDeviceAuthorized({
    required String vaultId,
    required String deviceId,
  }) => caller.callServerEndpoint<bool>(
    'device',
    'isDeviceAuthorized',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
    },
  );
}

/// Endpoint for AI model configuration and download URLs.
/// {@category Endpoint}
class EndpointModel extends _i2.EndpointRef {
  EndpointModel(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'model';

  /// Get the download URL for the AI model.
  ///
  /// Returns the URL where clients can download the Gemma model.
  /// The URL is configured server-side, allowing easy updates without
  /// requiring app updates.
  _i3.Future<_i11.ModelDownloadInfo> getModelDownloadInfo() =>
      caller.callServerEndpoint<_i11.ModelDownloadInfo>(
        'model',
        'getModelDownloadInfo',
        {},
      );
}

/// Endpoint for sync operations.
///
/// This is a zero-knowledge sync - the server never sees plaintext.
/// All data is encrypted client-side before being sent.
/// {@category Endpoint}
class EndpointSync extends _i2.EndpointRef {
  EndpointSync(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'sync';

  /// Get changes since last sync (delta sync).
  ///
  /// Returns all CipherBlobs that have been modified since [lastSyncAt].
  /// If [lastSyncAt] is null, returns all blobs (initial sync).
  _i3.Future<_i12.SyncResponse> getChanges({
    required String vaultId,
    required String deviceId,
    DateTime? lastSyncAt,
    List<String>? objectTypes,
    int? limit,
  }) => caller.callServerEndpoint<_i12.SyncResponse>(
    'sync',
    'getChanges',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'lastSyncAt': lastSyncAt,
      'objectTypes': objectTypes,
      'limit': limit,
    },
  );

  /// Push changes to server.
  ///
  /// Accepts a list of CipherBlobs to store/update on the server.
  /// Returns sync result with conflict information.
  ///
  /// Enforces storage limits based on account tier.
  _i3.Future<_i13.SyncResult> pushChanges({
    required String vaultId,
    required String deviceId,
    required List<_i14.CipherBlob> blobs,
  }) => caller.callServerEndpoint<_i13.SyncResult>(
    'sync',
    'pushChanges',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'blobs': blobs,
    },
  );

  /// Get specific blobs by their object IDs.
  _i3.Future<List<_i14.CipherBlob>> getBlobs({
    required String vaultId,
    required String deviceId,
    required List<String> objectIds,
  }) => caller.callServerEndpoint<List<_i14.CipherBlob>>(
    'sync',
    'getBlobs',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'objectIds': objectIds,
    },
  );

  /// Delete blobs (soft delete).
  _i3.Future<int> deleteBlobs({
    required String vaultId,
    required String deviceId,
    required List<String> objectIds,
  }) => caller.callServerEndpoint<int>(
    'sync',
    'deleteBlobs',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'objectIds': objectIds,
    },
  );
}

/// Endpoint for vault creation and management.
///
/// The server stores encrypted key material but never sees the plaintext VRK.
/// {@category Endpoint}
class EndpointVault extends _i2.EndpointRef {
  EndpointVault(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'vault';

  /// Create a new vault.
  ///
  /// The client must provide:
  /// - keySalt: Random salt used for Argon2id key derivation
  /// - keyVerification: Hash of VRK for password verification
  /// - publicKey: Ed25519 public key for challenge-response auth
  _i3.Future<_i15.Vault> createVault({
    required String vaultId,
    required _i7.ByteData keySalt,
    required _i7.ByteData keyVerification,
    required _i7.ByteData publicKey,
    String? email,
  }) => caller.callServerEndpoint<_i15.Vault>(
    'vault',
    'createVault',
    {
      'vaultId': vaultId,
      'keySalt': keySalt,
      'keyVerification': keyVerification,
      'publicKey': publicKey,
      'email': email,
    },
  );

  /// Get vault metadata (for recovery/verification).
  ///
  /// Returns the vault's salt and verification hash so the client
  /// can verify the user's password locally.
  _i3.Future<_i15.Vault?> getVault({required String vaultId}) =>
      caller.callServerEndpoint<_i15.Vault?>(
        'vault',
        'getVault',
        {'vaultId': vaultId},
      );

  /// Get vault by email (for recovery).
  _i3.Future<_i15.Vault?> getVaultByEmail({required String email}) =>
      caller.callServerEndpoint<_i15.Vault?>(
        'vault',
        'getVaultByEmail',
        {'email': email},
      );

  /// Update key verification (password change).
  ///
  /// This is called when the user changes their password.
  /// The client re-encrypts all DEKs with the new VRK.
  _i3.Future<bool> updateKeyVerification({
    required String vaultId,
    required String deviceId,
    required _i7.ByteData keySalt,
    required _i7.ByteData keyVerification,
  }) => caller.callServerEndpoint<bool>(
    'vault',
    'updateKeyVerification',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
      'keySalt': keySalt,
      'keyVerification': keyVerification,
    },
  );

  /// Deactivate a vault (soft delete).
  _i3.Future<bool> deactivateVault({
    required String vaultId,
    required String deviceId,
  }) => caller.callServerEndpoint<bool>(
    'vault',
    'deactivateVault',
    {
      'vaultId': vaultId,
      'deviceId': deviceId,
    },
  );

  /// Check if a vault exists and is active.
  _i3.Future<bool> vaultExists({required String vaultId}) =>
      caller.callServerEndpoint<bool>(
        'vault',
        'vaultExists',
        {'vaultId': vaultId},
      );

  /// Update last accessed time (called on sync).
  _i3.Future<void> touchVault({required String vaultId}) =>
      caller.callServerEndpoint<void>(
        'vault',
        'touchVault',
        {'vaultId': vaultId},
      );
}

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _i2.EndpointRef {
  EndpointGreeting(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _i3.Future<_i16.Greeting> hello(String name) =>
      caller.callServerEndpoint<_i16.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

class Modules {
  Modules(Client client) {
    serverpod_auth_idp = _i1.Caller(client);
    serverpod_auth_core = _i4.Caller(client);
  }

  late final _i1.Caller serverpod_auth_idp;

  late final _i4.Caller serverpod_auth_core;
}

class Client extends _i2.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    @Deprecated(
      'Use authKeyProvider instead. This will be removed in future releases.',
    )
    super.authenticationKeyManager,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _i2.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_i2.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
  }) : super(
         host,
         _i17.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
       ) {
    emailIdp = EndpointEmailIdp(this);
    jwtRefresh = EndpointJwtRefresh(this);
    auth = EndpointAuth(this);
    backup = EndpointBackup(this);
    device = EndpointDevice(this);
    model = EndpointModel(this);
    sync = EndpointSync(this);
    vault = EndpointVault(this);
    greeting = EndpointGreeting(this);
    modules = Modules(this);
  }

  late final EndpointEmailIdp emailIdp;

  late final EndpointJwtRefresh jwtRefresh;

  late final EndpointAuth auth;

  late final EndpointBackup backup;

  late final EndpointDevice device;

  late final EndpointModel model;

  late final EndpointSync sync;

  late final EndpointVault vault;

  late final EndpointGreeting greeting;

  late final Modules modules;

  @override
  Map<String, _i2.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'auth': auth,
    'backup': backup,
    'device': device,
    'model': model,
    'sync': sync,
    'vault': vault,
    'greeting': greeting,
  };

  @override
  Map<String, _i2.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
