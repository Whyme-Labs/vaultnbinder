import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/entities/export_entities.dart';
import '../providers/export_providers.dart';

/// Screen for exporting data.
class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  ExportType _selectedType = ExportType.emergencyPdf;
  final Set<ExportCategory> _selectedCategories = {
    ExportCategory.contacts,
    ExportCategory.medical,
    ExportCategory.financial,
    ExportCategory.documents,
  };
  bool _redactSensitive = true;
  final _passwordController = TextEditingController();
  bool _useCustomPassword = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exportState = ref.watch(exportNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Export'),
      ),
      body: exportState.map(
        idle: (_) => _buildExportOptions(context),
        preparing: (_) => _buildProgress(context, 0, 'Preparing...'),
        exporting: (state) => _buildProgress(context, state.progress, state.currentItem),
        completed: (state) => _buildCompleted(context, state.filePath, state.fileSize),
        error: (state) => _buildError(context, state.message),
      ),
    );
  }

  Widget _buildExportOptions(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Export type selection
        Text(
          'Export Type',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ...ExportType.values.map((type) => _buildExportTypeCard(context, type)),

        const SizedBox(height: 24),

        // Options based on export type
        if (_selectedType == ExportType.emergencyPdf) ...[
          Text(
            'Include Categories',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ExportCategory.values.map((category) {
              final isSelected = _selectedCategories.contains(category);
              return FilterChip(
                label: Text(category.displayName),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedCategories.add(category);
                    } else {
                      _selectedCategories.remove(category);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Redact Sensitive Information'),
            subtitle: const Text('Hide passwords, account numbers, etc.'),
            value: _redactSensitive,
            onChanged: (value) => setState(() => _redactSensitive = value),
          ),
        ],

        if (_selectedType == ExportType.encryptedBackup) ...[
          Text(
            'Encryption Options',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    title: const Text('Use Custom Password'),
                    subtitle: const Text(
                      'Set a different password for this backup',
                    ),
                    value: _useCustomPassword,
                    onChanged: (value) => setState(() => _useCustomPassword = value),
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (_useCustomPassword) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Backup Password',
                        hintText: 'Enter a strong password',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Remember this password! You will need it to restore.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],

        if (_selectedType == ExportType.plainText) ...[
          Card(
            color: colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(
                    Icons.warning,
                    color: colorScheme.error,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Warning: Plain Text Export',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'This will export all your data including passwords and sensitive information in plain text. '
                    'Only use this if you understand the security implications.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],

        const SizedBox(height: 32),

        // Export button
        FilledButton.icon(
          onPressed: _canExport() ? _startExport : null,
          icon: const Icon(Icons.download),
          label: Text(_getExportButtonText()),
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
          ),
        ),
      ],
    );
  }

  Widget _buildExportTypeCard(BuildContext context, ExportType type) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = _selectedType == type;

    IconData icon;
    Color iconColor;
    switch (type) {
      case ExportType.emergencyPdf:
        icon = Icons.emergency;
        iconColor = Colors.red;
      case ExportType.encryptedBackup:
        icon = Icons.lock;
        iconColor = Colors.green;
      case ExportType.plainText:
        icon = Icons.text_snippet;
        iconColor = Colors.orange;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isSelected ? colorScheme.primaryContainer : null,
      child: InkWell(
        onTap: () => setState(() => _selectedType = type),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type.displayName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: isSelected ? colorScheme.onPrimaryContainer : null,
                      ),
                    ),
                    Text(
                      type.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isSelected
                            ? colorScheme.onPrimaryContainer.withAlpha(180)
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected ? Icons.check_circle : Icons.circle_outlined,
                color: isSelected ? colorScheme.primary : colorScheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgress(BuildContext context, double progress, String currentItem) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 100,
              height: 100,
              child: CircularProgressIndicator(
                value: progress > 0 ? progress : null,
                strokeWidth: 8,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Exporting...',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              currentItem,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (progress > 0) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 8),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCompleted(BuildContext context, String filePath, int fileSize) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final fileName = filePath.split('/').last;
    final fileSizeStr = fileSize > 1024 * 1024
        ? '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB'
        : '${(fileSize / 1024).toStringAsFixed(0)} KB';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.green.withAlpha(30),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                size: 64,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Export Complete!',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.description,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fileName,
                                style: theme.textTheme.titleSmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                fileSizeStr,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    ref.read(exportNotifierProvider.notifier).reset();
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back'),
                ),
                const SizedBox(width: 16),
                FilledButton.icon(
                  onPressed: () => _shareFile(filePath),
                  icon: const Icon(Icons.share),
                  label: const Text('Share'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorScheme.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error,
                size: 64,
                color: colorScheme.error,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Export Failed',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.error,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                ref.read(exportNotifierProvider.notifier).reset();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  bool _canExport() {
    if (_selectedType == ExportType.emergencyPdf) {
      return _selectedCategories.isNotEmpty;
    }
    if (_selectedType == ExportType.encryptedBackup && _useCustomPassword) {
      return _passwordController.text.length >= 8;
    }
    return true;
  }

  String _getExportButtonText() {
    switch (_selectedType) {
      case ExportType.emergencyPdf:
        return 'Generate Emergency PDF';
      case ExportType.encryptedBackup:
        return 'Create Backup';
      case ExportType.plainText:
        return 'Export Plain Text';
    }
  }

  Future<void> _startExport() async {
    final notifier = ref.read(exportNotifierProvider.notifier);

    switch (_selectedType) {
      case ExportType.emergencyPdf:
        final config = ExportConfig(
          type: _selectedType,
          categories: _selectedCategories,
          redactSensitive: _redactSensitive,
        );
        await notifier.generateEmergencyPdf(config);
        break;

      case ExportType.encryptedBackup:
        await notifier.createBackup(
          customPassword: _useCustomPassword ? _passwordController.text : null,
        );
        break;

      case ExportType.plainText:
        // Show confirmation dialog first
        final confirmed = await _showPlainTextWarning();
        if (confirmed == true && mounted) {
          // For now, create a backup without encryption
          // In production, you'd implement actual plain text export
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Plain text export not yet implemented')),
          );
        }
        break;
    }
  }

  Future<bool?> _showPlainTextWarning() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Plain Text?'),
        content: const Text(
          'This will export all your data including sensitive information in plain text. '
          'Anyone with access to this file will be able to read all your data.\n\n'
          'Are you sure you want to continue?',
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
            child: const Text('Export Anyway'),
          ),
        ],
      ),
    );
  }

  Future<void> _shareFile(String filePath) async {
    await Share.shareXFiles(
      [XFile(filePath)],
      subject: 'VaultNBinder Export',
    );
  }
}
