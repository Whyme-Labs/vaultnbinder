import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/domain/entities/app_settings.dart';
import '../../features/settings/presentation/providers/settings_providers.dart';
import '../../features/vault/domain/entities/vault.dart';
import '../../features/vault/presentation/providers/vault_providers.dart';

/// Widget that observes app lifecycle and handles auto-lock.
class AppLifecycleObserver extends ConsumerStatefulWidget {
  final Widget child;

  const AppLifecycleObserver({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<AppLifecycleObserver> createState() =>
      _AppLifecycleObserverState();
}

class _AppLifecycleObserverState extends ConsumerState<AppLifecycleObserver>
    with WidgetsBindingObserver {
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final settings = ref.read(appSettingsProvider);
    final vaultState = ref.read(vaultStateProvider);
    final isUnlocked = vaultState is VaultStateUnlocked;

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _pausedAt = DateTime.now();

        // Lock immediately if configured
        if (isUnlocked &&
            settings.lockOnBackground &&
            settings.autoLockTimeout == AutoLockTimeout.immediate) {
          ref.read(vaultStateProvider.notifier).lock();
        }
        break;

      case AppLifecycleState.resumed:
        if (_pausedAt != null && isUnlocked) {
          final elapsed = DateTime.now().difference(_pausedAt!);

          // Check if we should lock based on time away
          if (elapsed >= settings.autoLockTimeout.duration &&
              settings.autoLockTimeout != AutoLockTimeout.never) {
            ref.read(vaultStateProvider.notifier).lock();
          }
        }
        _pausedAt = null;
        break;

      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        // No action needed
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);

    // Optionally hide content in app switcher
    if (settings.hideContentInAppSwitcher) {
      return SecureScreen(child: widget.child);
    }

    return widget.child;
  }
}

/// Widget that shows a blank screen in app switcher.
class SecureScreen extends StatefulWidget {
  final Widget child;

  const SecureScreen({
    super.key,
    required this.child,
  });

  @override
  State<SecureScreen> createState() => _SecureScreenState();
}

class _SecureScreenState extends State<SecureScreen>
    with WidgetsBindingObserver {
  bool _isHidden = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() {
      _isHidden = state == AppLifecycleState.inactive ||
          state == AppLifecycleState.paused ||
          state == AppLifecycleState.hidden;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isHidden) {
      return Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: const Center(
          child: Icon(
            Icons.lock,
            size: 48,
            color: Colors.grey,
          ),
        ),
      );
    }

    return widget.child;
  }
}
