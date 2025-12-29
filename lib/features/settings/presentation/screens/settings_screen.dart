import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../routing/routes.dart';
import '../../../vault/presentation/providers/vault_providers.dart';
import '../../domain/entities/app_settings.dart';
import '../providers/settings_providers.dart';
import '../widgets/settings_section.dart';
import '../widgets/settings_tile.dart';

/// Main settings screen.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final settingsNotifier = ref.read(appSettingsProvider.notifier);
    final securitySettings = ref.watch(securitySettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        children: [
          // Security Section
          SettingsSection(
            title: 'Security',
            children: [
              SettingsTile(
                icon: Icons.lock_clock,
                title: 'Auto-Lock',
                subtitle: settings.autoLockTimeout.displayName,
                onTap: () => _showAutoLockPicker(context, ref),
              ),
              SettingsTile(
                icon: Icons.fingerprint,
                title: 'Biometric Unlock',
                subtitle: securitySettings.biometricsAvailable
                    ? (settings.biometricsEnabled ? 'Enabled' : 'Disabled')
                    : 'Not available',
                trailing: Switch(
                  value: settings.biometricsEnabled,
                  onChanged: securitySettings.biometricsAvailable
                      ? (value) => settingsNotifier.setBiometricsEnabled(value)
                      : null,
                ),
              ),
              SettingsTile(
                icon: Icons.phonelink_lock,
                title: 'Lock on Background',
                subtitle: 'Lock vault when app goes to background',
                trailing: Switch(
                  value: settings.lockOnBackground,
                  onChanged: (value) =>
                      settingsNotifier.setLockOnBackground(value),
                ),
              ),
              SettingsTile(
                icon: Icons.visibility_off,
                title: 'Hide Content in App Switcher',
                subtitle: 'Show blank screen in app switcher',
                trailing: Switch(
                  value: settings.hideContentInAppSwitcher,
                  onChanged: (value) =>
                      settingsNotifier.setHideContentInAppSwitcher(value),
                ),
              ),
            ],
          ),

          // Sync Section
          SettingsSection(
            title: 'Sync',
            children: [
              SettingsTile(
                icon: Icons.sync,
                title: 'Sync Enabled',
                subtitle: settings.syncEnabled ? 'On' : 'Off',
                trailing: Switch(
                  value: settings.syncEnabled,
                  onChanged: (value) => settingsNotifier.setSyncEnabled(value),
                ),
              ),
              SettingsTile(
                icon: Icons.wifi,
                title: 'Sync on Wi-Fi Only',
                subtitle: 'Prevent sync on mobile data',
                trailing: Switch(
                  value: settings.syncOnWifiOnly,
                  onChanged: settings.syncEnabled
                      ? (value) => settingsNotifier.setSyncOnWifiOnly(value)
                      : null,
                ),
              ),
              SettingsTile(
                icon: Icons.sync_alt,
                title: 'Background Sync',
                subtitle: 'Sync when app is in background',
                trailing: Switch(
                  value: settings.backgroundSyncEnabled,
                  onChanged: settings.syncEnabled
                      ? (value) =>
                          settingsNotifier.setBackgroundSyncEnabled(value)
                      : null,
                ),
              ),
            ],
          ),

          // Appearance Section
          SettingsSection(
            title: 'Appearance',
            children: [
              SettingsTile(
                icon: Icons.palette,
                title: 'Theme',
                subtitle: settings.themeMode.displayName,
                onTap: () => _showThemePicker(context, ref),
              ),
              SettingsTile(
                icon: Icons.view_compact,
                title: 'Compact Mode',
                subtitle: 'Use smaller UI elements',
                trailing: Switch(
                  value: settings.compactMode,
                  onChanged: (value) => settingsNotifier.setCompactMode(value),
                ),
              ),
            ],
          ),

          // AI Assistant Section
          SettingsSection(
            title: 'AI Assistant',
            children: [
              SettingsTile(
                icon: Icons.smart_toy,
                title: 'AI Features',
                subtitle: settings.aiEnabled ? 'Enabled' : 'Disabled',
                trailing: Switch(
                  value: settings.aiEnabled,
                  onChanged: (value) => settingsNotifier.setAIEnabled(value),
                ),
              ),
              SettingsTile(
                icon: Icons.auto_fix_high,
                title: 'Auto-Filing Suggestions',
                subtitle: 'Automatically suggest where to file cards',
                trailing: Switch(
                  value: settings.autoFilingSuggestions,
                  onChanged: settings.aiEnabled
                      ? (value) =>
                          settingsNotifier.setAutoFilingSuggestions(value)
                      : null,
                ),
              ),
              SettingsTile(
                icon: Icons.settings,
                title: 'AI Model Settings',
                subtitle: settings.aiModelDownloaded
                    ? 'Model downloaded'
                    : 'Model not downloaded',
                onTap: () => context.push(Routes.aiSettings),
              ),
            ],
          ),

          // Data & Export Section
          SettingsSection(
            title: 'Data & Export',
            children: [
              SettingsTile(
                icon: Icons.download,
                title: 'Export Data',
                subtitle: 'Create encrypted backup or PDF export',
                onTap: () => context.push(Routes.export),
              ),
              SettingsTile(
                icon: Icons.cloud_done,
                title: 'Cloud Backups',
                subtitle: 'Manage cloud backup history',
                onTap: () => _showCloudBackups(context),
              ),
            ],
          ),

          // About Section
          SettingsSection(
            title: 'About',
            children: [
              SettingsTile(
                icon: Icons.info,
                title: 'Version',
                subtitle: '1.0.0',
              ),
              SettingsTile(
                icon: Icons.description,
                title: 'Privacy Policy',
                onTap: () => _showPrivacyPolicy(context),
              ),
              SettingsTile(
                icon: Icons.gavel,
                title: 'Terms of Service',
                onTap: () => _showTermsOfService(context),
              ),
            ],
          ),

          // Danger Zone
          SettingsSection(
            title: 'Danger Zone',
            children: [
              SettingsTile(
                icon: Icons.lock,
                title: 'Lock Vault',
                iconColor: Colors.orange,
                onTap: () => _lockVault(context, ref),
              ),
              SettingsTile(
                icon: Icons.delete_forever,
                title: 'Delete Vault',
                subtitle: 'Permanently delete all data',
                iconColor: Colors.red,
                onTap: () => _confirmDeleteVault(context, ref),
              ),
            ],
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showAutoLockPicker(BuildContext context, WidgetRef ref) {
    final settings = ref.read(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);

    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Auto-Lock Timeout',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ...AutoLockTimeout.values.map((timeout) => ListTile(
                  title: Text(timeout.displayName),
                  trailing: settings.autoLockTimeout == timeout
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
                  onTap: () {
                    notifier.setAutoLockTimeout(timeout);
                    Navigator.pop(context);
                  },
                )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showThemePicker(BuildContext context, WidgetRef ref) {
    final settings = ref.read(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);

    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Theme',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ...AppThemeMode.values.map((mode) => ListTile(
                  leading: Icon(_getThemeIcon(mode)),
                  title: Text(mode.displayName),
                  trailing: settings.themeMode == mode
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
                  onTap: () {
                    notifier.setThemeMode(mode);
                    Navigator.pop(context);
                  },
                )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  IconData _getThemeIcon(AppThemeMode mode) {
    return switch (mode) {
      AppThemeMode.system => Icons.settings_brightness,
      AppThemeMode.light => Icons.light_mode,
      AppThemeMode.dark => Icons.dark_mode,
    };
  }

  void _showCloudBackups(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cloud backups coming soon')),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'VaultNBinder respects your privacy.\n\n'
            'All your data is encrypted locally on your device using industry-standard encryption (XChaCha20-Poly1305).\n\n'
            'Your vault password never leaves your device.\n\n'
            'The server only stores encrypted data (zero-knowledge architecture) - we cannot read your data even if we wanted to.\n\n'
            'The AI assistant runs entirely on your device - no data is sent to external servers.\n\n'
            'We do not collect analytics on your content.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Text(
            'By using VaultNBinder, you agree to the following terms:\n\n'
            '1. You are responsible for remembering your vault password. We cannot recover it for you.\n\n'
            '2. You are responsible for backing up your data regularly.\n\n'
            '3. This app is provided "as is" without warranty of any kind.\n\n'
            '4. We are not responsible for any data loss.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _lockVault(BuildContext context, WidgetRef ref) {
    ref.read(vaultStateProvider.notifier).lock();
  }

  void _confirmDeleteVault(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Vault?'),
        content: const Text(
          'This will permanently delete all your data including cards, records, and attachments.\n\n'
          'This action cannot be undone.\n\n'
          'Are you absolutely sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              _showFinalDeleteConfirmation(context, ref);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showFinalDeleteConfirmation(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Final Confirmation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Type "DELETE" to confirm:'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'DELETE',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              if (controller.text == 'DELETE') {
                Navigator.pop(context);
                ref.read(vaultStateProvider.notifier).deleteVault();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please type DELETE to confirm'),
                  ),
                );
              }
            },
            child: const Text('Delete Forever'),
          ),
        ],
      ),
    );
  }
}
