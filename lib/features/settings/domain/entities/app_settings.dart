/// Auto-lock timeout options.
enum AutoLockTimeout {
  immediate(Duration.zero, 'Immediately'),
  thirtySeconds(Duration(seconds: 30), '30 seconds'),
  oneMinute(Duration(minutes: 1), '1 minute'),
  fiveMinutes(Duration(minutes: 5), '5 minutes'),
  fifteenMinutes(Duration(minutes: 15), '15 minutes'),
  thirtyMinutes(Duration(minutes: 30), '30 minutes'),
  oneHour(Duration(hours: 1), '1 hour'),
  never(Duration(days: 365), 'Never');

  final Duration duration;
  final String displayName;

  const AutoLockTimeout(this.duration, this.displayName);
}

/// Theme mode options.
enum AppThemeMode {
  system('System'),
  light('Light'),
  dark('Dark');

  final String displayName;

  const AppThemeMode(this.displayName);
}

/// Application settings.
class AppSettings {
  // Security settings
  final AutoLockTimeout autoLockTimeout;
  final bool biometricsEnabled;
  final bool lockOnBackground;
  final bool hideContentInAppSwitcher;

  // Sync settings
  final bool syncEnabled;
  final bool syncOnWifiOnly;
  final int syncIntervalMinutes;
  final bool backgroundSyncEnabled;

  // Display settings
  final AppThemeMode themeMode;
  final bool compactMode;

  // AI settings
  final bool aiEnabled;
  final bool aiModelDownloaded;
  final bool autoFilingSuggestions;

  // Notifications
  final bool notificationsEnabled;
  final bool syncNotifications;
  final bool reminderNotifications;

  // Advanced
  final bool developerMode;
  final bool crashReportingEnabled;

  const AppSettings({
    this.autoLockTimeout = AutoLockTimeout.fiveMinutes,
    this.biometricsEnabled = false,
    this.lockOnBackground = true,
    this.hideContentInAppSwitcher = false,
    this.syncEnabled = true,
    this.syncOnWifiOnly = true,
    this.syncIntervalMinutes = 5,
    this.backgroundSyncEnabled = true,
    this.themeMode = AppThemeMode.system,
    this.compactMode = false,
    this.aiEnabled = false,
    this.aiModelDownloaded = false,
    this.autoFilingSuggestions = true,
    this.notificationsEnabled = true,
    this.syncNotifications = true,
    this.reminderNotifications = true,
    this.developerMode = false,
    this.crashReportingEnabled = false,
  });

  AppSettings copyWith({
    AutoLockTimeout? autoLockTimeout,
    bool? biometricsEnabled,
    bool? lockOnBackground,
    bool? hideContentInAppSwitcher,
    bool? syncEnabled,
    bool? syncOnWifiOnly,
    int? syncIntervalMinutes,
    bool? backgroundSyncEnabled,
    AppThemeMode? themeMode,
    bool? compactMode,
    bool? aiEnabled,
    bool? aiModelDownloaded,
    bool? autoFilingSuggestions,
    bool? notificationsEnabled,
    bool? syncNotifications,
    bool? reminderNotifications,
    bool? developerMode,
    bool? crashReportingEnabled,
  }) {
    return AppSettings(
      autoLockTimeout: autoLockTimeout ?? this.autoLockTimeout,
      biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      lockOnBackground: lockOnBackground ?? this.lockOnBackground,
      hideContentInAppSwitcher: hideContentInAppSwitcher ?? this.hideContentInAppSwitcher,
      syncEnabled: syncEnabled ?? this.syncEnabled,
      syncOnWifiOnly: syncOnWifiOnly ?? this.syncOnWifiOnly,
      syncIntervalMinutes: syncIntervalMinutes ?? this.syncIntervalMinutes,
      backgroundSyncEnabled: backgroundSyncEnabled ?? this.backgroundSyncEnabled,
      themeMode: themeMode ?? this.themeMode,
      compactMode: compactMode ?? this.compactMode,
      aiEnabled: aiEnabled ?? this.aiEnabled,
      aiModelDownloaded: aiModelDownloaded ?? this.aiModelDownloaded,
      autoFilingSuggestions: autoFilingSuggestions ?? this.autoFilingSuggestions,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      syncNotifications: syncNotifications ?? this.syncNotifications,
      reminderNotifications: reminderNotifications ?? this.reminderNotifications,
      developerMode: developerMode ?? this.developerMode,
      crashReportingEnabled: crashReportingEnabled ?? this.crashReportingEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
    'autoLockTimeout': autoLockTimeout.name,
    'biometricsEnabled': biometricsEnabled,
    'lockOnBackground': lockOnBackground,
    'hideContentInAppSwitcher': hideContentInAppSwitcher,
    'syncEnabled': syncEnabled,
    'syncOnWifiOnly': syncOnWifiOnly,
    'syncIntervalMinutes': syncIntervalMinutes,
    'backgroundSyncEnabled': backgroundSyncEnabled,
    'themeMode': themeMode.name,
    'compactMode': compactMode,
    'aiEnabled': aiEnabled,
    'aiModelDownloaded': aiModelDownloaded,
    'autoFilingSuggestions': autoFilingSuggestions,
    'notificationsEnabled': notificationsEnabled,
    'syncNotifications': syncNotifications,
    'reminderNotifications': reminderNotifications,
    'developerMode': developerMode,
    'crashReportingEnabled': crashReportingEnabled,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    autoLockTimeout: AutoLockTimeout.values.firstWhere(
      (e) => e.name == json['autoLockTimeout'],
      orElse: () => AutoLockTimeout.fiveMinutes,
    ),
    biometricsEnabled: json['biometricsEnabled'] as bool? ?? false,
    lockOnBackground: json['lockOnBackground'] as bool? ?? true,
    hideContentInAppSwitcher: json['hideContentInAppSwitcher'] as bool? ?? false,
    syncEnabled: json['syncEnabled'] as bool? ?? true,
    syncOnWifiOnly: json['syncOnWifiOnly'] as bool? ?? true,
    syncIntervalMinutes: json['syncIntervalMinutes'] as int? ?? 5,
    backgroundSyncEnabled: json['backgroundSyncEnabled'] as bool? ?? true,
    themeMode: AppThemeMode.values.firstWhere(
      (e) => e.name == json['themeMode'],
      orElse: () => AppThemeMode.system,
    ),
    compactMode: json['compactMode'] as bool? ?? false,
    aiEnabled: json['aiEnabled'] as bool? ?? false,
    aiModelDownloaded: json['aiModelDownloaded'] as bool? ?? false,
    autoFilingSuggestions: json['autoFilingSuggestions'] as bool? ?? true,
    notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
    syncNotifications: json['syncNotifications'] as bool? ?? true,
    reminderNotifications: json['reminderNotifications'] as bool? ?? true,
    developerMode: json['developerMode'] as bool? ?? false,
    crashReportingEnabled: json['crashReportingEnabled'] as bool? ?? false,
  );
}

/// Security settings subset for quick access.
class SecuritySettings {
  final AutoLockTimeout autoLockTimeout;
  final bool biometricsEnabled;
  final bool biometricsAvailable;
  final bool lockOnBackground;
  final bool hideContentInAppSwitcher;

  const SecuritySettings({
    required this.autoLockTimeout,
    required this.biometricsEnabled,
    required this.biometricsAvailable,
    required this.lockOnBackground,
    required this.hideContentInAppSwitcher,
  });
}
