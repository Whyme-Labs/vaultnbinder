import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Endpoint for cloud backup operations.
///
/// Stores encrypted vault snapshots in the cloud.
class BackupEndpoint extends Endpoint {
  /// Maximum number of backups to keep per vault.
  static const int maxBackupsPerVault = 10;

  /// Create a cloud backup.
  ///
  /// The backup is a complete encrypted snapshot of the vault.
  Future<CloudBackup> createBackup(
    Session session, {
    required String vaultId,
    required String deviceId,
    required String backupId,
    required ByteData encryptedData,
    String? label,
  }) async {
    // Validate device
    final device = await Device.db.findFirstRow(
      session,
      where: (t) =>
        t.vaultId.equals(vaultId) &
        t.deviceId.equals(deviceId) &
        t.isAuthorized.equals(true),
    );

    if (device == null) {
      throw AuthException(
        code: 'DEVICE_NOT_AUTHORIZED',
        message: 'Device is not authorized for this vault',
      );
    }

    final now = DateTime.now().toUtc();

    // Create the backup
    final backup = CloudBackup(
      vaultId: vaultId,
      backupId: backupId,
      createdAt: now,
      createdByDevice: deviceId,
      sizeBytes: encryptedData.lengthInBytes,
      encryptedData: encryptedData,
      formatVersion: 1,
      label: label,
    );

    await CloudBackup.db.insertRow(session, backup);

    // Cleanup old backups (keep only maxBackupsPerVault)
    await _cleanupOldBackups(session, vaultId);

    return backup;
  }

  /// List all backups for a vault.
  Future<List<CloudBackup>> listBackups(
    Session session, {
    required String vaultId,
    required String deviceId,
  }) async {
    // Validate device
    final device = await Device.db.findFirstRow(
      session,
      where: (t) =>
        t.vaultId.equals(vaultId) &
        t.deviceId.equals(deviceId) &
        t.isAuthorized.equals(true),
    );

    if (device == null) {
      throw AuthException(
        code: 'DEVICE_NOT_AUTHORIZED',
        message: 'Device is not authorized for this vault',
      );
    }

    // Return backups without the encrypted data (for listing)
    final backups = await CloudBackup.db.find(
      session,
      where: (t) => t.vaultId.equals(vaultId),
      orderBy: (t) => t.createdAt,
      orderDescending: true,
    );

    // Clear the encrypted data for the list response
    return backups.map((b) => b.copyWith(
      encryptedData: ByteData(0), // Empty placeholder
    )).toList();
  }

  /// Get a specific backup.
  Future<CloudBackup?> getBackup(
    Session session, {
    required String vaultId,
    required String deviceId,
    required String backupId,
  }) async {
    // Validate device
    final device = await Device.db.findFirstRow(
      session,
      where: (t) =>
        t.vaultId.equals(vaultId) &
        t.deviceId.equals(deviceId) &
        t.isAuthorized.equals(true),
    );

    if (device == null) {
      throw AuthException(
        code: 'DEVICE_NOT_AUTHORIZED',
        message: 'Device is not authorized for this vault',
      );
    }

    return await CloudBackup.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId) & t.backupId.equals(backupId),
    );
  }

  /// Download backup data (returns just the encrypted data).
  Future<ByteData?> downloadBackup(
    Session session, {
    required String vaultId,
    required String deviceId,
    required String backupId,
  }) async {
    final backup = await getBackup(
      session,
      vaultId: vaultId,
      deviceId: deviceId,
      backupId: backupId,
    );

    return backup?.encryptedData;
  }

  /// Delete a specific backup.
  Future<bool> deleteBackup(
    Session session, {
    required String vaultId,
    required String deviceId,
    required String backupId,
  }) async {
    // Validate device
    final device = await Device.db.findFirstRow(
      session,
      where: (t) =>
        t.vaultId.equals(vaultId) &
        t.deviceId.equals(deviceId) &
        t.isAuthorized.equals(true),
    );

    if (device == null) {
      throw AuthException(
        code: 'DEVICE_NOT_AUTHORIZED',
        message: 'Device is not authorized for this vault',
      );
    }

    final backup = await CloudBackup.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId) & t.backupId.equals(backupId),
    );

    if (backup == null) {
      return false;
    }

    await CloudBackup.db.deleteRow(session, backup);
    return true;
  }

  /// Get backup count and total size for a vault.
  Future<Map<String, dynamic>> getBackupStats(
    Session session, {
    required String vaultId,
    required String deviceId,
  }) async {
    // Validate device
    final device = await Device.db.findFirstRow(
      session,
      where: (t) =>
        t.vaultId.equals(vaultId) &
        t.deviceId.equals(deviceId) &
        t.isAuthorized.equals(true),
    );

    if (device == null) {
      throw AuthException(
        code: 'DEVICE_NOT_AUTHORIZED',
        message: 'Device is not authorized for this vault',
      );
    }

    final backups = await CloudBackup.db.find(
      session,
      where: (t) => t.vaultId.equals(vaultId),
    );

    final totalSize = backups.fold<int>(0, (sum, b) => sum + b.sizeBytes);

    return {
      'count': backups.length,
      'totalSizeBytes': totalSize,
      'maxBackups': maxBackupsPerVault,
    };
  }

  /// Cleanup old backups, keeping only the most recent ones.
  Future<void> _cleanupOldBackups(Session session, String vaultId) async {
    final backups = await CloudBackup.db.find(
      session,
      where: (t) => t.vaultId.equals(vaultId),
      orderBy: (t) => t.createdAt,
      orderDescending: true,
    );

    if (backups.length > maxBackupsPerVault) {
      // Delete oldest backups
      final toDelete = backups.sublist(maxBackupsPerVault);
      for (final backup in toDelete) {
        await CloudBackup.db.deleteRow(session, backup);
      }
    }
  }
}
