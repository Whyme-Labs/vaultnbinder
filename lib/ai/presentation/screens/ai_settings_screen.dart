import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/ai_entities.dart';
import '../providers/ai_providers.dart';

/// Screen for managing AI model settings.
class AISettingsScreen extends ConsumerStatefulWidget {
  const AISettingsScreen({super.key});

  @override
  ConsumerState<AISettingsScreen> createState() => _AISettingsScreenState();
}

class _AISettingsScreenState extends ConsumerState<AISettingsScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize AI service on screen load
    Future.microtask(() {
      ref.read(aIModelNotifierProvider.notifier).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final modelState = ref.watch(aIModelNotifierProvider);
    final availableModels = ref.watch(availableModelsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Assistant'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status card
          _buildStatusCard(context, modelState),
          const SizedBox(height: 24),

          // Model info
          Text(
            'About the AI Model',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.security,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '100% Private & On-Device',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'The AI model runs entirely on your device. Your data never leaves your phone and is never sent to any server.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Smart Filing Suggestions',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'The AI analyzes your notes and suggests how to organize them into records, saving you time on manual filing.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Available models
          Text(
            'Available Models',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          ...availableModels.map((model) => _buildModelCard(
                context,
                model,
                modelState,
              )),
          const SizedBox(height: 24),

          // Danger zone
          if (modelState.status.isAvailable) ...[
            Text(
              'Danger Zone',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.error,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              color: colorScheme.errorContainer.withAlpha(30),
              child: ListTile(
                leading: Icon(
                  Icons.delete_forever,
                  color: colorScheme.error,
                ),
                title: const Text('Delete Model'),
                subtitle: const Text('Free up storage space'),
                trailing: TextButton(
                  onPressed: () => _confirmDeleteModel(context),
                  child: Text(
                    'Delete',
                    style: TextStyle(color: colorScheme.error),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, AIModelState state) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Color statusColor;
    IconData statusIcon;

    switch (state.status) {
      case AIModelStatus.ready:
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
      case AIModelStatus.downloading:
      case AIModelStatus.installing:
      case AIModelStatus.loading:
        statusColor = Colors.orange;
        statusIcon = Icons.hourglass_empty;
      case AIModelStatus.error:
        statusColor = colorScheme.error;
        statusIcon = Icons.error;
      case AIModelStatus.downloaded:
        statusColor = Colors.blue;
        statusIcon = Icons.download_done;
      case AIModelStatus.notDownloaded:
        statusColor = colorScheme.onSurfaceVariant;
        statusIcon = Icons.cloud_download;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    statusIcon,
                    color: statusColor,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Status',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        state.status.displayName,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (state.status == AIModelStatus.downloading ||
                state.status == AIModelStatus.installing) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: state.downloadProgress > 0 ? state.downloadProgress : null,
                backgroundColor: colorScheme.surfaceContainerHighest,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    state.status == AIModelStatus.installing
                        ? '${(state.downloadProgress * 100).toStringAsFixed(0)}% installing...'
                        : '${state.downloadedSizeString} / ${state.totalSizeString}',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (state.downloadSpeedString.isNotEmpty)
                    Text(
                      state.downloadSpeedString,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ],
            if (state.errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning,
                      color: colorScheme.error,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.errorMessage!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildModelCard(
    BuildContext context,
    AIModelConfig model,
    AIModelState state,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDefault = model.id == AIModels.defaultModel.id;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            model.name,
                            style: theme.textTheme.titleMedium,
                          ),
                          if (isDefault) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Recommended',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        model.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.storage,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  model.sizeString,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                _buildModelAction(context, model, state),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModelAction(
    BuildContext context,
    AIModelConfig model,
    AIModelState state,
  ) {
    final isCurrentModel = model.id == AIModels.defaultModel.id;

    if (!isCurrentModel) {
      return const SizedBox.shrink();
    }

    switch (state.status) {
      case AIModelStatus.notDownloaded:
        return FilledButton.icon(
          onPressed: _installModel,
          icon: const Icon(Icons.install_desktop, size: 18),
          label: const Text('Install'),
        );
      case AIModelStatus.downloading:
      case AIModelStatus.installing:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Text('${(state.downloadProgress * 100).toInt()}%'),
          ],
        );
      case AIModelStatus.downloaded:
        return FilledButton.icon(
          onPressed: _loadModel,
          icon: const Icon(Icons.play_arrow, size: 18),
          label: const Text('Load'),
        );
      case AIModelStatus.loading:
        return const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case AIModelStatus.ready:
        return Chip(
          avatar: const Icon(Icons.check, size: 16),
          label: const Text('Active'),
          backgroundColor: Colors.green.withAlpha(30),
        );
      case AIModelStatus.error:
        return FilledButton.icon(
          onPressed: _installModel,
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Retry'),
        );
    }
  }

  Future<void> _installModel() async {
    try {
      await ref.read(aIModelNotifierProvider.notifier).installModel();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Install failed: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _loadModel() async {
    try {
      await ref.read(aIModelNotifierProvider.notifier).loadModel();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load model: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _confirmDeleteModel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete AI Model?'),
        content: const Text(
          'This will delete the downloaded model and free up storage space. '
          'You can download it again at any time.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(aIModelNotifierProvider.notifier).deleteModel();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Model deleted')),
        );
      }
    }
  }
}
