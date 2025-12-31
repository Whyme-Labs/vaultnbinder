import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../encryption/data/services/secure_storage_service.dart';
import '../../../../encryption/providers/crypto_providers.dart';
import '../../../vault/domain/entities/vault.dart';
import '../../../vault/presentation/providers/vault_providers.dart';
import '../../domain/entities/app_settings.dart';

/// Key for storing settings in secure storage.
const _settingsKey = 'app_settings';

/// Provider for app settings.
final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettings>((ref) {
  final secureStorage = ref.watch(secureStorageServiceProvider);
  return AppSettingsNotifier(secureStorage);
});

/// Notifier for app settings.
class AppSettingsNotifier extends StateNotifier<AppSettings> {
  final SecureStorageService _secureStorage;

  AppSettingsNotifier(this._secureStorage) : super(const AppSettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final json = await _secureStorage.read(_settingsKey);
      if (json != null) {
        final map = jsonDecode(json) as Map<String, dynamic>;
        state = AppSettings.fromJson(map);
      }
    } catch (e) {
      // Use default settings if loading fails
      state = const AppSettings();
    }
  }

  Future<void> _saveSettings() async {
    try {
      final json = jsonEncode(state.toJson());
      await _secureStorage.write(_settingsKey, json);
    } catch (e) {
      // Silently fail - settings will be lost on restart
    }
  }

  // Security settings
  Future<void> setAutoLockTimeout(AutoLockTimeout timeout) async {
    state = state.copyWith(autoLockTimeout: timeout);
    await _saveSettings();
  }

  Future<void> setBiometricsEnabled(bool enabled) async {
    state = state.copyWith(biometricsEnabled: enabled);
    await _saveSettings();
  }

  Future<void> setLockOnBackground(bool enabled) async {
    state = state.copyWith(lockOnBackground: enabled);
    await _saveSettings();
  }

  Future<void> setHideContentInAppSwitcher(bool enabled) async {
    state = state.copyWith(hideContentInAppSwitcher: enabled);
    await _saveSettings();
  }

  // Sync settings
  Future<void> setSyncEnabled(bool enabled) async {
    state = state.copyWith(syncEnabled: enabled);
    await _saveSettings();
  }

  Future<void> setSyncOnWifiOnly(bool enabled) async {
    state = state.copyWith(syncOnWifiOnly: enabled);
    await _saveSettings();
  }

  Future<void> setSyncInterval(int minutes) async {
    state = state.copyWith(syncIntervalMinutes: minutes);
    await _saveSettings();
  }

  Future<void> setBackgroundSyncEnabled(bool enabled) async {
    state = state.copyWith(backgroundSyncEnabled: enabled);
    await _saveSettings();
  }

  // Display settings
  Future<void> setThemeMode(AppThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _saveSettings();
  }

  Future<void> setCompactMode(bool enabled) async {
    state = state.copyWith(compactMode: enabled);
    await _saveSettings();
  }

  // AI settings
  Future<void> setAIEnabled(bool enabled) async {
    state = state.copyWith(aiEnabled: enabled);
    await _saveSettings();
  }

  Future<void> setAIModelDownloaded(bool downloaded) async {
    state = state.copyWith(aiModelDownloaded: downloaded);
    await _saveSettings();
  }

  Future<void> setAutoFilingSuggestions(bool enabled) async {
    state = state.copyWith(autoFilingSuggestions: enabled);
    await _saveSettings();
  }

  // Notifications
  Future<void> setNotificationsEnabled(bool enabled) async {
    state = state.copyWith(notificationsEnabled: enabled);
    await _saveSettings();
  }

  Future<void> setSyncNotifications(bool enabled) async {
    state = state.copyWith(syncNotifications: enabled);
    await _saveSettings();
  }

  Future<void> setReminderNotifications(bool enabled) async {
    state = state.copyWith(reminderNotifications: enabled);
    await _saveSettings();
  }

  // Advanced
  Future<void> setDeveloperMode(bool enabled) async {
    state = state.copyWith(developerMode: enabled);
    await _saveSettings();
  }

  Future<void> setCrashReportingEnabled(bool enabled) async {
    state = state.copyWith(crashReportingEnabled: enabled);
    await _saveSettings();
  }

  /// Reset all settings to defaults.
  Future<void> resetToDefaults() async {
    state = const AppSettings();
    await _saveSettings();
  }
}

/// Provider for auto-lock timer.
final autoLockTimerProvider =
    StateNotifierProvider<AutoLockTimerNotifier, bool>((ref) {
  final settings = ref.watch(appSettingsProvider);
  final vaultNotifier = ref.read(vaultStateProvider.notifier);

  return AutoLockTimerNotifier(
    timeout: settings.autoLockTimeout,
    lockOnBackground: settings.lockOnBackground,
    onLock: () => vaultNotifier.lock(),
  );
});

/// Notifier for auto-lock timer.
class AutoLockTimerNotifier extends StateNotifier<bool> {
  final AutoLockTimeout timeout;
  final bool lockOnBackground;
  final VoidCallback onLock;

  Timer? _timer;
  DateTime? _lastActivity;

  AutoLockTimerNotifier({
    required this.timeout,
    required this.lockOnBackground,
    required this.onLock,
  }) : super(false);

  /// Record user activity to reset the timer.
  void recordActivity() {
    _lastActivity = DateTime.now();
    _resetTimer();
  }

  /// Start the auto-lock timer.
  void start() {
    if (timeout == AutoLockTimeout.never) return;

    _lastActivity = DateTime.now();
    _resetTimer();
    state = true;
  }

  /// Stop the auto-lock timer.
  void stop() {
    _timer?.cancel();
    _timer = null;
    state = false;
  }

  /// Handle app going to background.
  void onAppBackground() {
    if (lockOnBackground && timeout == AutoLockTimeout.immediate) {
      onLock();
    }
  }

  /// Handle app returning to foreground.
  void onAppForeground() {
    if (_lastActivity != null && timeout != AutoLockTimeout.never) {
      final elapsed = DateTime.now().difference(_lastActivity!);
      if (elapsed >= timeout.duration) {
        onLock();
      }
    }
  }

  void _resetTimer() {
    _timer?.cancel();

    if (timeout == AutoLockTimeout.never) return;

    _timer = Timer(timeout.duration, () {
      onLock();
      state = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Provider for security settings.
final securitySettingsProvider = Provider<SecuritySettings>((ref) {
  final settings = ref.watch(appSettingsProvider);
  final vaultState = ref.watch(vaultStateProvider);

  // Get biometrics availability from vault state
  bool biometricsAvailable = false;
  if (vaultState case VaultStateLocked(biometricsAvailable: final available)) {
    biometricsAvailable = available;
  }

  return SecuritySettings(
    autoLockTimeout: settings.autoLockTimeout,
    biometricsEnabled: settings.biometricsEnabled,
    biometricsAvailable: biometricsAvailable,
    lockOnBackground: settings.lockOnBackground,
    hideContentInAppSwitcher: settings.hideContentInAppSwitcher,
  );
});

/// Provider for current theme mode.
final themeModeProvider = Provider<AppThemeMode>((ref) {
  final settings = ref.watch(appSettingsProvider);
  return settings.themeMode;
});
