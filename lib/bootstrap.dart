import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bootstrap the application.
///
/// Initializes all required services before the app starts.
Future<ProviderContainer> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Create the provider container
  final container = ProviderContainer();

  return container;
}
