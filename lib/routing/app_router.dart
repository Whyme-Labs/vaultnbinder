import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../ai/presentation/screens/ai_settings_screen.dart';
import '../features/binder/domain/entities/record_entity.dart';
import '../features/onboarding/presentation/providers/onboarding_providers.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/binder/presentation/screens/binder_screen.dart';
import '../features/binder/presentation/screens/link_cards_screen.dart';
import '../features/binder/presentation/screens/record_detail_screen.dart';
import '../features/binder/presentation/screens/record_editor_screen.dart';
import '../features/canvas/presentation/screens/canvas_screen.dart';
import '../features/cards/presentation/screens/card_editor_screen.dart';
import '../features/export/presentation/screens/export_screen.dart';
import '../features/filing_tray/presentation/screens/filing_tray_screen.dart';
import '../features/life_log/presentation/screens/entry_detail_screen.dart';
import '../features/life_log/presentation/screens/entry_editor_screen.dart';
import '../features/life_log/presentation/screens/life_log_screen.dart';
import '../features/search/presentation/screens/search_screen.dart';
import '../features/vault/domain/entities/vault.dart';
import '../features/vault/presentation/providers/vault_providers.dart';
import '../features/vault/presentation/screens/vault_setup_screen.dart';
import '../features/vault/presentation/screens/vault_unlock_screen.dart';
import 'routes.dart';
import 'shell/main_shell.dart';

/// Provider for the GoRouter instance.
final routerProvider = Provider<GoRouter>((ref) {
  final vaultState = ref.watch(vaultStateProvider);
  final showOnboarding = ref.watch(showOnboardingProvider);

  return GoRouter(
    debugLogDiagnostics: true,
    initialLocation: Routes.canvas,
    refreshListenable: _VaultStateRefreshNotifier(ref),
    redirect: (context, state) {
      final currentPath = state.matchedLocation;

      // Check onboarding first for new users
      if (showOnboarding && vaultState is VaultStateNeedsSetup) {
        return currentPath == Routes.onboarding ? null : Routes.onboarding;
      }

      // Handle vault state transitions
      return switch (vaultState) {
        VaultStateInitial() => null, // Still loading
        VaultStateNeedsSetup() =>
          currentPath == Routes.setup ? null : Routes.setup,
        VaultStateLocked() =>
          currentPath == Routes.unlock ? null : Routes.unlock,
        VaultStateUnlocking() => null, // Stay on current page
        VaultStateUnlocked() => _handleUnlockedRedirect(currentPath),
        VaultStateError() => null, // Stay on current page to show error
      };
    },
    routes: [
      // Onboarding
      GoRoute(
        path: Routes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Auth routes (outside shell)
      GoRoute(
        path: Routes.setup,
        name: 'setup',
        builder: (context, state) => const VaultSetupScreen(),
      ),
      GoRoute(
        path: Routes.unlock,
        name: 'unlock',
        builder: (context, state) => const VaultUnlockScreen(),
      ),

      // Main app shell with bottom navigation
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: Routes.canvas,
            name: 'canvas',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: CanvasScreen(),
            ),
          ),
          GoRoute(
            path: Routes.binder,
            name: 'binder',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: BinderScreen(),
            ),
            routes: [
              // New record
              GoRoute(
                path: 'record/new',
                name: 'new-record',
                builder: (context, state) {
                  final typeStr = state.uri.queryParameters['type'];
                  RecordType? type;
                  if (typeStr != null) {
                    type = RecordType.values.where((t) => t.name == typeStr).firstOrNull;
                  }
                  return RecordEditorScreen(initialType: type);
                },
              ),
              // Record detail
              GoRoute(
                path: 'record/:id',
                name: 'record-detail',
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return RecordDetailScreen(recordId: id);
                },
                routes: [
                  // Edit record
                  GoRoute(
                    path: 'edit',
                    name: 'record-edit',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return RecordEditorScreen(recordId: id);
                    },
                  ),
                  // Link cards to record
                  GoRoute(
                    path: 'link',
                    name: 'record-link-cards',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return LinkCardsScreen(recordId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: Routes.lifeLog,
            name: 'life-log',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: LifeLogScreen(),
            ),
            routes: [
              // Entry detail
              GoRoute(
                path: 'entry/:id',
                name: 'entry-detail',
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  if (id == 'new') {
                    return const EntryEditorScreen();
                  }
                  return EntryDetailScreen(entryId: id);
                },
                routes: [
                  // Edit entry
                  GoRoute(
                    path: 'edit',
                    name: 'entry-edit',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return EntryEditorScreen(entryId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: Routes.filingTray,
            name: 'filing-tray',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: FilingTrayScreen(),
            ),
          ),
        ],
      ),

      // Card editor (modal-style, outside shell)
      GoRoute(
        path: '${Routes.cardEditor}/:id',
        name: 'card-editor',
        builder: (context, state) {
          final id = state.pathParameters['id'];
          return CardEditorScreen(cardId: id);
        },
      ),
      GoRoute(
        path: Routes.newCard,
        name: 'new-card',
        builder: (context, state) => const CardEditorScreen(),
      ),

      // Settings
      GoRoute(
        path: Routes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'ai',
            name: 'ai-settings',
            builder: (context, state) => const AISettingsScreen(),
          ),
        ],
      ),

      // Export
      GoRoute(
        path: Routes.export,
        name: 'export',
        builder: (context, state) => const ExportScreen(),
      ),

      // Search
      GoRoute(
        path: Routes.search,
        name: 'search',
        builder: (context, state) => const SearchScreen(),
      ),
    ],
    errorBuilder: (context, state) => ErrorScreen(error: state.error),
  );
});

