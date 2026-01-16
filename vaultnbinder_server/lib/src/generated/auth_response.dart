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

abstract class AuthResponse
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AuthResponse._({
    required this.accessToken,
    required this.expiresIn,
    required this.tokenType,
  });

  factory AuthResponse({
    required String accessToken,
    required int expiresIn,
    required String tokenType,
  }) = _AuthResponseImpl;

  factory AuthResponse.fromJson(Map<String, dynamic> jsonSerialization) {
    return AuthResponse(
      accessToken: jsonSerialization['accessToken'] as String,
      expiresIn: jsonSerialization['expiresIn'] as int,
      tokenType: jsonSerialization['tokenType'] as String,
    );
  }

  String accessToken;

  int expiresIn;

  String tokenType;

  /// Returns a shallow copy of this [AuthResponse]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AuthResponse copyWith({
    String? accessToken,
    int? expiresIn,
    String? tokenType,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AuthResponse',
      'accessToken': accessToken,
      'expiresIn': expiresIn,
      'tokenType': tokenType,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AuthResponse',
      'accessToken': accessToken,
      'expiresIn': expiresIn,
      'tokenType': tokenType,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _AuthResponseImpl extends AuthResponse {
  _AuthResponseImpl({
    required String accessToken,
    required int expiresIn,
    required String tokenType,
  }) : super._(
         accessToken: accessToken,
         expiresIn: expiresIn,
         tokenType: tokenType,
       );

  /// Returns a shallow copy of this [AuthResponse]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AuthResponse copyWith({
    String? accessToken,
    int? expiresIn,
    String? tokenType,
  }) {
    return AuthResponse(
      accessToken: accessToken ?? this.accessToken,
      expiresIn: expiresIn ?? this.expiresIn,
      tokenType: tokenType ?? this.tokenType,
    );
  }
}
