import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Service for tracking vault usage and enforcing limits.
class UsageService {
  /// Default limits for free tier.
  static const int freeMaxStorageBytes = 100 * 1024 * 1024; // 100 MB
  static const int freeMaxDevices = 2;
  static const int freeMaxBlobsPerDay = 100;

  /// Limits for pro tier.
  static const int proMaxStorageBytes = 5 * 1024 * 1024 * 1024; // 5 GB
  static const int proMaxDevices = 10;
  static const int proMaxBlobsPerDay = 1000;

  /// Limits for team tier.
  static const int teamMaxStorageBytes = 50 * 1024 * 1024 * 1024; // 50 GB
  static const int teamMaxDevices = 50;
  static const int teamMaxBlobsPerDay = 10000;

  /// Get or create a VaultAccount for a vault.
  static Future<VaultAccount> getOrCreateAccount(
    Session session,
    String vaultId,
  ) async {
    var account = await VaultAccount.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId),
    );

    if (account == null) {
      final now = DateTime.now().toUtc();
      account = VaultAccount(
        vaultId: vaultId,
        tier: 'free',
        storageUsedBytes: 0,
        blobCount: 0,
        deviceCount: 0,
        maxStorageBytes: freeMaxStorageBytes,
        maxDevices: freeMaxDevices,
        maxBlobsPerDay: freeMaxBlobsPerDay,
        createdAt: now,
        lastActiveAt: now,
      );
      account = await VaultAccount.db.insertRow(session, account);
    }

    return account;
  }

  /// Check if the vault can accept new blobs.
  ///
  /// Returns null if allowed, or an error message if limit exceeded.
  static Future<UsageLimitResult> checkCanPushBlobs(
    Session session,
    String vaultId,
    List<CipherBlob> blobs,
  ) async {
    final account = await getOrCreateAccount(session, vaultId);

    // Calculate total size of new blobs
    int newBytesSize = 0;
    int newBlobCount = 0;

    for (final blob in blobs) {
      final blobSize = _calculateBlobSize(blob);
      newBytesSize += blobSize;
      newBlobCount++;
    }

    // Check storage limit
    final projectedStorage = account.storageUsedBytes + newBytesSize;
    if (projectedStorage > account.maxStorageBytes) {
      return UsageLimitResult(
        allowed: false,
        errorCode: 'STORAGE_LIMIT_EXCEEDED',
        errorMessage: 'Storage limit exceeded. '
            'Used: ${_formatBytes(account.storageUsedBytes)}, '
            'Limit: ${_formatBytes(account.maxStorageBytes)}, '
            'Requested: ${_formatBytes(newBytesSize)}',
        currentUsage: account.storageUsedBytes,
        limit: account.maxStorageBytes,
        tier: account.tier,
        upgradeRequired: true,
      );
    }

    // Check daily blob limit (rate limiting)
    final today = DateTime.now().toUtc();
    final startOfDay = DateTime.utc(today.year, today.month, today.day);

    final blobsToday = await CipherBlob.db.count(
      session,
      where: (t) =>
          t.vaultId.equals(vaultId) &
          (t.lastModified >= startOfDay),
    );

    if (blobsToday + newBlobCount > account.maxBlobsPerDay) {
      return UsageLimitResult(
        allowed: false,
        errorCode: 'RATE_LIMIT_EXCEEDED',
        errorMessage: 'Daily sync limit exceeded. '
            'Used: $blobsToday, Limit: ${account.maxBlobsPerDay}',
        currentUsage: blobsToday,
        limit: account.maxBlobsPerDay,
        tier: account.tier,
        upgradeRequired: true,
      );
    }

    return UsageLimitResult(
      allowed: true,
      currentUsage: account.storageUsedBytes,
      limit: account.maxStorageBytes,
      tier: account.tier,
    );
  }

  /// Update usage after blobs are pushed.
  static Future<VaultAccount> updateUsage(
    Session session,
    String vaultId, {
    required int bytesAdded,
    required int blobsAdded,
    required int blobsRemoved,
  }) async {
    final account = await getOrCreateAccount(session, vaultId);
    final now = DateTime.now().toUtc();

    // Calculate new totals
    final newStorageUsed = (account.storageUsedBytes + bytesAdded)
        .clamp(0, account.maxStorageBytes * 2); // Allow some buffer
    final newBlobCount = (account.blobCount + blobsAdded - blobsRemoved)
        .clamp(0, 1000000); // Reasonable max

    final updated = account.copyWith(
      storageUsedBytes: newStorageUsed,
      blobCount: newBlobCount,
      lastActiveAt: now,
    );

    return await VaultAccount.db.updateRow(session, updated);
  }

  /// Update last active timestamp.
  static Future<void> updateLastActive(
    Session session,
    String vaultId,
  ) async {
    final account = await VaultAccount.db.findFirstRow(
      session,
      where: (t) => t.vaultId.equals(vaultId),
    );

    if (account != null) {
      await VaultAccount.db.updateRow(
        session,
        account.copyWith(lastActiveAt: DateTime.now().toUtc()),
      );
    }
  }

  /// Increment device count.
  static Future<UsageLimitResult> checkCanAddDevice(
    Session session,
    String vaultId,
  ) async {
    final account = await getOrCreateAccount(session, vaultId);

    if (account.deviceCount >= account.maxDevices) {
      return UsageLimitResult(
        allowed: false,
        errorCode: 'DEVICE_LIMIT_EXCEEDED',
        errorMessage: 'Maximum devices reached. '
            'Current: ${account.deviceCount}, Limit: ${account.maxDevices}',
        currentUsage: account.deviceCount,
        limit: account.maxDevices,
        tier: account.tier,
        upgradeRequired: true,
      );
    }

    return UsageLimitResult(
      allowed: true,
      currentUsage: account.deviceCount,
      limit: account.maxDevices,
      tier: account.tier,
    );
  }

  /// Update device count.
  static Future<void> updateDeviceCount(
    Session session,
    String vaultId,
    int delta,
  ) async {
    final account = await getOrCreateAccount(session, vaultId);

    final newCount = (account.deviceCount + delta).clamp(0, 1000);

    await VaultAccount.db.updateRow(
      session,
      account.copyWith(deviceCount: newCount),
    );
  }

  /// Get account status for display.
  static Future<Map<String, dynamic>> getAccountStatus(
    Session session,
    String vaultId,
  ) async {
    final account = await getOrCreateAccount(session, vaultId);

    return {
      'tier': account.tier,
      'storageUsed': account.storageUsedBytes,
      'storageLimit': account.maxStorageBytes,
      'storagePercentUsed':
          (account.storageUsedBytes / account.maxStorageBytes * 100).round(),
      'blobCount': account.blobCount,
      'deviceCount': account.deviceCount,
      'deviceLimit': account.maxDevices,
      'blobsPerDayLimit': account.maxBlobsPerDay,
      'lastActiveAt': account.lastActiveAt.toIso8601String(),
      'createdAt': account.createdAt.toIso8601String(),
      'subscriptionExpiresAt': account.subscriptionExpiresAt?.toIso8601String(),
    };
  }

  /// Recalculate storage usage from actual blobs.
  /// Useful for fixing discrepancies.
  static Future<VaultAccount> recalculateUsage(
    Session session,
    String vaultId,
  ) async {
    final account = await getOrCreateAccount(session, vaultId);

    // Count all non-deleted blobs
    final blobs = await CipherBlob.db.find(
      session,
      where: (t) =>
          t.vaultId.equals(vaultId) &
          t.isDeleted.equals(false),
    );

    int totalBytes = 0;
    for (final blob in blobs) {
      totalBytes += _calculateBlobSize(blob);
    }

    final updated = account.copyWith(
      storageUsedBytes: totalBytes,
      blobCount: blobs.length,
    );

    return await VaultAccount.db.updateRow(session, updated);
  }

  /// Calculate the size of a blob in bytes.
  static int _calculateBlobSize(CipherBlob blob) {
    // Size = ciphertext + encrypted DEK + metadata overhead
    final ciphertextSize = blob.ciphertext.lengthInBytes;
    final dekSize = blob.encryptedDek.lengthInBytes;
    const metadataOverhead = 500; // Approximate overhead for IDs, timestamps, etc.

    return ciphertextSize + dekSize + metadataOverhead;
  }

  /// Format bytes as human-readable string.
  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}

/// Result of a usage limit check.
class UsageLimitResult {
  final bool allowed;
  final String? errorCode;
  final String? errorMessage;
  final int currentUsage;
  final int limit;
  final String tier;
  final bool upgradeRequired;

  const UsageLimitResult({
    required this.allowed,
    this.errorCode,
    this.errorMessage,
    required this.currentUsage,
    required this.limit,
    required this.tier,
    this.upgradeRequired = false,
  });
}
