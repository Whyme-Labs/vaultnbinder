import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/usage_service.dart';

/// Endpoint for sync operations.
///
/// This is a zero-knowledge sync - the server never sees plaintext.
/// All data is encrypted client-side before being sent.
class SyncEndpoint extends Endpoint {
  /// Maximum number of blobs to return in a single sync request.
  static const int maxBlobsPerRequest = 100;

  /// Get changes since last sync (delta sync).
  ///
  /// Returns all CipherBlobs that have been modified since [lastSyncAt].
  /// If [lastSyncAt] is null, returns all blobs (initial sync).
  Future<SyncResponse> getChanges(
    Session session, {
    required String vaultId,
    required String deviceId,
    DateTime? lastSyncAt,
    List<String>? objectTypes,
    int? limit,
  }) async {
    // Validate device is authorized for this vault
    final device = await _validateDevice(session, vaultId, deviceId);
    if (device == null) {
      throw AuthException(
        code: 'DEVICE_NOT_AUTHORIZED',
        message: 'Device is not authorized for this vault',
      );
    }

    // Track last active for analytics
    await UsageService.updateLastActive(session, vaultId);

    final effectiveLimit = limit ?? maxBlobsPerRequest;
    final now = DateTime.now().toUtc();

    // Build query for changed blobs
    var query = CipherBlob.db.find(
      session,
      where: (t) {
        var condition = t.vaultId.equals(vaultId);

        if (lastSyncAt != null) {
          condition = condition & (t.lastModified > lastSyncAt);
        }

        if (objectTypes != null && objectTypes.isNotEmpty) {
          condition = condition & t.objectType.inSet(objectTypes.toSet());
        }

        return condition;
      },
      orderBy: (t) => t.lastModified,
      limit: effectiveLimit + 1, // Fetch one extra to check if there's more
    );

    final blobs = await query;

    // Check if there are more results
    final hasMore = blobs.length > effectiveLimit;
    final resultBlobs = hasMore ? blobs.sublist(0, effectiveLimit) : blobs;

    // Update sync checkpoint
    await _updateCheckpoint(session, vaultId, deviceId, now, resultBlobs.length);

    return SyncResponse(
      success: true,
      changedBlobs: resultBlobs,
      conflictIds: [],
      newCheckpoint: now,
      serverTime: now,
      totalChanges: resultBlobs.length,
      hasMore: hasMore,
    );
  }

  /// Push changes to server.
  ///
  /// Accepts a list of CipherBlobs to store/update on the server.
  /// Returns sync result with conflict information.
  ///
  /// Enforces storage limits based on account tier.
  Future<SyncResult> pushChanges(
    Session session, {
    required String vaultId,
    required String deviceId,
    required List<CipherBlob> blobs,
  }) async {
    // Validate device is authorized
    final device = await _validateDevice(session, vaultId, deviceId);
    if (device == null) {
      throw AuthException(
        code: 'DEVICE_NOT_AUTHORIZED',
        message: 'Device is not authorized for this vault',
      );
    }

    // Filter to only new/updated blobs (not deletes) for limit check
    final nonDeleteBlobs = blobs.where((b) => !b.isDeleted).toList();

    // Check usage limits before accepting blobs
    if (nonDeleteBlobs.isNotEmpty) {
      final limitCheck = await UsageService.checkCanPushBlobs(
        session,
        vaultId,
        nonDeleteBlobs,
      );

      if (!limitCheck.allowed) {
        throw UsageLimitException(
          code: limitCheck.errorCode ?? 'LIMIT_EXCEEDED',
          message: limitCheck.errorMessage ?? 'Usage limit exceeded',
          currentUsage: limitCheck.currentUsage,
          limit: limitCheck.limit,
          tier: limitCheck.tier,
          upgradeRequired: limitCheck.upgradeRequired,
        );
      }
    }

    final now = DateTime.now().toUtc();
    final conflictIds = <String>[];
    var pushedCount = 0;
    var bytesAdded = 0;
    var blobsAdded = 0;
    var blobsRemoved = 0;

    for (final blob in blobs) {
      // Ensure blob belongs to this vault
      if (blob.vaultId != vaultId) {
        continue;
      }

      // Check for existing blob
      final existing = await CipherBlob.db.findFirstRow(
        session,
        where: (t) => t.vaultId.equals(vaultId) & t.objectId.equals(blob.objectId),
      );

      if (existing != null) {
        // Check for conflict (version mismatch)
        if (existing.version >= blob.version &&
            existing.lastModifiedBy != deviceId) {
          conflictIds.add(blob.objectId);
          continue;
        }

        // Calculate size difference
        final oldSize = existing.ciphertext.lengthInBytes +
            existing.encryptedDek.lengthInBytes;
        final newSize =
            blob.ciphertext.lengthInBytes + blob.encryptedDek.lengthInBytes;
        bytesAdded += newSize - oldSize;

        // Track deletion
        if (blob.isDeleted && !existing.isDeleted) {
          blobsRemoved++;
        } else if (!blob.isDeleted && existing.isDeleted) {
          blobsAdded++;
        }

        // Update existing blob
        final updated = existing.copyWith(
          ciphertext: blob.ciphertext,
          encryptedDek: blob.encryptedDek,
          version: blob.version,
          lastModified: now,
          lastModifiedBy: deviceId,
          isDeleted: blob.isDeleted,
        );
        await CipherBlob.db.updateRow(session, updated);
      } else {
        // New blob
        bytesAdded +=
            blob.ciphertext.lengthInBytes + blob.encryptedDek.lengthInBytes;
        if (!blob.isDeleted) {
          blobsAdded++;
        }

        // Insert new blob
        final newBlob = blob.copyWith(
          lastModified: now,
          lastModifiedBy: deviceId,
        );
        await CipherBlob.db.insertRow(session, newBlob);
      }
      pushedCount++;
    }

    // Update usage tracking
    await UsageService.updateUsage(
      session,
      vaultId,
      bytesAdded: bytesAdded,
      blobsAdded: blobsAdded,
      blobsRemoved: blobsRemoved,
    );

    // Update checkpoint
    await _updateCheckpoint(session, vaultId, deviceId, now, pushedCount);

    return SyncResult(
      success: conflictIds.isEmpty,
      pulledCount: 0,
      pushedCount: pushedCount,
      conflictIds: conflictIds,
      newCheckpoint: now,
      serverTime: now,
    );
  }

