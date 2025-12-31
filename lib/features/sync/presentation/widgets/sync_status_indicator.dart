import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/sync_manager.dart';
import '../providers/sync_providers.dart';

/// A compact sync status indicator for the app bar.
///
/// Shows:
/// - Cloud icon with sync status
/// - Pending changes count badge
/// - Tap to trigger manual sync
class SyncStatusIndicator extends ConsumerWidget {
  const SyncStatusIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncManagerNotifierProvider);
    final theme = Theme.of(context);

    return IconButton(
      onPressed: syncState.isSyncing
          ? null
          : () => _triggerSync(context, ref),
      tooltip: _getTooltip(syncState),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          _buildIcon(syncState, theme),
          if (syncState.pendingChanges > 0)
            Positioned(
              right: -6,
              top: -6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                child: Text(
                  syncState.pendingChanges > 99
                      ? '99+'
                      : syncState.pendingChanges.toString(),
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildIcon(SyncManagerState state, ThemeData theme) {
    switch (state.status) {
      case SyncManagerStatus.idle:
        return Icon(
          Icons.cloud_off_outlined,
          color: theme.colorScheme.onSurfaceVariant,
        );

      case SyncManagerStatus.initializing:
      case SyncManagerStatus.authenticating:
        return SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: theme.colorScheme.primary,
          ),
        );

      case SyncManagerStatus.syncing:
        return SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: theme.colorScheme.primary,
          ),
        );

      case SyncManagerStatus.ready:
        if (state.isAuthenticated) {
          return Icon(
            Icons.cloud_done_outlined,
            color: theme.colorScheme.primary,
          );
        } else {
          return Icon(
            Icons.cloud_outlined,
            color: theme.colorScheme.onSurfaceVariant,
          );
        }

      case SyncManagerStatus.error:
        return Icon(
          Icons.cloud_off,
          color: theme.colorScheme.error,
        );
    }
  }

  String _getTooltip(SyncManagerState state) {
    switch (state.status) {
      case SyncManagerStatus.idle:
        return 'Sync not initialized';
      case SyncManagerStatus.initializing:
        return 'Initializing sync...';
      case SyncManagerStatus.authenticating:
        return 'Authenticating...';
      case SyncManagerStatus.syncing:
        return 'Syncing...';
      case SyncManagerStatus.ready:
        if (state.pendingChanges > 0) {
          return '${state.pendingChanges} pending changes - tap to sync';
        }
        return state.isAuthenticated ? 'Synced' : 'Offline mode';
      case SyncManagerStatus.error:
        return 'Sync error: ${state.errorMessage ?? "Unknown error"}';
    }
  }

  Future<void> _triggerSync(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(syncManagerNotifierProvider.notifier);
    final result = await notifier.sync();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.success
                ? 'Sync complete (${result.pushedCount} pushed, ${result.pulledCount} pulled)'
                : 'Sync failed: ${result.errorMessage ?? "Unknown error"}',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}

/// A more detailed sync status panel for settings.
class SyncStatusPanel extends ConsumerWidget {
  const SyncStatusPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncManagerNotifierProvider);
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildStatusIcon(syncState, theme),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getStatusTitle(syncState),
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        _getStatusSubtitle(syncState),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (syncState.status == SyncManagerStatus.ready)
                  FilledButton.tonal(
                    onPressed: syncState.isSyncing
                        ? null
                        : () => ref
                            .read(syncManagerNotifierProvider.notifier)
                            .sync(),
                    child: const Text('Sync Now'),
                  ),
              ],
            ),
            if (syncState.pendingChanges > 0 ||
                syncState.conflictCount > 0) ...[
              const Divider(height: 24),
              Row(
                children: [
                  if (syncState.pendingChanges > 0) ...[
                    Icon(
                      Icons.upload_outlined,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${syncState.pendingChanges} pending',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(width: 16),
                  ],
                  if (syncState.conflictCount > 0) ...[
                    Icon(
                      Icons.warning_outlined,
                      size: 16,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${syncState.conflictCount} conflicts',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon(SyncManagerState state, ThemeData theme) {
    IconData icon;
    Color color;

    switch (state.status) {
      case SyncManagerStatus.idle:
        icon = Icons.cloud_off_outlined;
        color = theme.colorScheme.onSurfaceVariant;
        break;
      case SyncManagerStatus.initializing:
      case SyncManagerStatus.authenticating:
      case SyncManagerStatus.syncing:
        return SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            color: theme.colorScheme.primary,
          ),
        );
      case SyncManagerStatus.ready:
        icon = state.isAuthenticated
            ? Icons.cloud_done_outlined
            : Icons.cloud_outlined;
        color = state.isAuthenticated
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurfaceVariant;
        break;
      case SyncManagerStatus.error:
        icon = Icons.cloud_off;
        color = theme.colorScheme.error;
        break;
    }

    return Icon(icon, size: 32, color: color);
  }

  String _getStatusTitle(SyncManagerState state) {
    switch (state.status) {
      case SyncManagerStatus.idle:
        return 'Sync Not Initialized';
      case SyncManagerStatus.initializing:
        return 'Initializing...';
      case SyncManagerStatus.authenticating:
        return 'Authenticating...';
      case SyncManagerStatus.syncing:
        return 'Syncing...';
      case SyncManagerStatus.ready:
        return state.isAuthenticated ? 'Connected' : 'Offline Mode';
      case SyncManagerStatus.error:
        return 'Sync Error';
    }
  }

  String _getStatusSubtitle(SyncManagerState state) {
    switch (state.status) {
      case SyncManagerStatus.idle:
        return 'Unlock vault to enable sync';
      case SyncManagerStatus.initializing:
        return 'Setting up sync...';
      case SyncManagerStatus.authenticating:
        return 'Verifying identity...';
      case SyncManagerStatus.syncing:
        final progress = state.syncState.progress;
        if (progress > 0) {
          return '${(progress * 100).toInt()}% - ${state.syncState.currentOperation ?? ""}';
        }
        return state.syncState.currentOperation ?? 'Syncing...';
      case SyncManagerStatus.ready:
        if (state.syncState.lastSyncAt != null) {
          return 'Last synced: ${_formatTime(state.syncState.lastSyncAt!)}';
        }
        return state.isAuthenticated ? 'Ready to sync' : 'Working offline';
      case SyncManagerStatus.error:
        return state.errorMessage ?? 'An error occurred';
    }
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
