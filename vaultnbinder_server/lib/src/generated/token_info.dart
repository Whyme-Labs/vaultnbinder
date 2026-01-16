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

abstract class TokenInfo
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  TokenInfo._({
    required this.vaultId,
    required this.deviceId,
  });

  factory TokenInfo({
    required String vaultId,
    required String deviceId,
  }) = _TokenInfoImpl;

  factory TokenInfo.fromJson(Map<String, dynamic> jsonSerialization) {
    return TokenInfo(
      vaultId: jsonSerialization['vaultId'] as String,
      deviceId: jsonSerialization['deviceId'] as String,
    );
  }

  String vaultId;

  String deviceId;

  /// Returns a shallow copy of this [TokenInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  TokenInfo copyWith({
    String? vaultId,
    String? deviceId,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'TokenInfo',
      'vaultId': vaultId,
      'deviceId': deviceId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'TokenInfo',
      'vaultId': vaultId,
      'deviceId': deviceId,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _TokenInfoImpl extends TokenInfo {
  _TokenInfoImpl({
    required String vaultId,
    required String deviceId,
  }) : super._(
         vaultId: vaultId,
         deviceId: deviceId,
       );

  /// Returns a shallow copy of this [TokenInfo]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  TokenInfo copyWith({
    String? vaultId,
    String? deviceId,
  }) {
    return TokenInfo(
      vaultId: vaultId ?? this.vaultId,
      deviceId: deviceId ?? this.deviceId,
    );
  }
}
