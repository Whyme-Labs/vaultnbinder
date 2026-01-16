import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:vaultnbinder_client/vaultnbinder_server_client.dart';

import '../../../../encryption/data/services/secure_storage_service.dart';
import '../../../../encryption/providers/crypto_providers.dart';
import '../../../sync/presentation/providers/sync_providers.dart';
import '../../domain/entities/vault.dart';
import '../providers/vault_providers.dart';

/// Provider for SecureStorageService
final _secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

/// Screen for upgrading a legacy vault to the new seed phrase system.
class VaultUpgradeScreen extends ConsumerStatefulWidget {
  const VaultUpgradeScreen({super.key});

  @override
  ConsumerState<VaultUpgradeScreen> createState() => _VaultUpgradeScreenState();
}

class _VaultUpgradeScreenState extends ConsumerState<VaultUpgradeScreen> {
  int _step = 0; // 0 = intro, 1 = seed phrase, 2 = verify, 3 = completing
  String? _mnemonic;
  bool _isCompleting = false;
  String? _error;
  bool _hasWrittenDown = false;
  bool _showWords = false;

  // Verification state
  List<int> _verifyIndices = [];
  final Map<int, String> _verifyAnswers = {};

  @override
  Widget build(BuildContext context) {
    return switch (_step) {
      0 => _buildIntroStep(context),
      1 => _buildSeedPhraseStep(context),
      2 => _buildVerifyStep(context),
      3 => _buildCompletingStep(context),
      _ => _buildIntroStep(context),
    };
  }

