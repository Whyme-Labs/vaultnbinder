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

/// Represents a registered device that can sync with the vault.
abstract class Device implements _i1.SerializableModel {
  Device._({
    this.id,
    required this.vaultId,
    required this.deviceId,
    required this.deviceName,
    required this.platform,
    required this.registeredAt,
    this.lastSyncAt,
    this.pushToken,
    bool? isAuthorized,
  }) : isAuthorized = isAuthorized ?? true;

  factory Device({
    int? id,
    required String vaultId,
    required String deviceId,
    required String deviceName,
    required String platform,
    required DateTime registeredAt,
    DateTime? lastSyncAt,
    String? pushToken,
    bool? isAuthorized,
  }) = _DeviceImpl;

  factory Device.fromJson(Map<String, dynamic> jsonSerialization) {
    return Device(
      id: jsonSerialization['id'] as int?,
      vaultId: jsonSerialization['vaultId'] as String,
      deviceId: jsonSerialization['deviceId'] as String,
      deviceName: jsonSerialization['deviceName'] as String,
      platform: jsonSerialization['platform'] as String,
      registeredAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['registeredAt'],
      ),
      lastSyncAt: jsonSerialization['lastSyncAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['lastSyncAt']),
      pushToken: jsonSerialization['pushToken'] as String?,
      isAuthorized: jsonSerialization['isAuthorized'] as bool,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Reference to the vault
  String vaultId;

  /// Unique device identifier (UUID)
  String deviceId;

  /// Human-readable device name (e.g., "iPhone 15 Pro")
  String deviceName;

  /// Device platform (ios, android, macos, windows, linux, web)
  String platform;

  /// When the device was registered
  DateTime registeredAt;

  /// Last sync timestamp
  DateTime? lastSyncAt;

  /// Push notification token (for sync notifications)
  String? pushToken;

  /// Whether the device is currently authorized
  bool isAuthorized;

  /// Returns a shallow copy of this [Device]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Device copyWith({
    int? id,
    String? vaultId,
    String? deviceId,
    String? deviceName,
    String? platform,
    DateTime? registeredAt,
    DateTime? lastSyncAt,
    String? pushToken,
    bool? isAuthorized,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Device',
      if (id != null) 'id': id,
      'vaultId': vaultId,
      'deviceId': deviceId,
      'deviceName': deviceName,
      'platform': platform,
      'registeredAt': registeredAt.toJson(),
      if (lastSyncAt != null) 'lastSyncAt': lastSyncAt?.toJson(),
      if (pushToken != null) 'pushToken': pushToken,
      'isAuthorized': isAuthorized,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DeviceImpl extends Device {
  _DeviceImpl({
    int? id,
    required String vaultId,
    required String deviceId,
    required String deviceName,
    required String platform,
    required DateTime registeredAt,
    DateTime? lastSyncAt,
    String? pushToken,
    bool? isAuthorized,
  }) : super._(
         id: id,
         vaultId: vaultId,
         deviceId: deviceId,
         deviceName: deviceName,
         platform: platform,
         registeredAt: registeredAt,
         lastSyncAt: lastSyncAt,
         pushToken: pushToken,
         isAuthorized: isAuthorized,
       );

  /// Returns a shallow copy of this [Device]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Device copyWith({
    Object? id = _Undefined,
    String? vaultId,
    String? deviceId,
    String? deviceName,
    String? platform,
    DateTime? registeredAt,
    Object? lastSyncAt = _Undefined,
    Object? pushToken = _Undefined,
    bool? isAuthorized,
  }) {
    return Device(
      id: id is int? ? id : this.id,
      vaultId: vaultId ?? this.vaultId,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      platform: platform ?? this.platform,
      registeredAt: registeredAt ?? this.registeredAt,
      lastSyncAt: lastSyncAt is DateTime? ? lastSyncAt : this.lastSyncAt,
      pushToken: pushToken is String? ? pushToken : this.pushToken,
      isAuthorized: isAuthorized ?? this.isAuthorized,
    );
  }
}