  /// Get specific blobs by their object IDs.
  Future<List<CipherBlob>> getBlobs(
    Session session, {
    required String vaultId,
    required String deviceId,
    required List<String> objectIds,
  }) async {
    // Validate device
    final device = await _validateDevice(session, vaultId, deviceId);
    if (device == null) {
      throw AuthException(
        code: 'DEVICE_NOT_AUTHORIZED',
        message: 'Device is not authorized for this vault',
      );
    }

    if (objectIds.isEmpty) {
      return [];
    }

    return await CipherBlob.db.find(
      session,
      where: (t) => t.vaultId.equals(vaultId) & t.objectId.inSet(objectIds.toSet()),
    );
  }

  /// Delete blobs (soft delete).
  Future<int> deleteBlobs(
    Session session, {
    required String vaultId,
    required String deviceId,
    required List<String> objectIds,
  }) async {
    // Validate device
    final device = await _validateDevice(session, vaultId, deviceId);
    if (device == null) {
      throw AuthException(
        code: 'DEVICE_NOT_AUTHORIZED',
        message: 'Device is not authorized for this vault',
      );
    }

    if (objectIds.isEmpty) {
      return 0;
    }

    final now = DateTime.now().toUtc();
    var deletedCount = 0;

    for (final objectId in objectIds) {
      final blob = await CipherBlob.db.findFirstRow(
        session,
        where: (t) => t.vaultId.equals(vaultId) & t.objectId.equals(objectId),
      );

      if (blob != null) {
        final updated = blob.copyWith(
          isDeleted: true,
          lastModified: now,
          lastModifiedBy: deviceId,
          version: blob.version + 1,
        );
        await CipherBlob.db.updateRow(session, updated);
        deletedCount++;
      }
    }

    return deletedCount;
  }

  /// Validate that a device is authorized for the vault.
  Future<Device?> _validateDevice(
    Session session,
    String vaultId,
    String deviceId,
  ) async {
    final device = await Device.db.findFirstRow(
      session,
      where: (t) =>
        t.vaultId.equals(vaultId) &
        t.deviceId.equals(deviceId) &
        t.isAuthorized.equals(true),
    );
    return device;
  }

  /// Update sync checkpoint for a device.
  Future<void> _updateCheckpoint(
    Session session,
    String vaultId,
    String deviceId,
    DateTime syncTime,
    int syncCount,
  ) async {
    final existing = await SyncCheckpoint.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId) & t.deviceId.equals(deviceId),
    );

    if (existing != null) {
      final updated = existing.copyWith(
        lastSyncAt: syncTime,
        lastSyncCount: syncCount,
      );
      await SyncCheckpoint.db.updateRow(session, updated);
    } else {
      await SyncCheckpoint.db.insertRow(
        session,
        SyncCheckpoint(
          vaultId: vaultId,
          deviceId: deviceId,
          lastSyncAt: syncTime,
          lastSyncCount: syncCount,
        ),
      );
    }

    // Also update device's lastSyncAt
    final device = await Device.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId) & t.deviceId.equals(deviceId),
    );
    if (device != null) {
      await Device.db.updateRow(
        session,
        device.copyWith(lastSyncAt: syncTime),
      );
    }
  }
}
