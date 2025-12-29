import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../encryption/providers/crypto_providers.dart';

/// Key for storing onboarding completion status.
const _onboardingCompleteKey = 'onboarding_complete';

/// Provider for onboarding completion status.
final onboardingCompleteProvider =
    StateNotifierProvider<OnboardingNotifier, AsyncValue<bool>>((ref) {
  final secureStorage = ref.watch(secureStorageServiceProvider);
  return OnboardingNotifier(secureStorage);
});

/// Notifier for onboarding completion status.
class OnboardingNotifier extends StateNotifier<AsyncValue<bool>> {
  final dynamic _secureStorage;

  OnboardingNotifier(this._secureStorage)
      : super(const AsyncValue.loading()) {
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    try {
      final value = await _secureStorage.read(_onboardingCompleteKey);
      state = AsyncValue.data(value == 'true');
    } catch (e) {
      state = const AsyncValue.data(false);
    }
  }

  Future<void> markComplete() async {
    try {
      await _secureStorage.write(_onboardingCompleteKey, 'true');
      state = const AsyncValue.data(true);
    } catch (e) {
      // Silently fail - user will see onboarding again
    }
  }

  Future<void> reset() async {
    try {
      await _secureStorage.delete(_onboardingCompleteKey);
      state = const AsyncValue.data(false);
    } catch (e) {
      // Silently fail
    }
  }
}

/// Provider for whether to show onboarding.
final showOnboardingProvider = Provider<bool>((ref) {
  final onboardingComplete = ref.watch(onboardingCompleteProvider);
  return onboardingComplete.when(
    data: (complete) => !complete,
    loading: () => false, // Don't show while loading
    error: (_, __) => false, // Don't show on error
  );
});
