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
import 'package:serverpod/serverpod.dart' as _i1;
import '../auth/email_idp_endpoint.dart' as _i2;
import '../auth/jwt_refresh_endpoint.dart' as _i3;
import '../endpoints/auth_endpoint.dart' as _i4;
import '../endpoints/backup_endpoint.dart' as _i5;
import '../endpoints/device_endpoint.dart' as _i6;
import '../endpoints/model_endpoint.dart' as _i7;
import '../endpoints/sync_endpoint.dart' as _i8;
import '../endpoints/vault_endpoint.dart' as _i9;
import '../greetings/greeting_endpoint.dart' as _i10;
import 'dart:typed_data' as _i11;
import 'package:vaultnbinder_server_server/src/generated/cipher_blob.dart'
    as _i12;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _i13;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _i14;

class Endpoints extends _i1.EndpointDispatch {
  @override
  void initializeEndpoints(_i1.Server server) {
    var endpoints = <String, _i1.Endpoint>{
      'emailIdp': _i2.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'jwtRefresh': _i3.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'auth': _i4.AuthEndpoint()
        ..initialize(
          server,
          'auth',
          null,
        ),
      'backup': _i5.BackupEndpoint()
        ..initialize(
          server,
          'backup',
          null,
        ),
      'device': _i6.DeviceEndpoint()
        ..initialize(
          server,
          'device',
          null,
        ),
      'model': _i7.ModelEndpoint()
        ..initialize(
          server,
          'model',
          null,
        ),
      'sync': _i8.SyncEndpoint()
        ..initialize(
          server,
          'sync',
          null,
        ),
      'vault': _i9.VaultEndpoint()
        ..initialize(
          server,
          'vault',
          null,
        ),
      'greeting': _i10.GreetingEndpoint()
        ..initialize(
          server,
          'greeting',
          null,
        ),
    };
    connectors['emailIdp'] = _i1.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'login': _i1.MethodConnector(
          name: 'login',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint).login(
                session,
                email: params['email'],
                password: params['password'],
              ),
        ),
        'startRegistration': _i1.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _i1.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _i1.ParameterDescription(
              name: 'accountRequestId',
              type: _i1.getType<_i1.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _i1.ParameterDescription(
              name: 'verificationCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _i1.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _i1.ParameterDescription(
              name: 'registrationToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'startPasswordReset': _i1.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _i1.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _i1.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _i1.getType<_i1.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _i1.ParameterDescription(
              name: 'verificationCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _i1.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _i1.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'newPassword': _i1.ParameterDescription(
              name: 'newPassword',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
      },
    );
    connectors['jwtRefresh'] = _i1.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _i1.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _i1.ParameterDescription(
              name: 'refreshToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['jwtRefresh'] as _i3.JwtRefreshEndpoint)
                  .refreshAccessToken(
                    session,
                    refreshToken: params['refreshToken'],
                  ),
        ),
      },
    );
    connectors['auth'] = _i1.EndpointConnector(
      name: 'auth',
      endpoint: endpoints['auth']!,
      methodConnectors: {
        'requestChallenge': _i1.MethodConnector(
          name: 'requestChallenge',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['auth'] as _i4.AuthEndpoint).requestChallenge(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                  ),
        ),
        'verifyChallenge': _i1.MethodConnector(
          name: 'verifyChallenge',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'challenge': _i1.ParameterDescription(
              name: 'challenge',
              type: _i1.getType<_i11.ByteData>(),
              nullable: false,
            ),
            'signature': _i1.ParameterDescription(
              name: 'signature',
              type: _i1.getType<_i11.ByteData>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['auth'] as _i4.AuthEndpoint).verifyChallenge(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                    challenge: params['challenge'],
                    signature: params['signature'],
                  ),
        ),
        'validateToken': _i1.MethodConnector(
          name: 'validateToken',
          params: {
            'accessToken': _i1.ParameterDescription(
              name: 'accessToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['auth'] as _i4.AuthEndpoint).validateToken(
                session,
                accessToken: params['accessToken'],
              ),
        ),
        'revokeToken': _i1.MethodConnector(
          name: 'revokeToken',
          params: {
            'accessToken': _i1.ParameterDescription(
              name: 'accessToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['auth'] as _i4.AuthEndpoint).revokeToken(
                session,
                accessToken: params['accessToken'],
              ),
        ),
        'revokeAllTokens': _i1.MethodConnector(
          name: 'revokeAllTokens',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['auth'] as _i4.AuthEndpoint).revokeAllTokens(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                  ),
        ),
      },
    );
    connectors['backup'] = _i1.EndpointConnector(
      name: 'backup',
      endpoint: endpoints['backup']!,
      methodConnectors: {
        'createBackup': _i1.MethodConnector(
          name: 'createBackup',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'backupId': _i1.ParameterDescription(
              name: 'backupId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'encryptedData': _i1.ParameterDescription(
              name: 'encryptedData',
              type: _i1.getType<_i11.ByteData>(),
              nullable: false,
            ),
            'label': _i1.ParameterDescription(
              name: 'label',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['backup'] as _i5.BackupEndpoint).createBackup(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                    backupId: params['backupId'],
                    encryptedData: params['encryptedData'],
                    label: params['label'],
                  ),
        ),
        'listBackups': _i1.MethodConnector(
          name: 'listBackups',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['backup'] as _i5.BackupEndpoint).listBackups(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                  ),
        ),
        'getBackup': _i1.MethodConnector(
          name: 'getBackup',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'backupId': _i1.ParameterDescription(
              name: 'backupId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['backup'] as _i5.BackupEndpoint).getBackup(
                session,
                vaultId: params['vaultId'],
                deviceId: params['deviceId'],
                backupId: params['backupId'],
              ),
        ),
        'downloadBackup': _i1.MethodConnector(
          name: 'downloadBackup',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'backupId': _i1.ParameterDescription(
              name: 'backupId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['backup'] as _i5.BackupEndpoint).downloadBackup(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                    backupId: params['backupId'],
                  ),
        ),
        'deleteBackup': _i1.MethodConnector(
          name: 'deleteBackup',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'backupId': _i1.ParameterDescription(
              name: 'backupId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['backup'] as _i5.BackupEndpoint).deleteBackup(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                    backupId: params['backupId'],
                  ),
        ),
        'getBackupStats': _i1.MethodConnector(
          name: 'getBackupStats',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['backup'] as _i5.BackupEndpoint).getBackupStats(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                  ),
        ),
      },
    );
    connectors['device'] = _i1.EndpointConnector(
      name: 'device',
      endpoint: endpoints['device']!,
      methodConnectors: {
        'registerDevice': _i1.MethodConnector(
          name: 'registerDevice',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceName': _i1.ParameterDescription(
              name: 'deviceName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'platform': _i1.ParameterDescription(
              name: 'platform',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'pushToken': _i1.ParameterDescription(
              name: 'pushToken',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['device'] as _i6.DeviceEndpoint).registerDevice(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                    deviceName: params['deviceName'],
                    platform: params['platform'],
                    pushToken: params['pushToken'],
                  ),
        ),
        'updateDevice': _i1.MethodConnector(
          name: 'updateDevice',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceName': _i1.ParameterDescription(
              name: 'deviceName',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'pushToken': _i1.ParameterDescription(
              name: 'pushToken',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['device'] as _i6.DeviceEndpoint).updateDevice(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                    deviceName: params['deviceName'],
                    pushToken: params['pushToken'],
                  ),
        ),
        'getDevices': _i1.MethodConnector(
          name: 'getDevices',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['device'] as _i6.DeviceEndpoint).getDevices(
                session,
                vaultId: params['vaultId'],
              ),
        ),
        'deauthorizeDevice': _i1.MethodConnector(
          name: 'deauthorizeDevice',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'requestingDeviceId': _i1.ParameterDescription(
              name: 'requestingDeviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['device'] as _i6.DeviceEndpoint).deauthorizeDevice(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                    requestingDeviceId: params['requestingDeviceId'],
                  ),
        ),
        'removeDevice': _i1.MethodConnector(
          name: 'removeDevice',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'requestingDeviceId': _i1.ParameterDescription(
              name: 'requestingDeviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['device'] as _i6.DeviceEndpoint).removeDevice(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                    requestingDeviceId: params['requestingDeviceId'],
                  ),
        ),
        'isDeviceAuthorized': _i1.MethodConnector(
          name: 'isDeviceAuthorized',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['device'] as _i6.DeviceEndpoint)
                  .isDeviceAuthorized(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                  ),
        ),
      },
    );
    connectors['model'] = _i1.EndpointConnector(
      name: 'model',
      endpoint: endpoints['model']!,
      methodConnectors: {
        'getModelDownloadInfo': _i1.MethodConnector(
          name: 'getModelDownloadInfo',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['model'] as _i7.ModelEndpoint)
                  .getModelDownloadInfo(session),
        ),
      },
    );
    connectors['sync'] = _i1.EndpointConnector(
      name: 'sync',
      endpoint: endpoints['sync']!,
      methodConnectors: {
        'getChanges': _i1.MethodConnector(
          name: 'getChanges',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'lastSyncAt': _i1.ParameterDescription(
              name: 'lastSyncAt',
              type: _i1.getType<DateTime?>(),
              nullable: true,
            ),
            'objectTypes': _i1.ParameterDescription(
              name: 'objectTypes',
              type: _i1.getType<List<String>?>(),
              nullable: true,
            ),
            'limit': _i1.ParameterDescription(
              name: 'limit',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['sync'] as _i8.SyncEndpoint).getChanges(
                session,
                vaultId: params['vaultId'],
                deviceId: params['deviceId'],
                lastSyncAt: params['lastSyncAt'],
                objectTypes: params['objectTypes'],
                limit: params['limit'],
              ),
        ),
        'pushChanges': _i1.MethodConnector(
          name: 'pushChanges',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'blobs': _i1.ParameterDescription(
              name: 'blobs',
              type: _i1.getType<List<_i12.CipherBlob>>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['sync'] as _i8.SyncEndpoint).pushChanges(
                session,
                vaultId: params['vaultId'],
                deviceId: params['deviceId'],
                blobs: params['blobs'],
              ),
        ),
        'getBlobs': _i1.MethodConnector(
          name: 'getBlobs',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'objectIds': _i1.ParameterDescription(
              name: 'objectIds',
              type: _i1.getType<List<String>>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['sync'] as _i8.SyncEndpoint).getBlobs(
                session,
                vaultId: params['vaultId'],
                deviceId: params['deviceId'],
                objectIds: params['objectIds'],
              ),
        ),
        'deleteBlobs': _i1.MethodConnector(
          name: 'deleteBlobs',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'objectIds': _i1.ParameterDescription(
              name: 'objectIds',
              type: _i1.getType<List<String>>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['sync'] as _i8.SyncEndpoint).deleteBlobs(
                session,
                vaultId: params['vaultId'],
                deviceId: params['deviceId'],
                objectIds: params['objectIds'],
              ),
        ),
      },
    );
    connectors['vault'] = _i1.EndpointConnector(
      name: 'vault',
      endpoint: endpoints['vault']!,
      methodConnectors: {
        'createVault': _i1.MethodConnector(
          name: 'createVault',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'keySalt': _i1.ParameterDescription(
              name: 'keySalt',
              type: _i1.getType<_i11.ByteData>(),
              nullable: false,
            ),
            'keyVerification': _i1.ParameterDescription(
              name: 'keyVerification',
              type: _i1.getType<_i11.ByteData>(),
              nullable: false,
            ),
            'publicKey': _i1.ParameterDescription(
              name: 'publicKey',
              type: _i1.getType<_i11.ByteData>(),
              nullable: false,
            ),
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['vault'] as _i9.VaultEndpoint).createVault(
                session,
                vaultId: params['vaultId'],
                keySalt: params['keySalt'],
                keyVerification: params['keyVerification'],
                publicKey: params['publicKey'],
                email: params['email'],
              ),
        ),
        'getVault': _i1.MethodConnector(
          name: 'getVault',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['vault'] as _i9.VaultEndpoint).getVault(
                session,
                vaultId: params['vaultId'],
              ),
        ),
        'getVaultByEmail': _i1.MethodConnector(
          name: 'getVaultByEmail',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['vault'] as _i9.VaultEndpoint).getVaultByEmail(
                    session,
                    email: params['email'],
                  ),
        ),
        'updateKeyVerification': _i1.MethodConnector(
          name: 'updateKeyVerification',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'keySalt': _i1.ParameterDescription(
              name: 'keySalt',
              type: _i1.getType<_i11.ByteData>(),
              nullable: false,
            ),
            'keyVerification': _i1.ParameterDescription(
              name: 'keyVerification',
              type: _i1.getType<_i11.ByteData>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['vault'] as _i9.VaultEndpoint)
                  .updateKeyVerification(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                    keySalt: params['keySalt'],
                    keyVerification: params['keyVerification'],
                  ),
        ),
        'deactivateVault': _i1.MethodConnector(
          name: 'deactivateVault',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'deviceId': _i1.ParameterDescription(
              name: 'deviceId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['vault'] as _i9.VaultEndpoint).deactivateVault(
                    session,
                    vaultId: params['vaultId'],
                    deviceId: params['deviceId'],
                  ),
        ),
        'vaultExists': _i1.MethodConnector(
          name: 'vaultExists',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['vault'] as _i9.VaultEndpoint).vaultExists(
                session,
                vaultId: params['vaultId'],
              ),
        ),
        'touchVault': _i1.MethodConnector(
          name: 'touchVault',
          params: {
            'vaultId': _i1.ParameterDescription(
              name: 'vaultId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['vault'] as _i9.VaultEndpoint).touchVault(
                session,
                vaultId: params['vaultId'],
              ),
        ),
      },
    );
    connectors['greeting'] = _i1.EndpointConnector(
      name: 'greeting',
      endpoint: endpoints['greeting']!,
      methodConnectors: {
        'hello': _i1.MethodConnector(
          name: 'hello',
          params: {
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['greeting'] as _i10.GreetingEndpoint).hello(
                session,
                params['name'],
              ),
        ),
      },
    );
    modules['serverpod_auth_idp'] = _i13.Endpoints()
      ..initializeEndpoints(server);
    modules['serverpod_auth_core'] = _i14.Endpoints()
      ..initializeEndpoints(server);
  }
}