  Widget _buildIntroStep(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upgrade Required'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.upgrade,
                size: 64,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Enable Cloud Sync',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'To sync your vault across devices, we need to set up a recovery phrase. '
                'This is a one-time upgrade that will:',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              _buildFeatureItem(
                context,
                Icons.cloud_sync,
                'Enable secure cloud sync',
                'Your encrypted data syncs across all your devices',
              ),
              const SizedBox(height: 12),
              _buildFeatureItem(
                context,
                Icons.key,
                'Create a recovery phrase',
                '24 words that can restore your vault on any device',
              ),
              const SizedBox(height: 12),
              _buildFeatureItem(
                context,
                Icons.lock,
                'Keep your data secure',
                'Your existing passcode still works for daily access',
              ),
              const Spacer(),
              if (_error != null) ...[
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
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _startUpgrade,
                  child: const Text('Get Started'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => context.go('/canvas'),
                  child: const Text('Skip for Now (Offline Mode)'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: theme.colorScheme.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleSmall),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _startUpgrade() {
    final seedPhraseService = ref.read(seedPhraseServiceProvider);
    final mnemonic = seedPhraseService.generateMnemonic();

    setState(() {
      _mnemonic = mnemonic;
      _step = 1;
      _error = null;
      _hasWrittenDown = false;
      _showWords = false;
    });
  }

  Widget _buildSeedPhraseStep(BuildContext context) {
    final theme = Theme.of(context);
    final words = _mnemonic!.split(' ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recovery Phrase'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => _step = 0),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Warning banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: theme.colorScheme.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Write these words down on paper. Never share them with anyone.',
                        style: TextStyle(color: theme.colorScheme.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Words grid
              Expanded(
                child: _showWords
                    ? GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 2.5,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: words.length,
                        itemBuilder: (context, index) {
                          return Container(
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}. ${words[index]}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                          );
                        },
                      )
                    : Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.visibility_off,
                              size: 64,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Words are hidden for security',
                              style: theme.textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                              onPressed: () => setState(() => _showWords = true),
                              icon: const Icon(Icons.visibility),
                              label: const Text('Show Words'),
                            ),
                          ],
                        ),
                      ),
              ),

              if (_showWords) ...[
                // Copy button
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _mnemonic!));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Copied! Paste somewhere safe, then delete.'),
                        duration: Duration(seconds: 3),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy to Clipboard'),
                ),
                const SizedBox(height: 16),

                // Checkbox
                CheckboxListTile(
                  value: _hasWrittenDown,
                  onChanged: (value) => setState(() => _hasWrittenDown = value ?? false),
                  title: const Text('I have written down my recovery phrase'),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 16),
              ],

              // Continue button
              FilledButton(
                onPressed: _hasWrittenDown ? _goToVerify : null,
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _goToVerify() {
    final seedPhraseService = ref.read(seedPhraseServiceProvider);
    setState(() {
      _step = 2;
      _verifyIndices = seedPhraseService.getVerificationIndices(3);
      _verifyAnswers.clear();
    });
  }

  Widget _buildVerifyStep(BuildContext context) {
    final theme = Theme.of(context);
    final _ = _mnemonic!.split(' '); // Words used in UI elements below

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Phrase'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => _step = 1),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Enter the following words from your recovery phrase:',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),

              // Verification fields
              ..._verifyIndices.map((index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Word #${index + 1}',
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      _verifyAnswers[index] = value.trim().toLowerCase();
                    },
                    autocorrect: false,
                    enableSuggestions: false,
                  ),
                );
              }),

              const Spacer(),

              FilledButton(
                onPressed: _verifyPhrase,
                child: const Text('Verify & Complete'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _verifyPhrase() {
    final words = _mnemonic!.split(' ');
    bool allCorrect = true;

    for (final index in _verifyIndices) {
      if (_verifyAnswers[index]?.toLowerCase() != words[index].toLowerCase()) {
        allCorrect = false;
        break;
      }
    }

    if (allCorrect) {
      _completeUpgrade();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('One or more words are incorrect. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildCompletingStep(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isCompleting) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 24),
                Text(
                  'Completing upgrade...',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Setting up secure sync',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ] else if (_error != null) ...[
                Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
                const SizedBox(height: 24),
                Text(
                  'Upgrade Failed',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _completeUpgrade,
                  child: const Text('Retry'),
                ),
              ] else ...[
                const Icon(Icons.check_circle, size: 64, color: Colors.green),
                const SizedBox(height: 24),
                Text(
                  'Upgrade Complete!',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Your vault is now ready for cloud sync',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => context.go('/canvas'),
                  child: const Text('Continue'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _completeUpgrade() async {
    setState(() {
      _step = 3;
      _isCompleting = true;
      _error = null;
    });

    try {
      final seedPhraseService = ref.read(seedPhraseServiceProvider);
      final secureStorage = ref.read(_secureStorageProvider);
      final vaultState = ref.read(vaultStateProvider);
      final syncConfig = ref.read(syncConfigNotifierProvider);
      final deviceInfo = await ref.read(deviceInfoProvider.future);

      // Check vault is unlocked
      if (vaultState is! VaultStateUnlocked) {
        throw Exception('Vault must be unlocked to upgrade');
      }

      // Ensure VRK is available
      final vrk = vaultState.vaultRootKey;
      if (vrk == null) {
        throw Exception('Vault root key is not available');
      }

      // 1. Derive auth keys from the mnemonic
      debugPrint('VaultUpgrade: Deriving auth keys...');
      final authKeyPair = await seedPhraseService.deriveAuthKeysFromMnemonic(_mnemonic!);

      // 2. Encrypt the existing VRK for backup/recovery
      debugPrint('VaultUpgrade: Encrypting VRK backup...');
      final encryptedVrk = await seedPhraseService.encryptVrkForBackup(
        vrk,
        _mnemonic!,
      );

      // 3. Get keySalt and keyVerification from local storage
      final keySalt = await secureStorage.getKdfSalt();
      final keyVerification = await secureStorage.getKeyVerification();

      if (keySalt == null || keyVerification == null) {
        throw Exception('Missing key material for vault registration');
      }

      // 4. Register vault with server
      debugPrint('VaultUpgrade: Registering vault with server...');
      final client = Client(syncConfig.serverUrl)
        ..connectivityMonitor = FlutterConnectivityMonitor();

      try {
        await client.vault.createVault(
          vaultId: vaultState.vaultId,
          keySalt: ByteData.sublistView(keySalt),
          keyVerification: ByteData.sublistView(keyVerification),
          publicKey: ByteData.sublistView(authKeyPair.publicKey),
        );
        debugPrint('VaultUpgrade: Vault registered on server');
      } catch (e) {
        // If vault already exists, that's fine - might be a retry
        if (!e.toString().contains('VAULT_EXISTS')) {
          rethrow;
        }
        debugPrint('VaultUpgrade: Vault already exists on server');
      }

      // 5. Register device with server
      debugPrint('VaultUpgrade: Registering device...');
      try {
        await client.device.registerDevice(
          vaultId: vaultState.vaultId,
          deviceId: vaultState.deviceId,
          deviceName: deviceInfo.deviceName,
          platform: deviceInfo.platform,
        );
        debugPrint('VaultUpgrade: Device registered on server');
      } catch (e) {
        debugPrint('VaultUpgrade: Device registration error: $e');
        // Continue anyway - device might already exist
      }

      client.close();

      // 6. Store the auth private key locally
      await secureStorage.storeAuthPrivateKey(authKeyPair.privateKey);

      // 7. Store the auth public key locally
      await secureStorage.storeAuthPublicKey(authKeyPair.publicKey);

      // 8. Store the encrypted VRK backup
      await secureStorage.storeEncryptedVrkBackup(encryptedVrk);

      // 9. Mark vault as upgraded
      await secureStorage.setVaultUpgraded(true);

      debugPrint('VaultUpgrade: Upgrade complete!');

      setState(() {
        _isCompleting = false;
      });
    } catch (e) {
      debugPrint('VaultUpgrade: Error - $e');
      setState(() {
        _isCompleting = false;
        _error = e.toString();
      });
    }
  }
}
