import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../database/database.dart';
import '../../../../database/daos/records_dao.dart';
import '../../../../encryption/data/services/crypto_service.dart';
import '../../domain/entities/record_entity.dart';
import '../../domain/repositories/record_repository.dart';

/// Implementation of RecordRepository with encryption.
class RecordRepositoryImpl implements RecordRepository {
  final RecordsDao _recordsDao;
  final CryptoService _cryptoService;
  final Uint8List _vaultRootKey;
  final _uuid = const Uuid();

  RecordRepositoryImpl({
    required RecordsDao recordsDao,
    required CryptoService cryptoService,
    required Uint8List vaultRootKey,
  })  : _recordsDao = recordsDao,
        _cryptoService = cryptoService,
        _vaultRootKey = vaultRootKey;

  // ============================================================
  // ENCRYPTION HELPERS
  // ============================================================

  /// Generate a new DEK and encrypt record data.
  Future<({Uint8List encryptedData, Uint8List encryptedDek})> _encryptRecordData(
    RecordData data,
  ) async {
    // Generate a new DEK for this record
    final dek = _cryptoService.generateDek();

    // Serialize data to JSON
    final jsonData = jsonEncode(data.toJson());
    final plaintext = utf8.encode(jsonData);

    // Encrypt data with DEK
    final encryptedData = await _cryptoService.encryptContent(
      plaintext: Uint8List.fromList(plaintext),
      dek: dek,
    );

    // Wrap DEK with VRK
    final encryptedDek = await _cryptoService.encryptDek(
      dek: dek,
      vaultRootKey: _vaultRootKey,
    );

    return (encryptedData: encryptedData, encryptedDek: encryptedDek);
  }

  /// Decrypt record data using the wrapped DEK.
  Future<RecordData> _decryptRecordData(
    Uint8List encryptedData,
    Uint8List encryptedDek,
  ) async {
    // Unwrap DEK with VRK
    final dek = await _cryptoService.decryptDek(
      encryptedDek: encryptedDek,
      vaultRootKey: _vaultRootKey,
    );

    // Decrypt data
    final plaintext = await _cryptoService.decryptContent(
      ciphertext: encryptedData,
      dek: dek,
    );

    // Parse JSON
    final jsonData = utf8.decode(plaintext);
    final json = jsonDecode(jsonData) as Map<String, dynamic>;

    return RecordData.fromJson(json);
  }

  /// Convert database Record to domain RecordModel.
  Future<RecordModel> _toRecordModel(Record record) async {
    final data = await _decryptRecordData(
      record.encryptedData,
      record.encryptedDek,
    );

    return RecordModel(
      id: record.id,
      label: record.label,
      recordType: _parseRecordType(record.recordType),
      data: data,
      parentId: record.parentId,
      sortOrder: record.sortOrder,
      createdAt: record.createdAt,
      updatedAt: record.updatedAt,
      isDeleted: record.isDeleted,
    );
  }

  RecordType _parseRecordType(String type) {
    return RecordType.values.firstWhere(
      (e) => e.name == type,
      orElse: () => RecordType.custom,
    );
  }

  // ============================================================
  // CRUD OPERATIONS
  // ============================================================

  @override
  Future<List<RecordModel>> getAllRecords() async {
    final records = await _recordsDao.getAllRecords();
    return Future.wait(records.map(_toRecordModel));
  }

  @override
  Future<RecordModel?> getRecordById(String id) async {
    final record = await _recordsDao.getRecordById(id);
    if (record == null) return null;
    return _toRecordModel(record);
  }

  @override
  Future<List<RecordModel>> getRecordsByType(RecordType type) async {
    final records = await _recordsDao.getRecordsByType(type.name);
    return Future.wait(records.map(_toRecordModel));
  }

  @override
  Future<List<RecordModel>> getChildRecords(String parentId) async {
    final records = await _recordsDao.getChildRecords(parentId);
    return Future.wait(records.map(_toRecordModel));
  }

  @override
  Future<List<RecordModel>> getTopLevelRecords() async {
    final records = await _recordsDao.getTopLevelRecords();
    return Future.wait(records.map(_toRecordModel));
  }

  @override
  Stream<List<RecordModel>> watchAllRecords() {
    return _recordsDao.watchAllRecords().asyncMap((records) async {
      return Future.wait(records.map(_toRecordModel));
    });
  }