/// Handle redirect when vault is unlocked.
String? _handleUnlockedRedirect(String currentPath) {
  // If on setup, unlock, or onboarding, redirect to canvas
  if (currentPath == Routes.setup ||
      currentPath == Routes.unlock ||
      currentPath == Routes.onboarding) {
    return Routes.canvas;
  }
  return null;
}

/// Notifier to refresh router when vault state changes.
class _VaultStateRefreshNotifier extends ChangeNotifier {
  _VaultStateRefreshNotifier(this._ref) {
    _ref.listen(vaultStateProvider, (_, __) {
      notifyListeners();
    });
  }

  final Ref _ref;
}

// ============================================================
// PLACEHOLDER WIDGETS (to be replaced with real implementations)
// ============================================================

class CanvasPlaceholder extends StatelessWidget {
  const CanvasPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Canvas (Coming Soon)')),
    );
  }
}

class RecordDetailPlaceholder extends StatelessWidget {
  final String recordId;

  const RecordDetailPlaceholder({super.key, required this.recordId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Record Detail')),
      body: Center(child: Text('Record: $recordId\n\n(Detail screen coming soon)')),
    );
  }
}

class RecordEditorPlaceholder extends StatelessWidget {
  final String? recordId;
  final RecordType? recordType;

  const RecordEditorPlaceholder({super.key, this.recordId, this.recordType});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(recordId == null ? 'New Record' : 'Edit Record'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (recordId != null) Text('Editing: $recordId'),
            if (recordType != null) Text('Type: ${recordType!.displayName}'),
            const SizedBox(height: 16),
            const Text('(Editor coming soon)'),
          ],
        ),
      ),
    );
  }
}

class RecordLinkCardsPlaceholder extends StatelessWidget {
  final String recordId;

  const RecordLinkCardsPlaceholder({super.key, required this.recordId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Link Cards')),
      body: Center(
        child: Text('Link cards to record: $recordId\n\n(Coming soon)'),
      ),
    );
  }
}

class LifeLogPlaceholder extends StatelessWidget {
  const LifeLogPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Life Log (Coming Soon)')),
    );
  }
}

class FilingTrayPlaceholder extends StatelessWidget {
  const FilingTrayPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Filing Tray (Coming Soon)')),
    );
  }
}

class CardEditorPlaceholder extends StatelessWidget {
  final String? cardId;

  const CardEditorPlaceholder({super.key, this.cardId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(cardId == null ? 'New Card' : 'Edit Card'),
      ),
      body: Center(
        child: Text(cardId == null ? 'New Card' : 'Editing: $cardId'),
      ),
    );
  }
}

class SettingsPlaceholder extends StatelessWidget {
  const SettingsPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: const Center(child: Text('Settings (Coming Soon)')),
    );
  }
}

class ExportPlaceholder extends StatelessWidget {
  const ExportPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Export')),
      body: const Center(child: Text('Export (Coming Soon)')),
    );
  }
}

class ErrorScreen extends StatelessWidget {
  final Exception? error;

  const ErrorScreen({super.key, this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(error.toString()),
            ],
          ],
        ),
      ),
    );
  }
}
