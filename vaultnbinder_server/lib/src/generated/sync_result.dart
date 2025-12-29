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
import 'package:vaultnbinder_server_server/src/generated/protocol.dart' as _i2;

/// Result of a sync operation.
abstract class SyncResult
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  SyncResult._({
    required this.success,
    required this.pulledCount,
    required this.pushedCount,
    required this.conflictIds,
    required this.newCheckpoint,
    required this.serverTime,
  });

  factory SyncResult({
    required bool success,
    required int pulledCount,
    required int pushedCount,
    required List<String> conflictIds,
    required DateTime newCheckpoint,
    required DateTime serverTime,
  }) = _SyncResultImpl;

  factory SyncResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return SyncResult(
      success: jsonSerialization['success'] as bool,
      pulledCount: jsonSerialization['pulledCount'] as int,
      pushedCount: jsonSerialization['pushedCount'] as int,
      conflictIds: _i2.Protocol().deserialize<List<String>>(
        jsonSerialization['conflictIds'],
      ),
      newCheckpoint: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['newCheckpoint'],
      ),
      serverTime: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['serverTime'],
      ),
    );
  }

  /// Whether the sync was successful
  bool success;

  /// Number of objects pulled from server
  int pulledCount;

  /// Number of objects pushed to server
  int pushedCount;

  /// IDs of objects that had conflicts
  List<String> conflictIds;

  /// New sync checkpoint timestamp
  DateTime newCheckpoint;

  /// Server timestamp for clock sync
  DateTime serverTime;

  /// Returns a shallow copy of this [SyncResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  SyncResult copyWith({
    bool? success,
    int? pulledCount,
    int? pushedCount,
    List<String>? conflictIds,
    DateTime? newCheckpoint,
    DateTime? serverTime,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SyncResult',
      'success': success,
      'pulledCount': pulledCount,
      'pushedCount': pushedCount,
      'conflictIds': conflictIds.toJson(),
      'newCheckpoint': newCheckpoint.toJson(),
      'serverTime': serverTime.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SyncResult',
      'success': success,
      'pulledCount': pulledCount,
      'pushedCount': pushedCount,
      'conflictIds': conflictIds.toJson(),
      'newCheckpoint': newCheckpoint.toJson(),
      'serverTime': serverTime.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _SyncResultImpl extends SyncResult {
  _SyncResultImpl({
    required bool success,
    required int pulledCount,
    required int pushedCount,
    required List<String> conflictIds,
    required DateTime newCheckpoint,
    required DateTime serverTime,
  }) : super._(
         success: success,
         pulledCount: pulledCount,
         pushedCount: pushedCount,
         conflictIds: conflictIds,
         newCheckpoint: newCheckpoint,
         serverTime: serverTime,
       );

  /// Returns a shallow copy of this [SyncResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  SyncResult copyWith({
    bool? success,
    int? pulledCount,
    int? pushedCount,
    List<String>? conflictIds,
    DateTime? newCheckpoint,
    DateTime? serverTime,
  }) {
    return SyncResult(
      success: success ?? this.success,
      pulledCount: pulledCount ?? this.pulledCount,
      pushedCount: pushedCount ?? this.pushedCount,
      conflictIds: conflictIds ?? this.conflictIds.map((e0) => e0).toList(),
      newCheckpoint: newCheckpoint ?? this.newCheckpoint,
      serverTime: serverTime ?? this.serverTime,
    );
  }
}
