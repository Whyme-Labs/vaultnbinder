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

/// Tracks vault usage, limits, and subscription status.
/// Separate from Vault to keep auth data and billing data decoupled.
abstract class VaultAccount implements _i1.SerializableModel {
  VaultAccount._({
    this.id,
    required this.vaultId,
    String? tier,
    int? storageUsedBytes,
    int? blobCount,
    int? deviceCount,
    int? maxStorageBytes,
    int? maxDevices,
    int? maxBlobsPerDay,
    this.billingEmail,
    this.stripeCustomerId,
    this.stripeSubscriptionId,
    this.subscriptionExpiresAt,
    required this.createdAt,
    required this.lastActiveAt,
  }) : tier = tier ?? 'free',
       storageUsedBytes = storageUsedBytes ?? 0,
       blobCount = blobCount ?? 0,
       deviceCount = deviceCount ?? 0,
       maxStorageBytes = maxStorageBytes ?? 104857600,
       maxDevices = maxDevices ?? 2,
       maxBlobsPerDay = maxBlobsPerDay ?? 100;

  factory VaultAccount({
    int? id,
    required String vaultId,
    String? tier,
    int? storageUsedBytes,
    int? blobCount,
    int? deviceCount,
    int? maxStorageBytes,
    int? maxDevices,
    int? maxBlobsPerDay,
    String? billingEmail,
    String? stripeCustomerId,
    String? stripeSubscriptionId,
    DateTime? subscriptionExpiresAt,
    required DateTime createdAt,
    required DateTime lastActiveAt,
  }) = _VaultAccountImpl;

