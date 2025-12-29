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

/// Exception thrown when sync operations fail.
abstract class SyncException
    implements
        _i1.SerializableException,
        _i1.SerializableModel,
        _i1.ProtocolSerialization {
  SyncException._({
    required this.code,
    required this.message,
    this.conflictingIds,
  });

  factory SyncException({
    required String code,
    required String message,
    List<String>? conflictingIds,
  }) = _SyncExceptionImpl;

  factory SyncException.fromJson(Map<String, dynamic> jsonSerialization) {
    return SyncException(
      code: jsonSerialization['code'] as String,
      message: jsonSerialization['message'] as String,
      conflictingIds: jsonSerialization['conflictingIds'] == null
          ? null
          : _i2.Protocol().deserialize<List<String>>(
              jsonSerialization['conflictingIds'],
            ),
    );
  }

  /// Error code for client handling
  String code;

  /// Human-readable error message
  String message;

  /// Optional conflicting object IDs
  List<String>? conflictingIds;

  /// Returns a shallow copy of this [SyncException]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  SyncException copyWith({
    String? code,
    String? message,
    List<String>? conflictingIds,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SyncException',
      'code': code,
      'message': message,
      if (conflictingIds != null) 'conflictingIds': conflictingIds?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SyncException',
      'code': code,
      'message': message,
      if (conflictingIds != null) 'conflictingIds': conflictingIds?.toJson(),
    };
  }

  @override
  String toString() {
    return 'SyncException(code: $code, message: $message, conflictingIds: $conflictingIds)';
  }
}

class _Undefined {}

class _SyncExceptionImpl extends SyncException {
  _SyncExceptionImpl({
    required String code,
    required String message,
    List<String>? conflictingIds,
  }) : super._(
         code: code,
         message: message,
         conflictingIds: conflictingIds,
       );

  /// Returns a shallow copy of this [SyncException]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  SyncException copyWith({
    String? code,
    String? message,
    Object? conflictingIds = _Undefined,
  }) {
    return SyncException(
      code: code ?? this.code,
      message: message ?? this.message,
      conflictingIds: conflictingIds is List<String>?
          ? conflictingIds
          : this.conflictingIds?.map((e0) => e0).toList(),
    );
  }
}
