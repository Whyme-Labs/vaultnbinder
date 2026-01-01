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

/// Exception thrown when usage limits are exceeded.
abstract class UsageLimitException
    implements
        _i1.SerializableException,
        _i1.SerializableModel,
        _i1.ProtocolSerialization {
  UsageLimitException._({
    required this.code,
    required this.message,
    required this.currentUsage,
    required this.limit,
    required this.tier,
    required this.upgradeRequired,
  });

  factory UsageLimitException({
    required String code,
    required String message,
    required int currentUsage,
    required int limit,
    required String tier,
    required bool upgradeRequired,
  }) = _UsageLimitExceptionImpl;

  factory UsageLimitException.fromJson(Map<String, dynamic> jsonSerialization) {
    return UsageLimitException(
      code: jsonSerialization['code'] as String,
      message: jsonSerialization['message'] as String,
      currentUsage: jsonSerialization['currentUsage'] as int,
      limit: jsonSerialization['limit'] as int,
      tier: jsonSerialization['tier'] as String,
      upgradeRequired: jsonSerialization['upgradeRequired'] as bool,
    );
  }

  /// Error code for client handling
  String code;

  /// Human-readable error message
  String message;

  /// Current usage amount
  int currentUsage;

  /// Maximum allowed limit
  int limit;

  /// Account tier (free, pro, team)
  String tier;

  /// Whether upgrading would resolve the limit
  bool upgradeRequired;

  /// Returns a shallow copy of this [UsageLimitException]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  UsageLimitException copyWith({
    String? code,
    String? message,
    int? currentUsage,
    int? limit,
    String? tier,
    bool? upgradeRequired,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UsageLimitException',
      'code': code,
      'message': message,
      'currentUsage': currentUsage,
      'limit': limit,
      'tier': tier,
      'upgradeRequired': upgradeRequired,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UsageLimitException',
      'code': code,
      'message': message,
      'currentUsage': currentUsage,
      'limit': limit,
      'tier': tier,
      'upgradeRequired': upgradeRequired,
    };
  }

  @override
  String toString() {
    return 'UsageLimitException(code: $code, message: $message, currentUsage: $currentUsage, limit: $limit, tier: $tier, upgradeRequired: $upgradeRequired)';
  }
}

class _UsageLimitExceptionImpl extends UsageLimitException {
  _UsageLimitExceptionImpl({
    required String code,
    required String message,
    required int currentUsage,
    required int limit,
    required String tier,
    required bool upgradeRequired,
  }) : super._(
         code: code,
         message: message,
         currentUsage: currentUsage,
         limit: limit,
         tier: tier,
         upgradeRequired: upgradeRequired,
       );

  /// Returns a shallow copy of this [UsageLimitException]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  UsageLimitException copyWith({
    String? code,
    String? message,
    int? currentUsage,
    int? limit,
    String? tier,
    bool? upgradeRequired,
  }) {
    return UsageLimitException(
      code: code ?? this.code,
      message: message ?? this.message,
      currentUsage: currentUsage ?? this.currentUsage,
      limit: limit ?? this.limit,
      tier: tier ?? this.tier,
      upgradeRequired: upgradeRequired ?? this.upgradeRequired,
    );
  }
}
