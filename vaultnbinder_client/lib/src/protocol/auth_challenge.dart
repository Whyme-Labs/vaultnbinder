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
import 'dart:typed_data' as _i2;

/// Represents an authentication challenge for permissionless auth.
/// Client signs this challenge with their Ed25519 private key.
abstract class AuthChallenge implements _i1.SerializableModel {
  AuthChallenge._({
    this.id,
    required this.vaultId,
    required this.deviceId,
    required this.challenge,
    required this.expiresAt,
    bool? isUsed,
    required this.createdAt,
  }) : isUsed = isUsed ?? false;

  factory AuthChallenge({
    int? id,
    required String vaultId,
    required String deviceId,
    required _i2.ByteData challenge,
    required DateTime expiresAt,
    bool? isUsed,
    required DateTime createdAt,
  }) = _AuthChallengeImpl;

  factory AuthChallenge.fromJson(Map<String, dynamic> jsonSerialization) {
    return AuthChallenge(
      id: jsonSerialization['id'] as int?,
      vaultId: jsonSerialization['vaultId'] as String,
      deviceId: jsonSerialization['deviceId'] as String,
      challenge: _i1.ByteDataJsonExtension.fromJson(
        jsonSerialization['challenge'],
      ),
      expiresAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      isUsed: jsonSerialization['isUsed'] as bool,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// The vault attempting to authenticate
  String vaultId;

  /// The device attempting to authenticate
  String deviceId;

  /// Random challenge bytes (32 bytes)
  _i2.ByteData challenge;

  /// When the challenge expires (short-lived, e.g., 5 minutes)
  DateTime expiresAt;

  /// Whether the challenge has been used
  bool isUsed;

  /// When the challenge was created
  DateTime createdAt;

  /// Returns a shallow copy of this [AuthChallenge]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AuthChallenge copyWith({
    int? id,
    String? vaultId,
    String? deviceId,
    _i2.ByteData? challenge,
    DateTime? expiresAt,
    bool? isUsed,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AuthChallenge',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'deviceId': deviceId,
      'challenge': challenge.toJson(),
      'expiresAt': expiresAt.toJson(),
      'isUsed': isUsed,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AuthChallengeImpl extends AuthChallenge {
  _AuthChallengeImpl({
    int? id,
    required String vaultId,
    required String deviceId,
    required _i2.ByteData challenge,
    required DateTime expiresAt,
    bool? isUsed,
    required DateTime createdAt,
  }) : super._(
         id: id,
         vaultId: vaultId,
         deviceId: deviceId,
         challenge: challenge,
         expiresAt: expiresAt,
         isUsed: isUsed,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [AuthChallenge]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AuthChallenge copyWith({
    Object? id = _Undefined,
    String? vaultId,
    String? deviceId,
    _i2.ByteData? challenge,
    DateTime? expiresAt,
    bool? isUsed,
    DateTime? createdAt,
  }) {
    return AuthChallenge(
      id: id is int? ? id : this.id,
      vaultId: vaultId ?? this.vaultId,
      deviceId: deviceId ?? this.deviceId,
      challenge: challenge ?? this.challenge.clone(),
      expiresAt: expiresAt ?? this.expiresAt,
      isUsed: isUsed ?? this.isUsed,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
