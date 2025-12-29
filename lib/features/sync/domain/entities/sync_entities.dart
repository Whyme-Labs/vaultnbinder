import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_entities.freezed.dart';
part 'sync_entities.g.dart';

/// Status of the sync system.
enum SyncStatus {
  /// Not connected to server.
  offline,

  /// Connected but idle.
  idle,

  /// Currently syncing.
  syncing,

  /// Sync completed successfully.
  completed,

  /// Sync failed with error.
  error,
}

/// Current state of sync operations.
@freezed
sealed class SyncState with _$SyncState {
  const factory SyncState({
    required SyncStatus status,
    @Default(false) bool isConnected,
    DateTime? lastSyncAt,
    @Default(0) int pendingChanges,
    @Default(0) int conflictCount,
    String? errorMessage,
    @Default(0.0) double progress,
    String? currentOperation,
  }) = _SyncState;

  factory SyncState.fromJson(Map<String, dynamic> json) =>
      _$SyncStateFromJson(json);
}

/// Configuration for sync behavior.
@freezed
sealed class SyncConfig with _$SyncConfig {
  const factory SyncConfig({
    /// Server URL.
    required String serverUrl,

    /// Whether to sync automatically.
    @Default(true) bool autoSync,

    /// Interval for automatic sync (in minutes).
    @Default(5) int syncIntervalMinutes,

    /// Whether to sync over mobile data.
    @Default(true) bool syncOnMobileData,

    /// Whether to sync in background.
    @Default(true) bool backgroundSync,

    /// Maximum retry attempts for failed syncs.
    @Default(3) int maxRetryAttempts,
  }) = _SyncConfig;

  factory SyncConfig.fromJson(Map<String, dynamic> json) =>
      _$SyncConfigFromJson(json);
}

/// Types of syncable objects.
enum SyncObjectType {
  card,
  record,
  lifeLogEntry,
  attachment,
  link,
}

/// A pending change in the offline queue.
@freezed
sealed class PendingChange with _$PendingChange {
  const factory PendingChange({
    required String id,
    required String objectId,
    required SyncObjectType objectType,
    required ChangeOperation operation,
    required DateTime createdAt,
    @Default(0) int retryCount,
    DateTime? lastAttemptAt,
    String? errorMessage,
  }) = _PendingChange;

  factory PendingChange.fromJson(Map<String, dynamic> json) =>
      _$PendingChangeFromJson(json);
}

/// Type of change operation.
enum ChangeOperation {
  create,
  update,
  delete,
}

/// A sync conflict that needs resolution.
@freezed
sealed class SyncConflict with _$SyncConflict {
  const factory SyncConflict({
    required String id,
    required String objectId,
    required SyncObjectType objectType,
    required DateTime localModifiedAt,
    required DateTime serverModifiedAt,
    required String localDeviceId,
    required String serverDeviceId,
    @Default(ConflictResolution.pending) ConflictResolution resolution,
  }) = _SyncConflict;

  factory SyncConflict.fromJson(Map<String, dynamic> json) =>
      _$SyncConflictFromJson(json);
}

/// How to resolve a conflict.
enum ConflictResolution {
  /// Not yet resolved.
  pending,

  /// Keep local version.
  keepLocal,

  /// Keep server version.
  keepServer,

  /// Keep both (duplicate).
  keepBoth,

  /// Merge changes.
  merge,
}

/// Result of a sync operation.
@freezed
sealed class SyncOperationResult with _$SyncOperationResult {
  const factory SyncOperationResult({
    required bool success,
    @Default(0) int pushedCount,
    @Default(0) int pulledCount,
    @Default([]) List<String> conflictIds,
    DateTime? completedAt,
    String? errorMessage,
  }) = _SyncOperationResult;

  factory SyncOperationResult.fromJson(Map<String, dynamic> json) =>
      _$SyncOperationResultFromJson(json);
}

/// Device information for sync.
@freezed
sealed class SyncDeviceInfo with _$SyncDeviceInfo {
  const factory SyncDeviceInfo({
    required String deviceId,
    required String deviceName,
    required String platform,
    String? pushToken,
  }) = _SyncDeviceInfo;

  factory SyncDeviceInfo.fromJson(Map<String, dynamic> json) =>
      _$SyncDeviceInfoFromJson(json);
}
