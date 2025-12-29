import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../database/daos/filing_suggestions_dao.dart';
import '../../../../database/database.dart';
import '../../../../encryption/data/services/crypto_service.dart';
import '../../../binder/domain/entities/record_entity.dart';
import '../../domain/entities/filing_suggestion_entity.dart';
import '../../domain/repositories/filing_suggestion_repository.dart';

/// Implementation of FilingSuggestionRepository with encryption.
class FilingSuggestionRepositoryImpl implements FilingSuggestionRepository {
  final FilingSuggestionsDao _suggestionsDao;
  final CryptoService _cryptoService;
  final Uint8List _vaultRootKey;

  FilingSuggestionRepositoryImpl({
    required FilingSuggestionsDao suggestionsDao,
    required CryptoService cryptoService,
    required Uint8List vaultRootKey,
  })  : _suggestionsDao = suggestionsDao,
        _cryptoService = cryptoService,
        _vaultRootKey = vaultRootKey;

  @override
  Future<List<FilingSuggestionModel>> getPendingSuggestions() async {
    final rows = await _suggestionsDao.getPendingSuggestions();
    return Future.wait(rows.map(_decryptSuggestion));
  }

  @override
  Future<FilingSuggestionModel?> getSuggestionById(String id) async {
    final row = await _suggestionsDao.getSuggestionById(id);
    if (row == null) return null;
    return _decryptSuggestion(row);
  }

  @override
  Future<List<FilingSuggestionModel>> getSuggestionsForCard(String cardId) async {
    final rows = await _suggestionsDao.getSuggestionsForCard(cardId);
    return Future.wait(rows.map(_decryptSuggestion));
  }

  @override
  Future<FilingSuggestionModel?> getPendingSuggestionForCard(String cardId) async {
    final row = await _suggestionsDao.getPendingSuggestionForCard(cardId);
    if (row == null) return null;
    return _decryptSuggestion(row);
  }

  @override
  Stream<List<FilingSuggestionModel>> watchPendingSuggestions() {
    return _suggestionsDao.watchPendingSuggestions().asyncMap(
          (rows) => Future.wait(rows.map(_decryptSuggestion)),
        );
  }

  @override
  Stream<int> watchPendingSuggestionsCount() {
    return _suggestionsDao.watchPendingSuggestionsCount();
  }

  @override
  Future<FilingSuggestionModel> createSuggestion(
    CreateFilingSuggestionInput input,
  ) async {
    final id = _cryptoService.generateId();
    final now = DateTime.now();

    // Encrypt suggested fields
    final fieldsJson = jsonEncode(input.suggestedFields.toJson());
    final encryptedFields = await _cryptoService.encryptContent(
      plaintext: Uint8List.fromList(utf8.encode(fieldsJson)),
      dek: _vaultRootKey, // Using VRK directly for suggestions (temporary data)
    );

    // Encrypt evidence if provided
    Uint8List? encryptedEvidence;
    if (input.evidence != null) {
      encryptedEvidence = await _cryptoService.encryptContent(
        plaintext: Uint8List.fromList(utf8.encode(input.evidence!)),
        dek: _vaultRootKey,
      );
    }

    final companion = FilingSuggestionsCompanion.insert(
      id: id,
      cardId: input.cardId,
      suggestedRecordType: input.suggestedRecordType.name,
      encryptedSuggestedFields: encryptedFields,
      confidence: input.confidence,
      encryptedEvidence: Value(encryptedEvidence),
      createdAt: now,
    );

    await _suggestionsDao.insertSuggestion(companion);

    return FilingSuggestionModel(
      id: id,
      cardId: input.cardId,
      suggestedRecordType: input.suggestedRecordType,
      suggestedFields: input.suggestedFields,
      confidence: input.confidence,
      evidence: input.evidence,
      status: FilingSuggestionStatus.pending,
      createdAt: now,
    );
  }

  @override
  Future<bool> acceptSuggestion(String id, String targetRecordId) {
    return _suggestionsDao.acceptSuggestion(id, targetRecordId);
  }

  @override
  Future<bool> rejectSuggestion(String id) {
    return _suggestionsDao.rejectSuggestion(id);
  }

  @override
  Future<bool> acceptWithModifications(AcceptSuggestionInput input) {
    return _suggestionsDao.modifySuggestion(
      input.suggestionId,
      input.targetRecordId,
    );
  }

  @override
  Future<int> cleanupOldSuggestions(Duration maxAge) {
    return _suggestionsDao.deleteOldSuggestions(maxAge);
  }

  /// Decrypt a suggestion row into a model.
  Future<FilingSuggestionModel> _decryptSuggestion(FilingSuggestion row) async {
    // Decrypt suggested fields
    final fieldsBytes = await _cryptoService.decryptContent(
      ciphertext: row.encryptedSuggestedFields,
      dek: _vaultRootKey,
    );
    final fieldsJson = jsonDecode(utf8.decode(fieldsBytes)) as Map<String, dynamic>;
    final suggestedFields = SuggestedFields.fromJson(fieldsJson);

    // Decrypt evidence if present
    String? evidence;
    if (row.encryptedEvidence != null) {
      final evidenceBytes = await _cryptoService.decryptContent(
        ciphertext: row.encryptedEvidence!,
        dek: _vaultRootKey,
      );
      evidence = utf8.decode(evidenceBytes);
    }

    // Parse record type
    final recordType = RecordType.values.firstWhere(
      (t) => t.name == row.suggestedRecordType,
      orElse: () => RecordType.custom,
    );

    // Parse status
    final status = FilingSuggestionStatus.values.firstWhere(
      (s) => s.name == row.status,
      orElse: () => FilingSuggestionStatus.pending,
    );

    return FilingSuggestionModel(
      id: row.id,
      cardId: row.cardId,
      suggestedRecordType: recordType,
      suggestedFields: suggestedFields,
      confidence: row.confidence,
      evidence: evidence,
      status: status,
      targetRecordId: row.targetRecordId,
      createdAt: row.createdAt,
      actionedAt: row.actionedAt,
    );
  }
}
