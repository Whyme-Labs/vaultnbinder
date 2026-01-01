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
import 'package:serverpod_client/serverpod_client.dart' as _i1;
import 'auth_challenge.dart' as _i2;
import 'auth_exception.dart' as _i3;
import 'auth_token.dart' as _i4;
import 'cipher_blob.dart' as _i5;
import 'cloud_backup.dart' as _i6;
import 'device.dart' as _i7;
import 'device_platform.dart' as _i8;
import 'greetings/greeting.dart' as _i9;
import 'object_type.dart' as _i10;
import 'sync_checkpoint.dart' as _i11;
import 'sync_exception.dart' as _i12;
import 'sync_request.dart' as _i13;
import 'sync_response.dart' as _i14;
import 'sync_result.dart' as _i15;
import 'usage_limit_exception.dart' as _i16;
import 'vault.dart' as _i17;
import 'vault_account.dart' as _i18;
import 'package:vaultnbinder_client/src/protocol/cloud_backup.dart' as _i19;
import 'package:vaultnbinder_client/src/protocol/device.dart' as _i20;
import 'package:vaultnbinder_client/src/protocol/cipher_blob.dart' as _i21;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i22;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i23;
export 'auth_challenge.dart';
export 'auth_exception.dart';
export 'auth_token.dart';
export 'cipher_blob.dart';
export 'cloud_backup.dart';
export 'device.dart';
export 'device_platform.dart';
export 'greetings/greeting.dart';
export 'object_type.dart';
export 'sync_checkpoint.dart';
export 'sync_exception.dart';
export 'sync_request.dart';
export 'sync_response.dart';
export 'sync_result.dart';
export 'usage_limit_exception.dart';
export 'vault.dart';
export 'vault_account.dart';
export 'client.dart';

