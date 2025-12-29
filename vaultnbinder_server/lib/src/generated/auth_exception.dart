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

/// Exception thrown for authentication/authorization failures.
abstract class AuthException
    implements
        _i1.SerializableException,
        _i1.SerializableModel,
        _i1.ProtocolSerialization {
  AuthException._({
    required this.code,
    required this.message,
  });

  factory AuthException({
    required String code,
    required String message,
  }) = _AuthExceptionImpl;

  factory AuthException.fromJson(Map<String, dynamic> jsonSerialization) {
    return AuthException(
      code: jsonSerialization['code'] as String,
      message: jsonSerialization['message'] as String,
    );
  }

  /// Error code for client handling
  String code;

  /// Human-readable error message
  String message;

  /// Returns a shallow copy of this [AuthException]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AuthException copyWith({
    String? code,
    String? message,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AuthException',
      'code': code,
      'message': message,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AuthException',
      'code': code,
      'message': message,
    };
  }

  @override
  String toString() {
    return 'AuthException(code: $code, message: $message)';
  }
}

class _AuthExceptionImpl extends AuthException {
  _AuthExceptionImpl({
    required String code,
    required String message,
  }) : super._(
         code: code,
         message: message,
       );

  /// Returns a shallow copy of this [AuthException]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AuthException copyWith({
    String? code,
    String? message,
  }) {
    return AuthException(
      code: code ?? this.code,
      message: message ?? this.message,
    );
  }
}
