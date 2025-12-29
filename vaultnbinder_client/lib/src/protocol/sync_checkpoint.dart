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

/// Tracks sync state for each device.
abstract class SyncCheckpoint implements _i1.SerializableModel {
  SyncCheckpoint._({
    this.id,
    required this.vaultId,
    required this.deviceId,
    required this.lastSyncAt,
    this.vectorClock,
    int? lastSyncCount,
  }) : lastSyncCount = lastSyncCount ?? 0;

  factory SyncCheckpoint({
    int? id,
    required String vaultId,
    required String deviceId,
    required DateTime lastSyncAt,
    String? vectorClock,
    int? lastSyncCount,
  }) = _SyncCheckpointImpl;

  factory SyncCheckpoint.fromJson(Map<String, dynamic> jsonSerialization) {
    return SyncCheckpoint(
      id: jsonSerialization['id'] as int?,
      vaultId: jsonSerialization['vaultId'] as String,
      deviceId: jsonSerialization['deviceId'] as String,
      lastSyncAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastSyncAt'],
      ),
      vectorClock: jsonSerialization['vectorClock'] as String?,
      lastSyncCount: jsonSerialization['lastSyncCount'] as int,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Reference to the vault
  String vaultId;

  /// Reference to the device
  String deviceId;

  /// Last successful sync timestamp
  DateTime lastSyncAt;

  /// Vector clock for conflict resolution (JSON string)
  String? vectorClock;

  /// Number of objects synced in last operation
  int lastSyncCount;

  /// Returns a shallow copy of this [SyncCheckpoint]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  SyncCheckpoint copyWith({
    int? id,
    String? vaultId,
    String? deviceId,
    DateTime? lastSyncAt,
    String? vectorClock,
    int? lastSyncCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SyncCheckpoint',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'deviceId': deviceId,
      'lastSyncAt': lastSyncAt.toJson(),
      if (vectorClock != null) 'vectorClock': vectorClock,
      'lastSyncCount': lastSyncCount,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SyncCheckpointImpl extends SyncCheckpoint {
  _SyncCheckpointImpl({
    int? id,
    required String vaultId,
    required String deviceId,
    required DateTime lastSyncAt,
    String? vectorClock,
    int? lastSyncCount,
  }) : super._(
         id: id,
         vaultId: vaultId,
         deviceId: deviceId,
         lastSyncAt: lastSyncAt,
         vectorClock: vectorClock,
         lastSyncCount: lastSyncCount,
       );

  /// Returns a shallow copy of this [SyncCheckpoint]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  SyncCheckpoint copyWith({
    Object? id = _Undefined,
    String? vaultId,
    String? deviceId,
    DateTime? lastSyncAt,
    Object? vectorClock = _Undefined,
    int? lastSyncCount,
  }) {
    return SyncCheckpoint(
      id: id is int? ? id : this.id,
      vaultId: vaultId ?? this.vaultId,
      deviceId: deviceId ?? this.deviceId,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      vectorClock: vectorClock is String? ? vectorClock : this.vectorClock,
      lastSyncCount: lastSyncCount ?? this.lastSyncCount,
    );
  }
}