class Protocol extends _i1.SerializationManager {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on FormatException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i2.AuthChallenge) {
      return _i2.AuthChallenge.fromJson(data) as T;
    }
    if (t == _i3.AuthException) {
      return _i3.AuthException.fromJson(data) as T;
    }
    if (t == _i4.AuthToken) {
      return _i4.AuthToken.fromJson(data) as T;
    }
    if (t == _i5.CipherBlob) {
      return _i5.CipherBlob.fromJson(data) as T;
    }
    if (t == _i6.CloudBackup) {
      return _i6.CloudBackup.fromJson(data) as T;
    }
    if (t == _i7.Device) {
      return _i7.Device.fromJson(data) as T;
    }
    if (t == _i8.DevicePlatform) {
      return _i8.DevicePlatform.fromJson(data) as T;
    }
    if (t == _i9.Greeting) {
      return _i9.Greeting.fromJson(data) as T;
    }
    if (t == _i10.ObjectType) {
      return _i10.ObjectType.fromJson(data) as T;
    }
    if (t == _i11.SyncCheckpoint) {
      return _i11.SyncCheckpoint.fromJson(data) as T;
    }
    if (t == _i12.SyncException) {
      return _i12.SyncException.fromJson(data) as T;
    }
    if (t == _i13.SyncRequest) {
      return _i13.SyncRequest.fromJson(data) as T;
    }
    if (t == _i14.SyncResponse) {
      return _i14.SyncResponse.fromJson(data) as T;
    }
    if (t == _i15.SyncResult) {
      return _i15.SyncResult.fromJson(data) as T;
    }
    if (t == _i16.UsageLimitException) {
      return _i16.UsageLimitException.fromJson(data) as T;
    }
    if (t == _i17.Vault) {
      return _i17.Vault.fromJson(data) as T;
    }
    if (t == _i18.VaultAccount) {
      return _i18.VaultAccount.fromJson(data) as T;
    }
    if (t == _i1.getType<_i2.AuthChallenge?>()) {
      return (data != null ? _i2.AuthChallenge.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i3.AuthException?>()) {
      return (data != null ? _i3.AuthException.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i4.AuthToken?>()) {
      return (data != null ? _i4.AuthToken.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.CipherBlob?>()) {
      return (data != null ? _i5.CipherBlob.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.CloudBackup?>()) {
      return (data != null ? _i6.CloudBackup.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.Device?>()) {
      return (data != null ? _i7.Device.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.DevicePlatform?>()) {
      return (data != null ? _i8.DevicePlatform.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.Greeting?>()) {
      return (data != null ? _i9.Greeting.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.ObjectType?>()) {
      return (data != null ? _i10.ObjectType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.SyncCheckpoint?>()) {
      return (data != null ? _i11.SyncCheckpoint.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.SyncException?>()) {
      return (data != null ? _i12.SyncException.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.SyncRequest?>()) {
      return (data != null ? _i13.SyncRequest.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.SyncResponse?>()) {
      return (data != null ? _i14.SyncResponse.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.SyncResult?>()) {
      return (data != null ? _i15.SyncResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.UsageLimitException?>()) {
      return (data != null ? _i16.UsageLimitException.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i17.Vault?>()) {
      return (data != null ? _i17.Vault.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i18.VaultAccount?>()) {
      return (data != null ? _i18.VaultAccount.fromJson(data) : null) as T;
    }
    if (t == List<_i5.CipherBlob>) {
      return (data as List).map((e) => deserialize<_i5.CipherBlob>(e)).toList()
          as T;
    }
    if (t == _i1.getType<List<_i5.CipherBlob>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i5.CipherBlob>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _i1.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == Map<String, dynamic>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<dynamic>(v)),
          )
          as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    if (t == List<_i19.CloudBackup>) {
      return (data as List)
              .map((e) => deserialize<_i19.CloudBackup>(e))
              .toList()
          as T;
    }
    if (t == List<_i20.Device>) {
      return (data as List).map((e) => deserialize<_i20.Device>(e)).toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _i1.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i21.CipherBlob>) {
      return (data as List).map((e) => deserialize<_i21.CipherBlob>(e)).toList()
          as T;
    }
    try {
      return _i22.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i23.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2.AuthChallenge => 'AuthChallenge',
      _i3.AuthException => 'AuthException',
      _i4.AuthToken => 'AuthToken',
      _i5.CipherBlob => 'CipherBlob',
      _i6.CloudBackup => 'CloudBackup',
      _i7.Device => 'Device',
      _i8.DevicePlatform => 'DevicePlatform',
      _i9.Greeting => 'Greeting',
      _i10.ObjectType => 'ObjectType',
      _i11.SyncCheckpoint => 'SyncCheckpoint',
      _i12.SyncException => 'SyncException',
      _i13.SyncRequest => 'SyncRequest',
      _i14.SyncResponse => 'SyncResponse',
      _i15.SyncResult => 'SyncResult',
      _i16.UsageLimitException => 'UsageLimitException',
      _i17.Vault => 'Vault',
      _i18.VaultAccount => 'VaultAccount',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'vaultnbinder_server.',
        '',
      );
    }

    switch (data) {
      case _i2.AuthChallenge():
        return 'AuthChallenge';
      case _i3.AuthException():
        return 'AuthException';
      case _i4.AuthToken():
        return 'AuthToken';
      case _i5.CipherBlob():
        return 'CipherBlob';
      case _i6.CloudBackup():
        return 'CloudBackup';
      case _i7.Device():
        return 'Device';
      case _i8.DevicePlatform():
        return 'DevicePlatform';
      case _i9.Greeting():
        return 'Greeting';
      case _i10.ObjectType():
        return 'ObjectType';
      case _i11.SyncCheckpoint():
        return 'SyncCheckpoint';
      case _i12.SyncException():
        return 'SyncException';
      case _i13.SyncRequest():
        return 'SyncRequest';
      case _i14.SyncResponse():
        return 'SyncResponse';
      case _i15.SyncResult():
        return 'SyncResult';
      case _i16.UsageLimitException():
        return 'UsageLimitException';
      case _i17.Vault():
        return 'Vault';
      case _i18.VaultAccount():
        return 'VaultAccount';
    }
    className = _i22.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i23.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AuthChallenge') {
      return deserialize<_i2.AuthChallenge>(data['data']);
    }
    if (dataClassName == 'AuthException') {
      return deserialize<_i3.AuthException>(data['data']);
    }
    if (dataClassName == 'AuthToken') {
      return deserialize<_i4.AuthToken>(data['data']);
    }
    if (dataClassName == 'CipherBlob') {
      return deserialize<_i5.CipherBlob>(data['data']);
    }
    if (dataClassName == 'CloudBackup') {
      return deserialize<_i6.CloudBackup>(data['data']);
    }
    if (dataClassName == 'Device') {
      return deserialize<_i7.Device>(data['data']);
    }
    if (dataClassName == 'DevicePlatform') {
      return deserialize<_i8.DevicePlatform>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_i9.Greeting>(data['data']);
    }
    if (dataClassName == 'ObjectType') {
      return deserialize<_i10.ObjectType>(data['data']);
    }
    if (dataClassName == 'SyncCheckpoint') {
      return deserialize<_i11.SyncCheckpoint>(data['data']);
    }
    if (dataClassName == 'SyncException') {
      return deserialize<_i12.SyncException>(data['data']);
    }
    if (dataClassName == 'SyncRequest') {
      return deserialize<_i13.SyncRequest>(data['data']);
    }
    if (dataClassName == 'SyncResponse') {
      return deserialize<_i14.SyncResponse>(data['data']);
    }
    if (dataClassName == 'SyncResult') {
      return deserialize<_i15.SyncResult>(data['data']);
    }
    if (dataClassName == 'UsageLimitException') {
      return deserialize<_i16.UsageLimitException>(data['data']);
    }
    if (dataClassName == 'Vault') {
      return deserialize<_i17.Vault>(data['data']);
    }
    if (dataClassName == 'VaultAccount') {
      return deserialize<_i18.VaultAccount>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i22.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i23.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }
}
