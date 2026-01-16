import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ai/presentation/providers/ai_providers.dart';

/// Bootstrap the application.
///
/// Initializes all required services before the app starts.
Future<ProviderContainer> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Create the provider container
  final container = ProviderContainer();

  // Initialize AI model in background (don't await - let app start immediately)
  _initializeAI(container);

  return container;
}

/// Initialize AI model in background.
/// This checks if model is installed and loads it if so.
void _initializeAI(ProviderContainer container) {
  // Run async without blocking app startup
  Future.microtask(() async {
    try {
      debugPrint('Bootstrap: Initializing AI model...');
      await container.read(aIModelNotifierProvider.notifier).initialize();
      debugPrint('Bootstrap: AI initialization complete');
    } catch (e) {
      debugPrint('Bootstrap: AI initialization failed: $e');
      // Non-fatal - app works without AI
    }
  });
}