  factory VaultAccount.fromJson(Map<String, dynamic> jsonSerialization) {
    return VaultAccount(
      id: jsonSerialization['id'] as int?,
      vaultId: jsonSerialization['vaultId'] as String,
      tier: jsonSerialization['tier'] as String,
      storageUsedBytes: jsonSerialization['storageUsedBytes'] as int,
      blobCount: jsonSerialization['blobCount'] as int,
      deviceCount: jsonSerialization['deviceCount'] as int,
      maxStorageBytes: jsonSerialization['maxStorageBytes'] as int,
      maxDevices: jsonSerialization['maxDevices'] as int,
      maxBlobsPerDay: jsonSerialization['maxBlobsPerDay'] as int,
      billingEmail: jsonSerialization['billingEmail'] as String?,
      stripeCustomerId: jsonSerialization['stripeCustomerId'] as String?,
      stripeSubscriptionId:
          jsonSerialization['stripeSubscriptionId'] as String?,
      subscriptionExpiresAt: jsonSerialization['subscriptionExpiresAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['subscriptionExpiresAt'],
            ),
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      lastActiveAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['lastActiveAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Reference to the vault
  String vaultId;

  /// Subscription tier (free, pro, team)
  String tier;

  /// Current storage used in bytes
  int storageUsedBytes;

  /// Number of encrypted blobs stored
  int blobCount;

  /// Number of registered devices
  int deviceCount;

  /// Maximum storage allowed (based on tier)
  int maxStorageBytes;

  /// Maximum devices allowed (based on tier)
  int maxDevices;

  /// Maximum blobs allowed per day (rate limit)
  int maxBlobsPerDay;

  /// Billing email (optional, for receipts)
  String? billingEmail;

  /// Stripe customer ID (optional)
  String? stripeCustomerId;

  /// Stripe subscription ID (optional)
  String? stripeSubscriptionId;

  /// When subscription expires (null = no expiry for free tier)
  DateTime? subscriptionExpiresAt;

  /// When the account was created
  DateTime createdAt;

  /// Last activity timestamp
  DateTime lastActiveAt;

  /// Returns a shallow copy of this [VaultAccount]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  VaultAccount copyWith({
    int? id,
    String? vaultId,
    String? tier,
    int? storageUsedBytes,
    int? blobCount,
    int? deviceCount,
    int? maxStorageBytes,
    int? maxDevices,
    int? maxBlobsPerDay,
    String? billingEmail,
    String? stripeCustomerId,
    String? stripeSubscriptionId,
    DateTime? subscriptionExpiresAt,
    DateTime? createdAt,
    DateTime? lastActiveAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'VaultAccount',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'tier': tier,
      'storageUsedBytes': storageUsedBytes,
      'blobCount': blobCount,
      'deviceCount': deviceCount,
      'maxStorageBytes': maxStorageBytes,
      'maxDevices': maxDevices,
      'maxBlobsPerDay': maxBlobsPerDay,
      if (billingEmail != null) 'billingEmail': billingEmail,
      if (stripeCustomerId != null) 'stripeCustomerId': stripeCustomerId,
      if (stripeSubscriptionId != null)
        'stripeSubscriptionId': stripeSubscriptionId,
      if (subscriptionExpiresAt != null)
        'subscriptionExpiresAt': subscriptionExpiresAt?.toJson(),
      'createdAt': createdAt.toJson(),
      'lastActiveAt': lastActiveAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _VaultAccountImpl extends VaultAccount {
  _VaultAccountImpl({
    int? id,
    required String vaultId,
    String? tier,
    int? storageUsedBytes,
    int? blobCount,
    int? deviceCount,
    int? maxStorageBytes,
    int? maxDevices,
    int? maxBlobsPerDay,
    String? billingEmail,
    String? stripeCustomerId,
    String? stripeSubscriptionId,
    DateTime? subscriptionExpiresAt,
    required DateTime createdAt,
    required DateTime lastActiveAt,
  }) : super._(
         id: id,
         vaultId: vaultId,
         tier: tier,
         storageUsedBytes: storageUsedBytes,
         blobCount: blobCount,
         deviceCount: deviceCount,
         maxStorageBytes: maxStorageBytes,
         maxDevices: maxDevices,
         maxBlobsPerDay: maxBlobsPerDay,
         billingEmail: billingEmail,
         stripeCustomerId: stripeCustomerId,
         stripeSubscriptionId: stripeSubscriptionId,
         subscriptionExpiresAt: subscriptionExpiresAt,
         createdAt: createdAt,
         lastActiveAt: lastActiveAt,
       );

  /// Returns a shallow copy of this [VaultAccount]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  VaultAccount copyWith({
    Object? id = _Undefined,
    String? vaultId,
    String? tier,
    int? storageUsedBytes,
    int? blobCount,
    int? deviceCount,
    int? maxStorageBytes,
    int? maxDevices,
    int? maxBlobsPerDay,
    Object? billingEmail = _Undefined,
    Object? stripeCustomerId = _Undefined,
    Object? stripeSubscriptionId = _Undefined,
    Object? subscriptionExpiresAt = _Undefined,
    DateTime? createdAt,
    DateTime? lastActiveAt,
  }) {
    return VaultAccount(
      id: id is int? ? id : this.id,
      vaultId: vaultId ?? this.vaultId,
      tier: tier ?? this.tier,
      storageUsedBytes: storageUsedBytes ?? this.storageUsedBytes,
      blobCount: blobCount ?? this.blobCount,
      deviceCount: deviceCount ?? this.deviceCount,
      maxStorageBytes: maxStorageBytes ?? this.maxStorageBytes,
      maxDevices: maxDevices ?? this.maxDevices,
      maxBlobsPerDay: maxBlobsPerDay ?? this.maxBlobsPerDay,
      billingEmail: billingEmail is String? ? billingEmail : this.billingEmail,
      stripeCustomerId: stripeCustomerId is String?
          ? stripeCustomerId
          : this.stripeCustomerId,
      stripeSubscriptionId: stripeSubscriptionId is String?
          ? stripeSubscriptionId
          : this.stripeSubscriptionId,
      subscriptionExpiresAt: subscriptionExpiresAt is DateTime?
          ? subscriptionExpiresAt
          : this.subscriptionExpiresAt,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
    );
  }
}
