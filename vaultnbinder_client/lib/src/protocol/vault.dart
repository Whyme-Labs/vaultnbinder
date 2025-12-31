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

/// Represents a user's vault in the system.
/// The server only stores encrypted blobs - never plaintext.
abstract class Vault implements _i1.SerializableModel {
  Vault._({
    this.id,
    required this.vaultId,
    this.publicKey,
    this.email,
    required this.keySalt,
    required this.keyVerification,
    required this.createdAt,
    required this.lastAccessedAt,
    bool? isActive,
  }) : isActive = isActive ?? true;

  factory Vault({
    int? id,
    required String vaultId,
    _i2.ByteData? publicKey,
    String? email,
    required _i2.ByteData keySalt,
    required _i2.ByteData keyVerification,
    required DateTime createdAt,
    required DateTime lastAccessedAt,
    bool? isActive,
  }) = _VaultImpl;

  factory Vault.fromJson(Map<String, dynamic> jsonSerialization) {
    return Vault(
      id: jsonSerialization['id'] as int?,
      vaultId: jsonSerialization['vaultId'] as String,
      publicKey: jsonSerialization['publicKey'] == null
          ? null
          : _i1.ByteDataJsonExtension.fromJson(jsonSerialization['publicKey']),
      email: jsonSerialization['email'] as String?,
      keySalt: _i1.ByteDataJsonExtension.fromJson(jsonSerialization['keySalt']),
      keyVerification: _i1.ByteDataJsonExtension.fromJson(
        jsonSerialization['keyVerification'],
      ),
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      lastAccessedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastAccessedAt'],
      ),
      isActive: jsonSerialization['isActive'] as bool,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Unique identifier for the vault (derived from seed phrase)
  String vaultId;

  /// Ed25519 public key for challenge-response auth
  _i2.ByteData? publicKey;

  /// User email for account recovery (optional)
  String? email;

  /// Salt used for key derivation (stored for recovery)
  _i2.ByteData keySalt;

  /// Encrypted verification hash to validate password
  _i2.ByteData keyVerification;

  /// When the vault was created
  DateTime createdAt;

  /// Last activity timestamp
  DateTime lastAccessedAt;

  /// Whether the vault is active
  bool isActive;

  /// Returns a shallow copy of this [Vault]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Vault copyWith({
    int? id,
    String? vaultId,
    _i2.ByteData? publicKey,
    String? email,
    _i2.ByteData? keySalt,
    _i2.ByteData? keyVerification,
    DateTime? createdAt,
    DateTime? lastAccessedAt,
    bool? isActive,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Vault',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      if (publicKey != null) 'publicKey': publicKey?.toJson(),
      if (email != null) 'email': email,
      'keySalt': keySalt.toJson(),
      'keyVerification': keyVerification.toJson(),
      'createdAt': createdAt.toJson(),
      'lastAccessedAt': lastAccessedAt.toJson(),
      'isActive': isActive,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VaultImpl extends Vault {
  _VaultImpl({
    int? id,
    required String vaultId,
    _i2.ByteData? publicKey,
    String? email,
    required _i2.ByteData keySalt,
    required _i2.ByteData keyVerification,
    required DateTime createdAt,
    required DateTime lastAccessedAt,
    bool? isActive,
  }) : super._(
         id: id,
         vaultId: vaultId,
         publicKey: publicKey,
         email: email,
         keySalt: keySalt,
         keyVerification: keyVerification,
         createdAt: createdAt,
         lastAccessedAt: lastAccessedAt,
         isActive: isActive,
       );

  /// Returns a shallow copy of this [Vault]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Vault copyWith({
    Object? id = _Undefined,
    String? vaultId,
    Object? publicKey = _Undefined,
    Object? email = _Undefined,
    _i2.ByteData? keySalt,
    _i2.ByteData? keyVerification,
    DateTime? createdAt,
    DateTime? lastAccessedAt,
    bool? isActive,
  }) {
    return Vault(
      id: id is int? ? id : this.id,
      vaultId: vaultId ?? this.vaultId,
      publicKey: publicKey is _i2.ByteData?
          ? publicKey
          : this.publicKey?.clone(),
      email: email is String? ? email : this.email,
      keySalt: keySalt ?? this.keySalt.clone(),
      keyVerification: keyVerification ?? this.keyVerification.clone(),
      createdAt: createdAt ?? this.createdAt,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