  @override
  Stream<List<RecordModel>> watchRecordsByType(RecordType type) {
    return _recordsDao.watchRecordsByType(type.name).asyncMap((records) async {
      return Future.wait(records.map(_toRecordModel));
    });
  }

  @override
  Future<RecordModel> createRecord(CreateRecordInput input) async {
    final id = _uuid.v4();
    final now = DateTime.now();

    // Encrypt the record data
    final encrypted = await _encryptRecordData(input.data);

    // Insert into database
    await _recordsDao.insertRecord(RecordsCompanion(
      id: Value(id),
      recordType: Value(input.recordType.name),
      label: Value(input.label),
      encryptedData: Value(encrypted.encryptedData),
      encryptedDek: Value(encrypted.encryptedDek),
      parentId: Value(input.parentId),
      sortOrder: const Value(0),
      createdAt: Value(now),
      updatedAt: Value(now),
    ));

    return RecordModel(
      id: id,
      label: input.label,
      recordType: input.recordType,
      data: input.data,
      parentId: input.parentId,
      sortOrder: 0,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  Future<RecordModel?> updateRecord(String id, UpdateRecordInput input) async {
    final existing = await _recordsDao.getRecordById(id);
    if (existing == null) return null;

    final now = DateTime.now();
    var companion = RecordsCompanion(
      updatedAt: Value(now),
    );

    // Update label if provided
    if (input.label != null) {
      companion = companion.copyWith(label: Value(input.label!));
    }

    // Update parent if provided
    if (input.parentId != null) {
      companion = companion.copyWith(parentId: Value(input.parentId));
    }

    // Update sort order if provided
    if (input.sortOrder != null) {
      companion = companion.copyWith(sortOrder: Value(input.sortOrder!));
    }

    // Update data if provided (requires re-encryption)
    if (input.data != null) {
      final encrypted = await _encryptRecordData(input.data!);
      companion = companion.copyWith(
        encryptedData: Value(encrypted.encryptedData),
        encryptedDek: Value(encrypted.encryptedDek),
      );
    }

    await _recordsDao.updateRecord(id, companion);

    // Fetch and return updated record
    return getRecordById(id);
  }

  @override
  Future<bool> deleteRecord(String id) {
    return _recordsDao.deleteRecord(id);
  }

  @override
  Future<bool> updateSortOrder(String id, int sortOrder) {
    return _recordsDao.updateSortOrder(id, sortOrder);
  }

  // ============================================================
  // CARD-RECORD LINKS
  // ============================================================

  @override
  Future<List<RecordModel>> getRecordsLinkedToCard(String cardId) async {
    final records = await _recordsDao.getRecordsLinkedToCard(cardId);
    return Future.wait(records.map(_toRecordModel));
  }

  @override
  Future<List<String>> getCardIdsLinkedToRecord(String recordId) async {
    final links = await _recordsDao.getLinksForRecord(recordId);
    return links.map((l) => l.cardId).toList();
  }

  @override
  Future<CardRecordLinkModel> linkCardToRecord({
    required String cardId,
    required String recordId,
    String? fieldMapping,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();

    await _recordsDao.insertLink(CardRecordLinksCompanion(
      id: Value(id),
      cardId: Value(cardId),
      recordId: Value(recordId),
      linkType: const Value('filed_to'),
      createdAt: Value(now),
    ));

    return CardRecordLinkModel(
      id: id,
      cardId: cardId,
      recordId: recordId,
      fieldMapping: fieldMapping, // Store in domain model only for now
      createdAt: now,
    );
  }

  @override
  Future<bool> unlinkCardFromRecord(String linkId) async {
    final deleted = await _recordsDao.deleteLink(linkId);
    return deleted > 0;
  }

  @override
  Future<int> unlinkAllCardsFromRecord(String recordId) {
    return _recordsDao.deleteLinksForRecord(recordId);
  }

  @override
  Stream<List<CardRecordLinkModel>> watchLinksForRecord(String recordId) {
    return _recordsDao.watchLinksForRecord(recordId).map((links) {
      return links
          .map((l) => CardRecordLinkModel(
                id: l.id,
                cardId: l.cardId,
                recordId: l.recordId,
                fieldMapping: null, // Not stored in DB, would need encrypted metadata
                createdAt: l.createdAt,
              ))
          .toList();
    });
  }
}
