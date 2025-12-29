import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/vault.dart';
import '../providers/vault_providers.dart';
import '../widgets/passcode_input.dart';

/// Screen for unlocking an existing vault.
class VaultUnlockScreen extends ConsumerStatefulWidget {
  const VaultUnlockScreen({super.key});

  @override
  ConsumerState<VaultUnlockScreen> createState() => _VaultUnlockScreenState();
}

class _VaultUnlockScreenState extends ConsumerState<VaultUnlockScreen> {
  final _passcodeController = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    // Attempt biometric unlock on screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _attemptBiometricUnlock();
    });
  }

  @override
  void dispose() {
    _passcodeController.dispose();
    super.dispose();
  }

  Future<void> _attemptBiometricUnlock() async {
    final vaultState = ref.read(vaultStateProvider);
    if (vaultState is VaultStateLocked &&
        vaultState.biometricsEnabled &&
        vaultState.biometricsAvailable) {
      ref.read(vaultStateProvider.notifier).unlockWithBiometrics();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vaultState = ref.watch(vaultStateProvider);
    final isLoading = vaultState is VaultStateUnlocking;

    // Check biometrics availability
    final biometricsEnabled = switch (vaultState) {
      VaultStateLocked(
        biometricsEnabled: final enabled,
        biometricsAvailable: final available
      ) =>
        enabled && available,
      _ => false,
    };

    // Show error if vault state has error
    if (vaultState is VaultStateError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          _error = vaultState.message;
        });
        ref.read(vaultStateProvider.notifier).clearError();
      });
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              // Logo/Icon
              Icon(
                Icons.lock,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              // Title
              Text(
                'Welcome Back',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Enter your passcode to unlock',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),

              // Passcode input
              PasscodeInput(
                controller: _passcodeController,
                label: 'Passcode',
                onSubmitted: (_) => _unlock(),
                autofocus: !biometricsEnabled,
              ),

              // Error message
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],

              const SizedBox(height: 24),

              // Unlock button
              FilledButton(
                onPressed: isLoading ? null : _unlock,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Unlock'),
                ),
              ),

              // Biometric button
              if (biometricsEnabled) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: isLoading
                      ? null
                      : () {
                          ref
                              .read(vaultStateProvider.notifier)
                              .unlockWithBiometrics();
                        },
                  icon: const Icon(Icons.fingerprint),
                  label: const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text('Use Biometrics'),
                  ),
                ),
              ],

              const Spacer(),

              // Reset option
              TextButton(
                onPressed: () => _showResetDialog(context),
                child: Text(
                  'Forgot passcode?',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _unlock() {
    if (_passcodeController.text.isEmpty) {
      setState(() {
        _error = 'Please enter your passcode';
      });
      return;
    }

    setState(() {
      _error = null;
    });

    ref
        .read(vaultStateProvider.notifier)
        .unlock(passcode: _passcodeController.text);
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Vault?'),
        content: const Text(
          'If you forgot your passcode, you can reset your vault. '
          'This will permanently delete all your data.\n\n'
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              Navigator.pop(context);
              ref.read(vaultStateProvider.notifier).deleteVault();
            },
            child: const Text('Reset Vault'),
          ),
        ],
      ),
    );
  }
}
