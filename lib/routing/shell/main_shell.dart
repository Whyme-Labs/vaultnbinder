import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/cards/presentation/widgets/quick_capture_sheet.dart';
import '../../features/sync/presentation/widgets/sync_status_indicator.dart';
import '../../features/vault/presentation/providers/vault_providers.dart';
import '../routes.dart';

/// Main app shell with bottom navigation.
class MainShell extends ConsumerWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: child,
      bottomNavigationBar: const _BottomNavBar(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showQuickCaptureSheet(context),
        tooltip: 'Add Card',
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar();

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: _getIndex(location),
      onTap: (index) => _onTap(context, index),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_outlined),
          activeIcon: Icon(Icons.dashboard),
          label: 'Canvas',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.folder_outlined),
          activeIcon: Icon(Icons.folder),
          label: 'Binder',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.timeline_outlined),
          activeIcon: Icon(Icons.timeline),
          label: 'Life Log',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.inbox_outlined),
          activeIcon: Icon(Icons.inbox),
          label: 'Filing',
        ),
      ],
    );
  }

  int _getIndex(String location) {
    if (location.startsWith(Routes.canvas)) return 0;
    if (location.startsWith(Routes.binder)) return 1;
    if (location.startsWith(Routes.lifeLog)) return 2;
    if (location.startsWith(Routes.filingTray)) return 3;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(Routes.canvas);
        break;
      case 1:
        context.go(Routes.binder);
        break;
      case 2:
        context.go(Routes.lifeLog);
        break;
      case 3:
        context.go(Routes.filingTray);
        break;
    }
  }
}

/// App bar for main views with lock and settings buttons.
class MainAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;

  const MainAppBar({super.key, required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppBar(
      title: Text(title),
      actions: [
        const SyncStatusIndicator(),
        IconButton(
          icon: const Icon(Icons.lock_outline),
          tooltip: 'Lock Vault',
          onPressed: () => _lockVault(context, ref),
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          tooltip: 'Settings',
          onPressed: () => context.push(Routes.settings),
        ),
      ],
    );
  }

  void _lockVault(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Lock Vault?'),
        content: const Text('You will need to enter your passcode to unlock.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(vaultStateProvider.notifier).lock();
            },
            child: const Text('Lock'),
          ),
        ],
      ),
    );
  }
}
