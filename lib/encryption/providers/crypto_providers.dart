import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/services/crypto_service.dart';
import '../data/services/secure_storage_service.dart';
import '../data/services/seed_phrase_service.dart';

/// Provider for the CryptoService.
final cryptoServiceProvider = Provider<CryptoService>((ref) {
  return CryptoService();
});

/// Provider for the SecureStorageService.
final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

/// Provider for the SeedPhraseService.
final seedPhraseServiceProvider = Provider<SeedPhraseService>((ref) {
  return SeedPhraseService();
});
