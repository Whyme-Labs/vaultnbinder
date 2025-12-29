import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../database/providers/database_providers.dart';
import '../../../../encryption/providers/crypto_providers.dart';
import '../../../vault/presentation/providers/vault_providers.dart';
import '../../data/repositories/record_repository_impl.dart';
import '../../domain/entities/record_entity.dart';
import '../../domain/repositories/record_repository.dart' hide VaultLockedException;

/// Provider for the RecordRepository.
final recordRepositoryProvider = Provider<RecordRepository>((ref) {
  final recordsDao = ref.watch(recordsDaoProvider);
  final cryptoService = ref.watch(cryptoServiceProvider);
  final vaultRootKey = ref.watch(vaultRootKeyProvider);

  if (vaultRootKey == null) {
    throw VaultLockedException();
  }

  return RecordRepositoryImpl(
    recordsDao: recordsDao,
    cryptoService: cryptoService,
    vaultRootKey: vaultRootKey,
  );
});

/// Provider for watching all records.
final allRecordsProvider = StreamProvider<List<RecordModel>>((ref) {
  final repository = ref.watch(recordRepositoryProvider);
  return repository.watchAllRecords();
});

/// Provider for watching records by type.
final recordsByTypeProvider =
    StreamProvider.family<List<RecordModel>, RecordType>((ref, type) {
  final repository = ref.watch(recordRepositoryProvider);
  return repository.watchRecordsByType(type);
});

/// Provider for getting a single record by ID.
final recordByIdProvider =
    FutureProvider.family<RecordModel?, String>((ref, id) async {
  final repository = ref.watch(recordRepositoryProvider);
  return repository.getRecordById(id);
});

/// Provider for getting records linked to a card.
final recordsLinkedToCardProvider =
    FutureProvider.family<List<RecordModel>, String>((ref, cardId) async {
  final repository = ref.watch(recordRepositoryProvider);
  return repository.getRecordsLinkedToCard(cardId);
});

/// Provider for record counts by type.
final recordCountsByTypeProvider = Provider<Map<RecordType, int>>((ref) {
  final allRecords = ref.watch(allRecordsProvider);
  return allRecords.when(
    data: (records) {
      final counts = <RecordType, int>{};
      for (final type in RecordType.values) {
        counts[type] = records.where((r) => r.recordType == type).length;
      }
      return counts;
    },
    loading: () => {},
    error: (_, __) => {},
  );
});

/// Provider for total record count.
final totalRecordCountProvider = Provider<int>((ref) {
  final allRecords = ref.watch(allRecordsProvider);
  return allRecords.when(
    data: (records) => records.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

/// Notifier for record operations.
class RecordNotifier extends StateNotifier<AsyncValue<void>> {
  final RecordRepository _repository;

  RecordNotifier(this._repository) : super(const AsyncValue.data(null));

  /// Create a new record.
  Future<RecordModel?> createRecord(CreateRecordInput input) async {
    state = const AsyncValue.loading();
    try {
      final record = await _repository.createRecord(input);
      state = const AsyncValue.data(null);
      return record;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  /// Update a record.
  Future<RecordModel?> updateRecord(String id, UpdateRecordInput input) async {
    state = const AsyncValue.loading();
    try {
      final record = await _repository.updateRecord(id, input);
      state = const AsyncValue.data(null);
      return record;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  /// Delete a record.
  Future<bool> deleteRecord(String id) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.deleteRecord(id);
      state = const AsyncValue.data(null);
      return result;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  /// Update record sort order.
  Future<bool> updateSortOrder(String id, int sortOrder) async {
    try {
      return await _repository.updateSortOrder(id, sortOrder);
    } catch (e) {
      return false;
    }
  }

  /// Link a card to a record.
  Future<CardRecordLinkModel?> linkCardToRecord({
    required String cardId,
    required String recordId,
    String? fieldMapping,
  }) async {
    try {
      return await _repository.linkCardToRecord(
        cardId: cardId,
        recordId: recordId,
        fieldMapping: fieldMapping,
      );
    } catch (e) {
      return null;
    }
  }

  /// Unlink a card from a record.
  Future<bool> unlinkCardFromRecord(String linkId) async {
    try {
      return await _repository.unlinkCardFromRecord(linkId);
    } catch (e) {
      return false;
    }
  }
}

/// Provider for record operations notifier.
final recordNotifierProvider =
    StateNotifierProvider<RecordNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(recordRepositoryProvider);
  return RecordNotifier(repository);
});

/// Provider for currently selected record type filter.
final selectedRecordTypeProvider = StateProvider<RecordType?>((ref) => null);

/// Provider for filtered records based on selected type.
final filteredRecordsProvider = Provider<AsyncValue<List<RecordModel>>>((ref) {
  final selectedType = ref.watch(selectedRecordTypeProvider);

  if (selectedType == null) {
    return ref.watch(allRecordsProvider);
  } else {
    return ref.watch(recordsByTypeProvider(selectedType));
  }
});

/// Provider for watching links for a specific record.
final linksForRecordProvider =
    StreamProvider.family<List<CardRecordLinkModel>, String>((ref, recordId) {
  final repository = ref.watch(recordRepositoryProvider);
  return repository.watchLinksForRecord(recordId);
});
