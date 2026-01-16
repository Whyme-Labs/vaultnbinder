// Test configuration for golden tests
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:google_fonts/google_fonts.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Prevent google_fonts from making network requests during tests
  GoogleFonts.config.allowRuntimeFetching = false;

  // Load fonts for golden tests (using default fonts)
  await loadAppFonts();

  return testMain();
}
