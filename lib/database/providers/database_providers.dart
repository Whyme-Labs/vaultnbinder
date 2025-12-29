import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../encryption/providers/crypto_providers.dart';
import '../../features/vault/presentation/providers/vault_providers.dart';
import '../database.dart';
import '../daos/daos.dart';

/// Provider for the database encryption key.
///
/// Derives a separate key for SQLCipher from the Vault Root Key.
final databaseKeyProvider = FutureProvider<Uint8List?>((ref) async {
  final vaultRootKey = ref.watch(vaultRootKeyProvider);
  if (vaultRootKey == null) return null;

  final cryptoService = ref.read(cryptoServiceProvider);
  return await cryptoService.deriveDatabaseKey(vaultRootKey);
});

/// Provider for the encrypted database.
///
/// The database is only available when the vault is unlocked.
/// It's automatically closed when the vault is locked.
final appDatabaseProvider = FutureProvider<AppDatabase?>((ref) async {
  final dbKey = await ref.watch(databaseKeyProvider.future);
  if (dbKey == null) return null;

  final database = await AppDatabase.open(encryptionKey: dbKey.toList());

  // Close database when provider is disposed
  ref.onDispose(() async {
    await database.close();
  });

  return database;
});

/// Provider that throws if database is not available.
///
/// Use this when you need the database and want to fail
/// if the vault is locked.
final requireDatabaseProvider = Provider<AppDatabase>((ref) {
  final dbAsync = ref.watch(appDatabaseProvider);
  return dbAsync.when(
    data: (db) {
      if (db == null) {
        throw VaultLockedException();
      }
      return db;
    },
    error: (e, st) => throw e,
    loading: () => throw DatabaseNotReadyException(),
  );
});

// ============================================================
// DAO PROVIDERS
// ============================================================

/// Provider for CardsDao.
final cardsDaoProvider = Provider<CardsDao>((ref) {
  final db = ref.watch(requireDatabaseProvider);
  return CardsDao(db);
});

/// Provider for RecordsDao.
final recordsDaoProvider = Provider<RecordsDao>((ref) {
  final db = ref.watch(requireDatabaseProvider);
  return RecordsDao(db);
});

/// Provider for AttachmentsDao.
final attachmentsDaoProvider = Provider<AttachmentsDao>((ref) {
  final db = ref.watch(requireDatabaseProvider);
  return AttachmentsDao(db);
});

/// Provider for LifeLogDao.
final lifeLogDaoProvider = Provider<LifeLogDao>((ref) {
  final db = ref.watch(requireDatabaseProvider);
  return LifeLogDao(db);
});

/// Provider for FilingSuggestionsDao.
final filingSuggestionsDaoProvider = Provider<FilingSuggestionsDao>((ref) {
  final db = ref.watch(requireDatabaseProvider);
  return FilingSuggestionsDao(db);
});

/// Provider for SyncDao.
final syncDaoProvider = Provider<SyncDao>((ref) {
  final db = ref.watch(requireDatabaseProvider);
  return SyncDao(db);
});

// ============================================================
// EXCEPTIONS
// ============================================================

/// Exception thrown when vault is locked.
class VaultLockedException implements Exception {
  @override
  String toString() => 'VaultLockedException: Vault is locked';
}

/// Exception thrown when database is not ready yet.
class DatabaseNotReadyException implements Exception {
  @override
  String toString() => 'DatabaseNotReadyException: Database is still loading';
}
