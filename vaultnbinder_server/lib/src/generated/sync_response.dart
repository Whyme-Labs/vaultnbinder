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

/// Response payload for sync operations.
abstract class SyncResponse
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  SyncResponse._({
    required this.success,
    required this.changedBlobs,
    required this.conflictIds,
    required this.newCheckpoint,
    required this.serverTime,
    required this.totalChanges,
    required this.hasMore,
  });

  factory SyncResponse({
    required bool success,
    required List<_i2.CipherBlob> changedBlobs,
    required List<String> conflictIds,
    required DateTime newCheckpoint,
    required DateTime serverTime,
    required int totalChanges,
    required bool hasMore,
  }) = _SyncResponseImpl;

  factory SyncResponse.fromJson(Map<String, dynamic> jsonSerialization) {
    return SyncResponse(
      success: jsonSerialization['success'] as bool,
      changedBlobs: _i3.Protocol().deserialize<List<_i2.CipherBlob>>(
        jsonSerialization['changedBlobs'],
      ),
      conflictIds: _i3.Protocol().deserialize<List<String>>(
        jsonSerialization['conflictIds'],
      ),
      newCheckpoint: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['newCheckpoint'],
      ),
      serverTime: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['serverTime'],
      ),
      totalChanges: jsonSerialization['totalChanges'] as int,
      hasMore: jsonSerialization['hasMore'] as bool,
    );
  }

  /// Whether the sync was successful
  bool success;

  /// Blobs that have changed since last sync
  List<_i2.CipherBlob> changedBlobs;

  /// IDs of objects that had conflicts
  List<String> conflictIds;

  /// New checkpoint for next sync
  DateTime newCheckpoint;

  /// Server timestamp
  DateTime serverTime;

  /// Total count of changes available
  int totalChanges;

  /// Whether there are more changes to fetch
  bool hasMore;

  /// Returns a shallow copy of this [SyncResponse]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  SyncResponse copyWith({
    bool? success,
    List<_i2.CipherBlob>? changedBlobs,
    List<String>? conflictIds,
    DateTime? newCheckpoint,
    DateTime? serverTime,
    int? totalChanges,
    bool? hasMore,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SyncResponse',
      'success': success,
      'changedBlobs': changedBlobs.toJson(valueToJson: (v) => v.toJson()),
      'conflictIds': conflictIds.toJson(),
      'newCheckpoint': newCheckpoint.toJson(),
      'serverTime': serverTime.toJson(),
      'totalChanges': totalChanges,
      'hasMore': hasMore,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SyncResponse',
      'success': success,
      'changedBlobs': changedBlobs.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'conflictIds': conflictIds.toJson(),
      'newCheckpoint': newCheckpoint.toJson(),
      'serverTime': serverTime.toJson(),
      'totalChanges': totalChanges,
      'hasMore': hasMore,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _SyncResponseImpl extends SyncResponse {
  _SyncResponseImpl({
    required bool success,
    required List<_i2.CipherBlob> changedBlobs,
    required List<String> conflictIds,
    required DateTime newCheckpoint,
    required DateTime serverTime,
    required int totalChanges,
    required bool hasMore,
  }) : super._(
         success: success,
         changedBlobs: changedBlobs,
         conflictIds: conflictIds,
         newCheckpoint: newCheckpoint,
         serverTime: serverTime,
         totalChanges: totalChanges,
         hasMore: hasMore,
       );

  /// Returns a shallow copy of this [SyncResponse]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  SyncResponse copyWith({
    bool? success,
    List<_i2.CipherBlob>? changedBlobs,
    List<String>? conflictIds,
    DateTime? newCheckpoint,
    DateTime? serverTime,
    int? totalChanges,
    bool? hasMore,
  }) {
    return SyncResponse(
      success: success ?? this.success,
      changedBlobs:
          changedBlobs ?? this.changedBlobs.map((e0) => e0.copyWith()).toList(),
      conflictIds: conflictIds ?? this.conflictIds.map((e0) => e0).toList(),
      newCheckpoint: newCheckpoint ?? this.newCheckpoint,
      serverTime: serverTime ?? this.serverTime,
      totalChanges: totalChanges ?? this.totalChanges,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}
