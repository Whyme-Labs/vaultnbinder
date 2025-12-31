import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../encryption/data/services/seed_phrase_service.dart';
import '../../../../encryption/providers/crypto_providers.dart';
import '../../../../routing/routes.dart';
import '../providers/vault_providers.dart';
import '../widgets/passcode_input.dart';
import 'seed_phrase_screen.dart';
import 'seed_verify_screen.dart';

/// New vault setup flow with seed phrase generation.
///
/// Steps:
/// 0. Welcome - choose create or restore
/// 1. Generate and display seed phrase
/// 2. Verify seed phrase (user enters random words)
/// 3. Create passcode for daily unlock
/// 4. Optionally enable biometrics
class NewVaultSetupScreen extends ConsumerStatefulWidget {
  const NewVaultSetupScreen({super.key});

  @override
  ConsumerState<NewVaultSetupScreen> createState() => _NewVaultSetupScreenState();
}

class _NewVaultSetupScreenState extends ConsumerState<NewVaultSetupScreen> {
  // Setup steps
  static const int _stepWelcome = -1;
  static const int _stepSeedPhrase = 0;
  static const int _stepVerify = 1;
  static const int _stepPasscode = 2;
  static const int _stepConfirm = 3;

  int _currentStep = _stepWelcome;
  String? _mnemonic;
  DerivedKeys? _derivedKeys;
  bool _enableBiometrics = false;
  bool _biometricsAvailable = false;
  String? _error;
  bool _isCreating = false;

  final _passcodeController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  void _startNewVaultSetup() {
    _generateSeedPhrase();
    setState(() => _currentStep = _stepSeedPhrase);
  }

  Future<void> _generateSeedPhrase() async {
    final seedService = ref.read(seedPhraseServiceProvider);
    final mnemonic = seedService.generateMnemonic();
    final keys = await seedService.deriveKeysFromMnemonic(mnemonic);

    if (mounted) {
      setState(() {
        _mnemonic = mnemonic;
        _derivedKeys = keys;
      });
    }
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
    switch (_currentStep) {
      case _stepWelcome:
        return _buildWelcomeStep();

      case _stepSeedPhrase:
        // Wait for seed phrase to be generated
        if (_mnemonic == null) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 24),
                  Text(
                    'Generating your recovery phrase...',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          );
        }
        return SeedPhraseScreen(
          mnemonic: _mnemonic!,
          onContinue: () => setState(() => _currentStep = _stepVerify),
        );

      case _stepVerify:
        return SeedVerifyScreen(
          mnemonic: _mnemonic!,
          onVerified: () => setState(() => _currentStep = _stepPasscode),
          onBack: () => setState(() => _currentStep = _stepSeedPhrase),
        );

      case _stepPasscode:
        return _buildPasscodeStep();

      case _stepConfirm:
        return _buildConfirmStep();

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildWelcomeStep() {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            children: [
              const Spacer(flex: 2),
              // Logo/Icon
              Icon(
                Icons.security,
                size: 80,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 32),
              Text(
                'Welcome to VaultNBinder',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Your secure, encrypted vault for sensitive information.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(flex: 3),

              // Create new vault button
              FilledButton(
                onPressed: _startNewVaultSetup,
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add),
                      SizedBox(width: 8),
                      Text('Create New Vault'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Restore existing vault button
              OutlinedButton(
                onPressed: () => context.go(Routes.restore),
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.restore),
                      SizedBox(width: 8),
                      Text('I Have a Recovery Phrase'),
                    ],
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasscodeStep() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Passcode'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => _currentStep = _stepVerify),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(
                Icons.lock_outline,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Create a Passcode',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'This passcode will be used for daily unlock. Your recovery phrase is still required to restore on a new device.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              PasscodeInput(
                controller: _passcodeController,
                label: 'Enter Passcode',
                onSubmitted: (_) => _goToConfirm(),
                autofocus: true,
              ),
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
              const Spacer(),
              FilledButton(
                onPressed: _goToConfirm,
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmStep() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Passcode'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            _confirmController.clear();
            setState(() {
              _currentStep = _stepPasscode;
              _error = null;
            });
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(
                Icons.check_circle_outline,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Confirm Passcode',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Enter your passcode again to confirm',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              PasscodeInput(
                controller: _confirmController,
                label: 'Confirm Passcode',
                onSubmitted: (_) => _createVault(),
                autofocus: true,
              ),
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
              if (_biometricsAvailable)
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
              FilledButton(
                onPressed: _isCreating ? null : _createVault,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _isCreating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Create Vault'),
                ),
              ),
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
      _currentStep = _stepConfirm;
      _error = null;
    });
  }

  Future<void> _createVault() async {
    if (_confirmController.text != _passcodeController.text) {
      setState(() {
        _error = 'Passcodes do not match';
      });
      return;
    }

    if (_derivedKeys == null || _mnemonic == null) {
      setState(() {
        _error = 'Please wait for seed phrase generation';
      });
      return;
    }

    setState(() {
      _isCreating = true;
      _error = null;
    });

    try {
      // Create vault with seed-derived keys
      await ref.read(vaultStateProvider.notifier).createVaultWithSeed(
            mnemonic: _mnemonic!,
            passcode: _passcodeController.text,
            enableBiometrics: _enableBiometrics,
          );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCreating = false;
          _error = e.toString();
        });
      }
    }
  }
}
