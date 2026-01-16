import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../domain/entities/vault.dart';
import '../providers/vault_providers.dart';
import '../widgets/passcode_input.dart';

/// Screen for unlocking an existing vault.
/// Heritage Archive design - warm, premium, distinctive.
class VaultUnlockScreen extends ConsumerStatefulWidget {
  const VaultUnlockScreen({super.key});

  @override
  ConsumerState<VaultUnlockScreen> createState() => _VaultUnlockScreenState();
}

class _VaultUnlockScreenState extends ConsumerState<VaultUnlockScreen>
    with SingleTickerProviderStateMixin {
  final _passcodeController = TextEditingController();
  String? _error;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppDurations.slow,
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();

    // Attempt biometric unlock on screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _attemptBiometricUnlock();
    });
  }

  @override
  void dispose() {
    _passcodeController.dispose();
    _animationController.dispose();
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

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

    // Colors
    final backgroundColor = isDark ? ArchiveColors.deepArchive : ArchiveColors.archiveCream;
    final textColor = isDark ? ArchiveColors.creamText : ArchiveColors.vaultBlack;
    final mutedColor = isDark ? ArchiveColors.fadedText : ArchiveColors.vaultBlack.withAlpha(153);
    final brassColor = isDark ? ArchiveColors.agedBrass : ArchiveColors.brass;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.comfortable),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(flex: 2),

                  // Vault seal icon
                  _buildVaultSeal(isDark, brassColor),

                  const SizedBox(height: Spacing.spacious),

                  // Title with serif typography
                  Text(
                    'VaultNBinder',
                    style: AppTypography.display(color: textColor),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: Spacing.compact),
                  Text(
                    'Your secure archive awaits',
                    style: AppTypography.bodyLarge(color: mutedColor),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: Spacing.dramatic),

                  // Passcode input
                  PasscodeInput(
                    controller: _passcodeController,
                    label: 'Passcode',
                    onSubmitted: (_) => _unlock(),
                    autofocus: !biometricsEnabled,
                  ),

                  // Error message
                  AnimatedSize(
                    duration: AppDurations.quick,
                    child: _error != null
                        ? Padding(
                            padding: const EdgeInsets.only(top: Spacing.base),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                PhosphorIcon(
                                  PhosphorIconsRegular.warning,
                                  size: 16,
                                  color: ArchiveColors.archiveRed,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _error!,
                                  style: AppTypography.bodyMedium(
                                    color: ArchiveColors.archiveRed,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),

                  const SizedBox(height: Spacing.comfortable),

                  // Unlock button - Brass accent
                  _buildUnlockButton(isLoading, brassColor, isDark),

                  // Biometric button
                  if (biometricsEnabled) ...[
                    const SizedBox(height: Spacing.base),
                    _buildBiometricButton(isLoading, brassColor, isDark),
                  ],

                  const Spacer(flex: 3),

                  // Reset option - subtle at bottom
                  Center(
                    child: TextButton(
                      onPressed: () => _showResetDialog(context),
                      child: Text(
                        'Forgot passcode?',
                        style: AppTypography.bodyMedium(
                          color: ArchiveColors.archiveRed.withAlpha(178),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: Spacing.comfortable),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVaultSeal(bool isDark, Color brassColor) {
    final outerColor = isDark ? ArchiveColors.wornLeather : ArchiveColors.parchment;
    final innerColor = isDark ? ArchiveColors.nightParchment : ArchiveColors.archiveCream;

    return Center(
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: outerColor,
          border: Border.all(
            color: brassColor.withAlpha(76),
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: brassColor.withAlpha(30),
              blurRadius: 24,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: innerColor,
              border: Border.all(
                color: brassColor.withAlpha(50),
                width: 2,
              ),
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsFill.lockKey,
                size: 36,
                color: brassColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUnlockButton(bool isLoading, Color brassColor, bool isDark) {
    return SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: isLoading ? null : _unlock,
        style: FilledButton.styleFrom(
          backgroundColor: brassColor,
          foregroundColor: isDark ? ArchiveColors.deepArchive : ArchiveColors.vaultBlack,
          shape: RoundedRectangleBorder(
            borderRadius: Radii.buttonRadius,
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation(
                    isDark ? ArchiveColors.deepArchive : ArchiveColors.vaultBlack,
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const PhosphorIcon(PhosphorIconsRegular.lockOpen, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Unlock',
                    style: AppTypography.sans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildBiometricButton(bool isLoading, Color brassColor, bool isDark) {
    final borderColor = brassColor.withAlpha(178);
    final textColor = brassColor;

    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: isLoading
            ? null
            : () {
                ref.read(vaultStateProvider.notifier).unlockWithBiometrics();
              },
        style: OutlinedButton.styleFrom(
          foregroundColor: textColor,
          side: BorderSide(color: borderColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: Radii.buttonRadius,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PhosphorIcon(PhosphorIconsRegular.fingerprint, size: 22, color: textColor),
            const SizedBox(width: 8),
            Text(
              'Use Biometrics',
              style: AppTypography.sans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ],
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
        title: Row(
          children: [
            PhosphorIcon(
              PhosphorIconsRegular.warning,
              size: 24,
              color: ArchiveColors.archiveRed,
            ),
            const SizedBox(width: 12),
            const Text('Reset Vault?'),
          ],
        ),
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
              backgroundColor: ArchiveColors.archiveRed,
              foregroundColor: Colors.white,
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
