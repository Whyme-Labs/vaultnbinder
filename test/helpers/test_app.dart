// Test app wrapper with mock providers for golden tests
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vaultnbinder/core/theme/app_theme.dart';
import 'package:vaultnbinder/features/vault/domain/entities/vault.dart';
import 'package:vaultnbinder/features/vault/presentation/providers/vault_providers.dart';
import 'package:vaultnbinder/features/cards/domain/entities/card_entity.dart';
import 'package:vaultnbinder/features/cards/presentation/providers/card_providers.dart';
import 'package:vaultnbinder/features/binder/domain/entities/record_entity.dart';
import 'package:vaultnbinder/features/binder/presentation/providers/record_providers.dart';

import 'mock_data.dart';

/// Test app wrapper that provides a themed MaterialApp with mock providers
class TestApp extends StatelessWidget {
  final Widget child;
  final bool darkMode;
  final List<Override>? additionalOverrides;

  const TestApp({
    super.key,
    required this.child,
    this.darkMode = false,
    this.additionalOverrides,
  });

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        // Vault state - unlocked
        vaultStateProvider.overrideWith((ref) => MockVaultStateNotifier()),

        // Vault root key
        vaultRootKeyProvider.overrideWithValue(mockVaultRootKey),

        // Cards with positions for Canvas
        cardsWithPositionsProvider.overrideWith(
          (ref) => Stream.value(mockCardsWithPositions),
        ),

        // All cards
        allCardsProvider.overrideWith(
          (ref) => Stream.value(mockCards),
        ),

        // Logged cards for Life Log
        loggedCardsProvider.overrideWith(
          (ref) => Stream.value(mockLoggedCards),
        ),

        // Logged cards for specific month
        loggedCardsForMonthProvider.overrideWith(
          (ref, params) => Stream.value(
            mockLoggedCards
                .where((c) =>
                    c.loggedAt != null &&
                    c.loggedAt!.year == params.year &&
                    c.loggedAt!.month == params.month)
                .toList(),
          ),
        ),

        // Days with logged cards in month
        daysWithLoggedCardsInMonthProvider.overrideWith((ref, params) async {
          final days = mockLoggedCards
              .where((c) =>
                  c.loggedAt != null &&
                  c.loggedAt!.year == params.year &&
                  c.loggedAt!.month == params.month)
              .map((c) => c.loggedAt!.day)
              .toSet();
          return days;
        }),

        // Records for Binder
        allRecordsProvider.overrideWith(
          (ref) => Stream.value(mockRecords),
        ),

        // Filtered records (this is a Provider, not StreamProvider)
        filteredRecordsProvider.overrideWithValue(
          AsyncValue.data(mockRecords),
        ),

        // Record counts by type
        recordCountsByTypeProvider.overrideWithValue(mockRecordCountsByType),

        // Add any additional overrides
        ...?additionalOverrides,
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: darkMode ? AppTheme.dark : AppTheme.light,
        home: child,
      ),
    );
  }
}

/// Mock vault state notifier that returns unlocked state
class MockVaultStateNotifier extends StateNotifier<VaultState>
    implements VaultStateNotifier {
  MockVaultStateNotifier()
      : super(VaultState.unlocked(
          vaultId: mockVaultId,
          deviceId: mockDeviceId,
          vaultRootKey: mockVaultRootKey,
        ));

  @override
  Future<void> createVault({
    required String passcode,
    bool enableBiometrics = false,
  }) async {}

  @override
  Future<void> createVaultWithSeed({
    required String mnemonic,
    required String passcode,
    bool enableBiometrics = false,
  }) async {}

  @override
  Future<void> unlock({required String passcode}) async {}

  @override
  Future<void> unlockWithBiometrics() async {}

  @override
  Future<void> lock() async {}

  @override
  void clearError() {}

  @override
  Future<void> deleteVault() async {}
}

/// Device frame wrapper for screenshots
/// Simulates an iPhone-like frame around the content
class DeviceFrame extends StatelessWidget {
  final Widget child;
  final Size size;

  const DeviceFrame({
    super.key,
    required this.child,
    this.size = const Size(390, 844), // iPhone 14 Pro size
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.width,
      height: size.height,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(44),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(44),
        child: child,
      ),
    );
  }
}

/// Screenshot configuration for golden tests
class ScreenshotConfig {
  final String name;
  final Size size;
  final bool darkMode;

  const ScreenshotConfig({
    required this.name,
    this.size = const Size(390, 844),
    this.darkMode = false,
  });

  /// iPhone 14 Pro configuration
  static const iphone14Pro = ScreenshotConfig(
    name: 'iphone14pro',
    size: Size(390, 844),
  );

  /// iPhone 14 Pro Dark mode
  static const iphone14ProDark = ScreenshotConfig(
    name: 'iphone14pro_dark',
    size: Size(390, 844),
    darkMode: true,
  );

  /// iPad configuration
  static const ipadPro = ScreenshotConfig(
    name: 'ipad_pro',
    size: Size(1024, 1366),
  );
}

/// Helper to create a test widget with proper sizing
Widget createTestWidget({
  required Widget child,
  ScreenshotConfig config = ScreenshotConfig.iphone14Pro,
  List<Override>? additionalOverrides,
}) {
  return TestApp(
    darkMode: config.darkMode,
    additionalOverrides: additionalOverrides,
    child: SizedBox(
      width: config.size.width,
      height: config.size.height,
      child: MediaQuery(
        data: MediaQueryData(
          size: config.size,
          padding: const EdgeInsets.only(top: 47, bottom: 34), // iPhone safe area
        ),
        child: child,
      ),
    ),
  );
}
