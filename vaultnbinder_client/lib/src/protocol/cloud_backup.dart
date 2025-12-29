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

/// Cloud backup metadata and storage.
abstract class CloudBackup implements _i1.SerializableModel {
  CloudBackup._({
    this.id,
    required this.vaultId,
    required this.backupId,
    required this.createdAt,
    required this.createdByDevice,
    required this.sizeBytes,
    required this.encryptedData,
    int? formatVersion,
    this.label,
  }) : formatVersion = formatVersion ?? 1;

  factory CloudBackup({
    int? id,
    required String vaultId,
    required String backupId,
    required DateTime createdAt,
    required String createdByDevice,
    required int sizeBytes,
    required _i2.ByteData encryptedData,
    int? formatVersion,
    String? label,
  }) = _CloudBackupImpl;

  factory CloudBackup.fromJson(Map<String, dynamic> jsonSerialization) {
    return CloudBackup(
      id: jsonSerialization['id'] as int?,
      vaultId: jsonSerialization['vaultId'] as String,
      backupId: jsonSerialization['backupId'] as String,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      createdByDevice: jsonSerialization['createdByDevice'] as String,
      sizeBytes: jsonSerialization['sizeBytes'] as int,
      encryptedData: _i1.ByteDataJsonExtension.fromJson(
        jsonSerialization['encryptedData'],
      ),
      formatVersion: jsonSerialization['formatVersion'] as int,
      label: jsonSerialization['label'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Reference to the vault
  String vaultId;

  /// Unique backup identifier
  String backupId;

  /// When the backup was created
  DateTime createdAt;

  /// Device that created the backup
  String createdByDevice;

  /// Size of the backup in bytes
  int sizeBytes;

  /// Encrypted backup data (full vault snapshot)
  _i2.ByteData encryptedData;

  /// Backup format version
  int formatVersion;

  /// Optional description/label
  String? label;

  /// Returns a shallow copy of this [CloudBackup]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  CloudBackup copyWith({
    int? id,
    String? vaultId,
    String? backupId,
    DateTime? createdAt,
    String? createdByDevice,
    int? sizeBytes,
    _i2.ByteData? encryptedData,
    int? formatVersion,
    String? label,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CloudBackup',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'backupId': backupId,
      'createdAt': createdAt.toJson(),
      'createdByDevice': createdByDevice,
      'sizeBytes': sizeBytes,
      'encryptedData': encryptedData.toJson(),
      'formatVersion': formatVersion,
      if (label != null) 'label': label,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CloudBackupImpl extends CloudBackup {
  _CloudBackupImpl({
    int? id,
    required String vaultId,
    required String backupId,
    required DateTime createdAt,
    required String createdByDevice,
    required int sizeBytes,
    required _i2.ByteData encryptedData,
    int? formatVersion,
    String? label,
  }) : super._(
         id: id,
         vaultId: vaultId,
         backupId: backupId,
         createdAt: createdAt,
         createdByDevice: createdByDevice,
         sizeBytes: sizeBytes,
         encryptedData: encryptedData,
         formatVersion: formatVersion,
         label: label,
       );

  /// Returns a shallow copy of this [CloudBackup]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  CloudBackup copyWith({
    Object? id = _Undefined,
    String? vaultId,
    String? backupId,
    DateTime? createdAt,
    String? createdByDevice,
    int? sizeBytes,
    _i2.ByteData? encryptedData,
    int? formatVersion,
    Object? label = _Undefined,
  }) {
    return CloudBackup(
      id: id is int? ? id : this.id,
      vaultId: vaultId ?? this.vaultId,
      backupId: backupId ?? this.backupId,
      createdAt: createdAt ?? this.createdAt,
      createdByDevice: createdByDevice ?? this.createdByDevice,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      encryptedData: encryptedData ?? this.encryptedData.clone(),
      formatVersion: formatVersion ?? this.formatVersion,
      label: label is String? ? label : this.label,
    );
  }
}
