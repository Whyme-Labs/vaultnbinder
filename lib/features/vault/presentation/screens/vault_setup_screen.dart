import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/vault.dart';
import '../providers/vault_providers.dart';
import '../widgets/passcode_input.dart';

/// Screen for setting up a new vault.
class VaultSetupScreen extends ConsumerStatefulWidget {
  const VaultSetupScreen({super.key});

  @override
  ConsumerState<VaultSetupScreen> createState() => _VaultSetupScreenState();
}

class _VaultSetupScreenState extends ConsumerState<VaultSetupScreen> {
  final _passcodeController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _enableBiometrics = false;
  bool _biometricsAvailable = false;
  String? _error;
  int _step = 0; // 0 = enter passcode, 1 = confirm passcode

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    final repository = ref.read(vaultRepositoryProvider);
    final available = await repository.isBiometricsAvailable();
    if (mounted) {
      setState(() {
        _biometricsAvailable = available;
      });
    }
  }

  @override
  void dispose() {
    _passcodeController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vaultState = ref.watch(vaultStateProvider);
    final isLoading = vaultState is VaultStateUnlocking;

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
                Icons.security,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              // Title
              Text(
                'Create Your Vault',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _step == 0
                    ? 'Enter a passcode to secure your vault'
                    : 'Confirm your passcode',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),

              // Passcode input
              if (_step == 0)
                PasscodeInput(
                  controller: _passcodeController,
                  label: 'Enter Passcode',
                  onSubmitted: (_) => _goToConfirm(),
                  autofocus: true,
                )
              else
                PasscodeInput(
                  controller: _confirmController,
                  label: 'Confirm Passcode',
                  onSubmitted: (_) => _createVault(),
                  autofocus: true,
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

              // Biometrics option (only on step 1)
              if (_step == 1 && _biometricsAvailable)
                CheckboxListTile(
                  value: _enableBiometrics,
                  onChanged: (value) {
                    setState(() {
                      _enableBiometrics = value ?? false;
                    });
                  },
                  title: const Text('Enable biometric unlock'),
                  subtitle: const Text('Use Face ID or fingerprint'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),

              const Spacer(),

              // Buttons
              if (_step == 0)
                FilledButton(
                  onPressed: isLoading ? null : _goToConfirm,
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('Continue'),
                  ),
                )
              else ...[
                FilledButton(
                  onPressed: isLoading ? null : _createVault,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Create Vault'),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: isLoading ? null : _goBack,
                  child: const Text('Back'),
                ),
              ],

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _goToConfirm() {
    if (_passcodeController.text.length < 4) {
      setState(() {
        _error = 'Passcode must be at least 4 characters';
      });
      return;
    }

    setState(() {
      _step = 1;
      _error = null;
    });
  }

  void _goBack() {
    setState(() {
      _step = 0;
      _confirmController.clear();
      _error = null;
    });
  }

  void _createVault() {
    if (_confirmController.text != _passcodeController.text) {
      setState(() {
        _error = 'Passcodes do not match';
      });
      return;
    }

    setState(() {
      _error = null;
    });

    ref.read(vaultStateProvider.notifier).createVault(
          passcode: _passcodeController.text,
          enableBiometrics: _enableBiometrics,
        );
  }
}
