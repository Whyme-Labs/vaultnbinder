import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../encryption/providers/crypto_providers.dart';
import '../providers/vault_providers.dart';
import '../widgets/passcode_input.dart';

/// Screen to restore a vault using a seed phrase.
///
/// Allows users to enter their 24-word recovery phrase to access
/// their vault on a new device.
class RestoreVaultScreen extends ConsumerStatefulWidget {
  const RestoreVaultScreen({super.key});

  @override
  ConsumerState<RestoreVaultScreen> createState() => _RestoreVaultScreenState();
}

class _RestoreVaultScreenState extends ConsumerState<RestoreVaultScreen> {
  static const int _stepSeedPhrase = 0;
  static const int _stepPasscode = 1;
  static const int _stepConfirm = 2;

  int _currentStep = _stepSeedPhrase;
  String? _mnemonic;
  String? _error;
  bool _isRestoring = false;
  bool _enableBiometrics = false;
  bool _biometricsAvailable = false;

  final List<TextEditingController> _wordControllers =
      List.generate(24, (_) => TextEditingController());
  final List<FocusNode> _wordFocusNodes =
      List.generate(24, (_) => FocusNode());
  final _passcodeController = TextEditingController();
  final _confirmController = TextEditingController();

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
    for (final controller in _wordControllers) {
      controller.dispose();
    }
    for (final node in _wordFocusNodes) {
      node.dispose();
    }
    _passcodeController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    switch (_currentStep) {
      case _stepSeedPhrase:
        return _buildSeedPhraseStep();
      case _stepPasscode:
        return _buildPasscodeStep();
      case _stepConfirm:
        return _buildConfirmStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildSeedPhraseStep() {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Restore Vault'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Enter Your Recovery Phrase',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Enter your 24-word recovery phrase to restore access to your vault.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Word grid
              Expanded(
                child: _buildWordInputGrid(theme),
              ),

              // Error message
              if (_error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: theme.colorScheme.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: TextStyle(color: theme.colorScheme.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Continue button
              FilledButton(
                onPressed: _validateSeedPhrase,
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

  Widget _buildWordInputGrid(ThemeData theme) {
    return SingleChildScrollView(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: List.generate(24, (index) {
          return SizedBox(
            width: (MediaQuery.of(context).size.width - 64) / 3,
            child: TextField(
              controller: _wordControllers[index],
              focusNode: _wordFocusNodes[index],
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: index < 23 ? TextInputAction.next : TextInputAction.done,
              decoration: InputDecoration(
                prefixText: '${index + 1}. ',
                prefixStyle: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                isDense: true,
              ),
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 14,
              ),
              onSubmitted: (_) {
                if (index < 23) {
                  _wordFocusNodes[index + 1].requestFocus();
                } else {
                  _validateSeedPhrase();
                }
              },
              onChanged: (_) {
                if (_error != null) {
                  setState(() => _error = null);
                }
              },
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPasscodeStep() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Passcode'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => _currentStep = _stepSeedPhrase),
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
                'This passcode will be used for daily unlock on this device.',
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
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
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
                onSubmitted: (_) => _restoreVault(),
                autofocus: true,
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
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
                onPressed: _isRestoring ? null : _restoreVault,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _isRestoring
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Restore Vault'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _validateSeedPhrase() {
    // Collect all words
    final words = _wordControllers
        .map((c) => c.text.trim().toLowerCase())
        .toList();

    // Check all words are filled
    final emptyIndices = <int>[];
    for (int i = 0; i < words.length; i++) {
      if (words[i].isEmpty) {
        emptyIndices.add(i + 1);
      }
    }

    if (emptyIndices.isNotEmpty) {
      setState(() {
        _error = 'Please fill in all 24 words. Missing: ${emptyIndices.take(5).join(", ")}${emptyIndices.length > 5 ? "..." : ""}';
      });
      return;
    }

    // Build mnemonic
    final mnemonic = words.join(' ');

    // Validate mnemonic
    final seedService = ref.read(seedPhraseServiceProvider);
    if (!seedService.validateMnemonic(mnemonic)) {
      setState(() {
        _error = 'Invalid recovery phrase. Please check the words and try again.';
      });
      return;
    }

    setState(() {
      _mnemonic = mnemonic;
      _error = null;
      _currentStep = _stepPasscode;
    });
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

  Future<void> _restoreVault() async {
    if (_confirmController.text != _passcodeController.text) {
      setState(() {
        _error = 'Passcodes do not match';
      });
      return;
    }

    if (_mnemonic == null) {
      setState(() {
        _error = 'Please enter your recovery phrase first';
      });
      return;
    }

    setState(() {
      _isRestoring = true;
      _error = null;
    });

    try {
      // Restore vault with seed phrase
      await ref.read(vaultStateProvider.notifier).createVaultWithSeed(
            mnemonic: _mnemonic!,
            passcode: _passcodeController.text,
            enableBiometrics: _enableBiometrics,
          );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isRestoring = false;
          _error = e.toString();
        });
      }
    }
  }
}
