import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Key for storing onboarding completion status.
const _onboardingCompleteKey = 'onboarding_complete';

/// Provider for SharedPreferences instance.
final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

/// Provider for onboarding completion status.
final onboardingCompleteProvider =
    StateNotifierProvider<OnboardingNotifier, AsyncValue<bool>>((ref) {
  return OnboardingNotifier(ref);
});

/// Notifier for onboarding completion status.
class OnboardingNotifier extends StateNotifier<AsyncValue<bool>> {
  // ignore: unused_field
  final Ref _ref;

  OnboardingNotifier(this._ref) : super(const AsyncValue.loading()) {
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final value = prefs.getBool(_onboardingCompleteKey) ?? false;
      state = AsyncValue.data(value);
      debugPrint('Onboarding status loaded: $value');
    } catch (e) {
      debugPrint('Error loading onboarding status: $e');
      state = const AsyncValue.data(false);
    }
  }

  Future<void> markComplete() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingCompleteKey, true);
      debugPrint('Onboarding marked complete (persisted)');
    } catch (e) {
      debugPrint('Error persisting onboarding status: $e');
    }
    // Always update state to allow navigation
    state = const AsyncValue.data(true);
    debugPrint('Onboarding state set to complete');
  }

  Future<void> reset() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_onboardingCompleteKey);
      state = const AsyncValue.data(false);
      debugPrint('Onboarding reset');
    } catch (e) {
      debugPrint('Error resetting onboarding: $e');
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
