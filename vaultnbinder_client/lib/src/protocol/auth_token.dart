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

/// Represents an issued authentication token.
/// Used to track active sessions and enable token revocation.
abstract class AuthToken implements _i1.SerializableModel {
  AuthToken._({
    this.id,
    required this.vaultId,
    required this.deviceId,
    required this.tokenHash,
    required this.expiresAt,
    bool? isRevoked,
    required this.issuedAt,
  }) : isRevoked = isRevoked ?? false;

  factory AuthToken({
    int? id,
    required String vaultId,
    required String deviceId,
    required String tokenHash,
    required DateTime expiresAt,
    bool? isRevoked,
    required DateTime issuedAt,
  }) = _AuthTokenImpl;

  factory AuthToken.fromJson(Map<String, dynamic> jsonSerialization) {
    return AuthToken(
      id: jsonSerialization['id'] as int?,
      vaultId: jsonSerialization['vaultId'] as String,
      deviceId: jsonSerialization['deviceId'] as String,
      tokenHash: jsonSerialization['tokenHash'] as String,
      expiresAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      isRevoked: jsonSerialization['isRevoked'] as bool,
      issuedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['issuedAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// The vault this token belongs to
  String vaultId;

  /// The device this token was issued to
  String deviceId;

  /// The token hash (we don't store the actual token)
  String tokenHash;

  /// When the token expires
  DateTime expiresAt;

  /// Whether the token has been revoked
  bool isRevoked;

  /// When the token was issued
  DateTime issuedAt;

  /// Returns a shallow copy of this [AuthToken]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AuthToken copyWith({
    int? id,
    String? vaultId,
    String? deviceId,
    String? tokenHash,
    DateTime? expiresAt,
    bool? isRevoked,
    DateTime? issuedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AuthToken',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'deviceId': deviceId,
      'tokenHash': tokenHash,
      'expiresAt': expiresAt.toJson(),
      'isRevoked': isRevoked,
      'issuedAt': issuedAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AuthTokenImpl extends AuthToken {
  _AuthTokenImpl({
    int? id,
    required String vaultId,
    required String deviceId,
    required String tokenHash,
    required DateTime expiresAt,
    bool? isRevoked,
    required DateTime issuedAt,
  }) : super._(
         id: id,
         vaultId: vaultId,
         deviceId: deviceId,
         tokenHash: tokenHash,
         expiresAt: expiresAt,
         isRevoked: isRevoked,
         issuedAt: issuedAt,
       );

  /// Returns a shallow copy of this [AuthToken]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AuthToken copyWith({
    Object? id = _Undefined,
    String? vaultId,
    String? deviceId,
    String? tokenHash,
    DateTime? expiresAt,
    bool? isRevoked,
    DateTime? issuedAt,
  }) {
    return AuthToken(
      id: id is int? ? id : this.id,
      vaultId: vaultId ?? this.vaultId,
      deviceId: deviceId ?? this.deviceId,
      tokenHash: tokenHash ?? this.tokenHash,
      expiresAt: expiresAt ?? this.expiresAt,
      isRevoked: isRevoked ?? this.isRevoked,
      issuedAt: issuedAt ?? this.issuedAt,
    );
  }
}
