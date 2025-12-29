import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Endpoint for device registration and management.
class DeviceEndpoint extends Endpoint {
  /// Register a new device for a vault.
  ///
  /// Returns the registered device if successful.
  Future<Device> registerDevice(
    Session session, {
    required String vaultId,
    required String deviceId,
    required String deviceName,
    required String platform,
    String? pushToken,
  }) async {
    // Verify vault exists
    final vault = await Vault.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId) & t.isActive.equals(true),
    );

    if (vault == null) {
      throw AuthException(
        code: 'VAULT_NOT_FOUND',
        message: 'Vault not found or inactive',
      );
    }

    // Check if device already exists
    final existing = await Device.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId) & t.deviceId.equals(deviceId),
    );

    final now = DateTime.now().toUtc();

    if (existing != null) {
      // Update existing device
      final updated = existing.copyWith(
        deviceName: deviceName,
        platform: platform,
        pushToken: pushToken,
        isAuthorized: true,
        lastSyncAt: now,
      );
      await Device.db.updateRow(session, updated);
      return updated;
    }

    // Create new device
    final device = Device(
      vaultId: vaultId,
      deviceId: deviceId,
      deviceName: deviceName,
      platform: platform,
      registeredAt: now,
      lastSyncAt: now,
      pushToken: pushToken,
      isAuthorized: true,
    );

    await Device.db.insertRow(session, device);

    // Update vault's last accessed time
    await Vault.db.updateRow(
      session,
      vault.copyWith(lastAccessedAt: now),
    );

    return device;
  }

  /// Update device information.
  Future<Device> updateDevice(
    Session session, {
    required String vaultId,
    required String deviceId,
    String? deviceName,
    String? pushToken,
  }) async {
    final device = await Device.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId) & t.deviceId.equals(deviceId),
    );

    if (device == null) {
      throw AuthException(
        code: 'DEVICE_NOT_FOUND',
        message: 'Device not found',
      );
    }

    final updated = device.copyWith(
      deviceName: deviceName ?? device.deviceName,
      pushToken: pushToken,
    );

    await Device.db.updateRow(session, updated);
    return updated;
  }

  /// Get all devices registered to a vault.
  Future<List<Device>> getDevices(
    Session session, {
    required String vaultId,
  }) async {
    return await Device.db.find(
      session,
      where: (t) => t.vaultId.equals(vaultId),
      orderBy: (t) => t.registeredAt,
    );
  }

  /// Deauthorize a device (revoke access).
  Future<bool> deauthorizeDevice(
    Session session, {
    required String vaultId,
    required String deviceId,
    required String requestingDeviceId,
  }) async {
    // Validate the requesting device is authorized
    final requestingDevice = await Device.db.findFirstRow(
      session,
      where: (t) =>
        t.vaultId.equals(vaultId) &
        t.deviceId.equals(requestingDeviceId) &
        t.isAuthorized.equals(true),
    );

    if (requestingDevice == null) {
      throw AuthException(
        code: 'NOT_AUTHORIZED',
        message: 'Requesting device is not authorized',
      );
    }

    // Find and deauthorize the target device
    final targetDevice = await Device.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId) & t.deviceId.equals(deviceId),
    );

    if (targetDevice == null) {
      return false;
    }

    await Device.db.updateRow(
      session,
      targetDevice.copyWith(isAuthorized: false),
    );

    return true;
  }

  /// Remove a device completely.
  Future<bool> removeDevice(
    Session session, {
    required String vaultId,
    required String deviceId,
    required String requestingDeviceId,
  }) async {
    // Validate the requesting device
    final requestingDevice = await Device.db.findFirstRow(
      session,
      where: (t) =>
        t.vaultId.equals(vaultId) &
        t.deviceId.equals(requestingDeviceId) &
        t.isAuthorized.equals(true),
    );

    if (requestingDevice == null) {
      throw AuthException(
        code: 'NOT_AUTHORIZED',
        message: 'Requesting device is not authorized',
      );
    }

    // Find the target device
    final targetDevice = await Device.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId) & t.deviceId.equals(deviceId),
    );

    if (targetDevice == null) {
      return false;
    }

    // Delete sync checkpoint
    final checkpoint = await SyncCheckpoint.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId) & t.deviceId.equals(deviceId),
    );
    if (checkpoint != null) {
      await SyncCheckpoint.db.deleteRow(session, checkpoint);
    }

    // Delete the device
    await Device.db.deleteRow(session, targetDevice);

    return true;
  }

  /// Check if a device is authorized.
  Future<bool> isDeviceAuthorized(
    Session session, {
    required String vaultId,
    required String deviceId,
  }) async {
    final device = await Device.db.findFirstRow(
      session,
      where: (t) =>
        t.vaultId.equals(vaultId) &
        t.deviceId.equals(deviceId) &
        t.isAuthorized.equals(true),
    );
    return device != null;
  }
}
