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

/// Encrypted data blob for sync.
/// The server never sees plaintext - only ciphertext.
abstract class CipherBlob implements _i1.SerializableModel {
  CipherBlob._({
    this.id,
    required this.vaultId,
    required this.objectId,
    required this.objectType,
    required this.ciphertext,
    required this.encryptedDek,
    required this.version,
    required this.lastModified,
    required this.lastModifiedBy,
    bool? isDeleted,
  }) : isDeleted = isDeleted ?? false;

  factory CipherBlob({
    int? id,
    required String vaultId,
    required String objectId,
    required String objectType,
    required _i2.ByteData ciphertext,
    required _i2.ByteData encryptedDek,
    required int version,
    required DateTime lastModified,
    required String lastModifiedBy,
    bool? isDeleted,
  }) = _CipherBlobImpl;

  factory CipherBlob.fromJson(Map<String, dynamic> jsonSerialization) {
    return CipherBlob(
      id: jsonSerialization['id'] as int?,
      vaultId: jsonSerialization['vaultId'] as String,
      objectId: jsonSerialization['objectId'] as String,
      objectType: jsonSerialization['objectType'] as String,
      ciphertext: _i1.ByteDataJsonExtension.fromJson(
        jsonSerialization['ciphertext'],
      ),
      encryptedDek: _i1.ByteDataJsonExtension.fromJson(
        jsonSerialization['encryptedDek'],
      ),
      version: jsonSerialization['version'] as int,
      lastModified: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastModified'],
      ),
      lastModifiedBy: jsonSerialization['lastModifiedBy'] as String,
      isDeleted: jsonSerialization['isDeleted'] as bool,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Reference to the vault
  String vaultId;

  /// Unique object identifier (from client)
  String objectId;

  /// Type of object (card, record, attachment, life_log_entry, link)
  String objectType;

  /// Encrypted content (XChaCha20-Poly1305)
  _i2.ByteData ciphertext;

  /// Encrypted DEK (wrapped with vault root key)
  _i2.ByteData encryptedDek;

  /// Version number for conflict detection
  int version;

  /// When this blob was last modified
  DateTime lastModified;

  /// Device ID that made this change
  String lastModifiedBy;

  /// Whether this object has been soft-deleted
  bool isDeleted;

  /// Returns a shallow copy of this [CipherBlob]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CipherBlob copyWith({
    int? id,
    String? vaultId,
    String? objectId,
    String? objectType,
    _i2.ByteData? ciphertext,
    _i2.ByteData? encryptedDek,
    int? version,
    DateTime? lastModified,
    String? lastModifiedBy,
    bool? isDeleted,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CipherBlob',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'objectId': objectId,
      'objectType': objectType,
      'ciphertext': ciphertext.toJson(),
      'encryptedDek': encryptedDek.toJson(),
      'version': version,
      'lastModified': lastModified.toJson(),
      'lastModifiedBy': lastModifiedBy,
      'isDeleted': isDeleted,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CipherBlobImpl extends CipherBlob {
  _CipherBlobImpl({
    int? id,
    required String vaultId,
    required String objectId,
    required String objectType,
    required _i2.ByteData ciphertext,
    required _i2.ByteData encryptedDek,
    required int version,
    required DateTime lastModified,
    required String lastModifiedBy,
    bool? isDeleted,
  }) : super._(
         id: id,
         vaultId: vaultId,
         objectId: objectId,
         objectType: objectType,
         ciphertext: ciphertext,
         encryptedDek: encryptedDek,
         version: version,
         lastModified: lastModified,
         lastModifiedBy: lastModifiedBy,
         isDeleted: isDeleted,
       );

  /// Returns a shallow copy of this [CipherBlob]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CipherBlob copyWith({
    Object? id = _Undefined,
    String? vaultId,
    String? objectId,
    String? objectType,
    _i2.ByteData? ciphertext,
    _i2.ByteData? encryptedDek,
    int? version,
    DateTime? lastModified,
    String? lastModifiedBy,
    bool? isDeleted,
  }) {
    return CipherBlob(
      id: id is int? ? id : this.id,
      vaultId: vaultId ?? this.vaultId,
      objectId: objectId ?? this.objectId,
      objectType: objectType ?? this.objectType,
      ciphertext: ciphertext ?? this.ciphertext.clone(),
      encryptedDek: encryptedDek ?? this.encryptedDek.clone(),
      version: version ?? this.version,
      lastModified: lastModified ?? this.lastModified,
      lastModifiedBy: lastModifiedBy ?? this.lastModifiedBy,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
