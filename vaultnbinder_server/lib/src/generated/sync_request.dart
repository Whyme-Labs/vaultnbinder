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
import 'cipher_blob.dart' as _i2;
import 'package:vaultnbinder_server_server/src/generated/protocol.dart' as _i3;

/// Request payload for sync operations.
abstract class SyncRequest
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  SyncRequest._({
    required this.vaultId,
    required this.deviceId,
    this.lastSyncAt,
    this.blobsToPush,
    this.objectIdsToFetch,
    this.objectTypesToFetch,
  });

  factory SyncRequest({
    required String vaultId,
    required String deviceId,
    DateTime? lastSyncAt,
    List<_i2.CipherBlob>? blobsToPush,
    List<String>? objectIdsToFetch,
    List<String>? objectTypesToFetch,
  }) = _SyncRequestImpl;

  factory SyncRequest.fromJson(Map<String, dynamic> jsonSerialization) {
    return SyncRequest(
      vaultId: jsonSerialization['vaultId'] as String,
      deviceId: jsonSerialization['deviceId'] as String,
      lastSyncAt: jsonSerialization['lastSyncAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['lastSyncAt']),
      blobsToPush: jsonSerialization['blobsToPush'] == null
          ? null
          : _i3.Protocol().deserialize<List<_i2.CipherBlob>>(
              jsonSerialization['blobsToPush'],
            ),
      objectIdsToFetch: jsonSerialization['objectIdsToFetch'] == null
          ? null
          : _i3.Protocol().deserialize<List<String>>(
              jsonSerialization['objectIdsToFetch'],
            ),
      objectTypesToFetch: jsonSerialization['objectTypesToFetch'] == null
          ? null
          : _i3.Protocol().deserialize<List<String>>(
              jsonSerialization['objectTypesToFetch'],
            ),
    );
  }

  /// Vault ID
  String vaultId;

  /// Device ID making the request
  String deviceId;

  /// Last sync timestamp (for delta sync)
  DateTime? lastSyncAt;

  /// Blobs to push to server
  List<_i2.CipherBlob>? blobsToPush;

  /// Specific object IDs to fetch (optional)
  List<String>? objectIdsToFetch;

  /// Object types to fetch (optional filter)
  List<String>? objectTypesToFetch;

  /// Returns a shallow copy of this [SyncRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  SyncRequest copyWith({
    String? vaultId,
    String? deviceId,
    DateTime? lastSyncAt,
    List<_i2.CipherBlob>? blobsToPush,
    List<String>? objectIdsToFetch,
    List<String>? objectTypesToFetch,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SyncRequest',
      'vaultId': vaultId,
      'deviceId': deviceId,
      if (lastSyncAt != null) 'lastSyncAt': lastSyncAt?.toJson(),
      if (blobsToPush != null)
        'blobsToPush': blobsToPush?.toJson(valueToJson: (v) => v.toJson()),
      if (objectIdsToFetch != null)
        'objectIdsToFetch': objectIdsToFetch?.toJson(),
      if (objectTypesToFetch != null)
        'objectTypesToFetch': objectTypesToFetch?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SyncRequest',
      'vaultId': vaultId,
      'deviceId': deviceId,
      if (lastSyncAt != null) 'lastSyncAt': lastSyncAt?.toJson(),
      if (blobsToPush != null)
        'blobsToPush': blobsToPush?.toJson(
          valueToJson: (v) => v.toJsonForProtocol(),
        ),
      if (objectIdsToFetch != null)
        'objectIdsToFetch': objectIdsToFetch?.toJson(),
      if (objectTypesToFetch != null)
        'objectTypesToFetch': objectTypesToFetch?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SyncRequestImpl extends SyncRequest {
  _SyncRequestImpl({
    required String vaultId,
    required String deviceId,
    DateTime? lastSyncAt,
    List<_i2.CipherBlob>? blobsToPush,
    List<String>? objectIdsToFetch,
    List<String>? objectTypesToFetch,
  }) : super._(
         vaultId: vaultId,
         deviceId: deviceId,
         lastSyncAt: lastSyncAt,
         blobsToPush: blobsToPush,
         objectIdsToFetch: objectIdsToFetch,
         objectTypesToFetch: objectTypesToFetch,
       );

  /// Returns a shallow copy of this [SyncRequest]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  SyncRequest copyWith({
    String? vaultId,
    String? deviceId,
    Object? lastSyncAt = _Undefined,
    Object? blobsToPush = _Undefined,
    Object? objectIdsToFetch = _Undefined,
    Object? objectTypesToFetch = _Undefined,
  }) {
    return SyncRequest(
      vaultId: vaultId ?? this.vaultId,
      deviceId: deviceId ?? this.deviceId,
      lastSyncAt: lastSyncAt is DateTime? ? lastSyncAt : this.lastSyncAt,
      blobsToPush: blobsToPush is List<_i2.CipherBlob>?
          ? blobsToPush
          : this.blobsToPush?.map((e0) => e0.copyWith()).toList(),
      objectIdsToFetch: objectIdsToFetch is List<String>?
          ? objectIdsToFetch
          : this.objectIdsToFetch?.map((e0) => e0).toList(),
      objectTypesToFetch: objectTypesToFetch is List<String>?
          ? objectTypesToFetch
          : this.objectTypesToFetch?.map((e0) => e0).toList(),
    );
  }
}
