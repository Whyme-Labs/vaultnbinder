import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../database/daos/life_log_dao.dart';
import '../../../../database/database.dart';
import '../../../../encryption/data/services/crypto_service.dart';
import '../../domain/entities/life_log_entry.dart';
import '../../domain/repositories/life_log_repository.dart';

/// Implementation of LifeLogRepository with encryption.
class LifeLogRepositoryImpl implements LifeLogRepository {
  final LifeLogDao _lifeLogDao;
  final CryptoService _cryptoService;
  final Uint8List _vaultRootKey;

  LifeLogRepositoryImpl({
    required LifeLogDao lifeLogDao,
    required CryptoService cryptoService,
    required Uint8List vaultRootKey,
  })  : _lifeLogDao = lifeLogDao,
        _cryptoService = cryptoService,
        _vaultRootKey = vaultRootKey;

  @override
  Future<List<LifeLogEntryModel>> getAllEntries() async {
    final rows = await _lifeLogDao.getAllEntries();
    return Future.wait(rows.map(_decryptEntry));
  }

  @override
  Future<LifeLogEntryModel?> getEntryById(String id) async {
    final row = await _lifeLogDao.getEntryById(id);
    if (row == null) return null;
    return _decryptEntry(row);
  }

  @override
  Future<List<LifeLogEntryModel>> getEntriesForDate(DateTime date) async {
    final rows = await _lifeLogDao.getEntriesForDate(date);
    return Future.wait(rows.map(_decryptEntry));
  }

  @override
  Future<List<LifeLogEntryModel>> getEntriesByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final rows = await _lifeLogDao.getEntriesByDateRange(start, end);
    return Future.wait(rows.map(_decryptEntry));
  }

  @override
  Future<List<LifeLogEntryModel>> getEntriesForMonth(int year, int month) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);
    return getEntriesByDateRange(start, end);
  }

  @override
  Future<List<LifeLogEntryModel>> getEntriesByType(LifeLogEntryType type) async {
    final rows = await _lifeLogDao.getEntriesByType(type.name);
    return Future.wait(rows.map(_decryptEntry));
  }

  @override
  Future<List<LifeLogEntryModel>> getEntriesByMood(Mood mood) async {
    final rows = await _lifeLogDao.getEntriesByMood(mood.name);
    return Future.wait(rows.map(_decryptEntry));
  }

  @override
  Stream<List<LifeLogEntryModel>> watchAllEntries() {
    return _lifeLogDao.watchAllEntries().asyncMap(
          (rows) => Future.wait(rows.map(_decryptEntry)),
        );
  }

  @override
  Stream<List<LifeLogEntryModel>> watchEntriesForMonth(int year, int month) {
    return _lifeLogDao.watchEntriesForMonth(year, month).asyncMap(
          (rows) => Future.wait(rows.map(_decryptEntry)),
        );
  }

  @override
  Future<LifeLogEntryModel> createEntry(CreateLifeLogEntryInput input) async {
    final id = _cryptoService.generateId();
    final now = DateTime.now();

    // Generate DEK for this entry
    final dek = _cryptoService.generateDek();

    // Encrypt title
    final encryptedTitle = await _cryptoService.encryptContent(
      plaintext: Uint8List.fromList(utf8.encode(input.title)),
      dek: dek,
    );

    // Encrypt content
    final encryptedContent = await _cryptoService.encryptContent(
      plaintext: Uint8List.fromList(utf8.encode(input.content)),
      dek: dek,
    );

    // Encrypt location if provided
    Uint8List? encryptedLocation;
    if (input.location != null && input.location!.isNotEmpty) {
      encryptedLocation = await _cryptoService.encryptContent(
        plaintext: Uint8List.fromList(utf8.encode(input.location!)),
        dek: dek,
      );
    }

    // Encrypt DEK with VRK
    final encryptedDek = await _cryptoService.encryptDek(
      dek: dek,
      vaultRootKey: _vaultRootKey,
    );

    // Convert tags to comma-separated string
    final tagsString = input.tags.isNotEmpty ? input.tags.join(',') : null;

    // Insert into database
    final companion = LifeLogEntriesCompanion.insert(
      id: id,
      entryDate: input.entryDate,
      entryType: Value(input.entryType.name),
      encryptedTitle: encryptedTitle,
      encryptedContent: encryptedContent,
      encryptedDek: encryptedDek,
      encryptedLocation: Value(encryptedLocation),
      mood: Value(input.mood?.name),
      tags: Value(tagsString),
      createdAt: now,
      updatedAt: now,
    );

    await _lifeLogDao.insertEntry(companion);

    return LifeLogEntryModel(
      id: id,
      entryDate: input.entryDate,
      entryType: input.entryType,
      title: input.title,
      content: input.content,
      location: input.location,
      mood: input.mood,
      tags: input.tags,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  Future<LifeLogEntryModel?> updateEntry(
    String id,
    UpdateLifeLogEntryInput input,
  ) async {
    final existing = await _lifeLogDao.getEntryById(id);
    if (existing == null) return null;

    // Decrypt DEK to re-encrypt fields
    final dek = await _cryptoService.decryptDek(
      encryptedDek: existing.encryptedDek,
      vaultRootKey: _vaultRootKey,
    );

    // Encrypt updated fields
    Uint8List? newEncryptedTitle;
    if (input.title != null) {
      newEncryptedTitle = await _cryptoService.encryptContent(
        plaintext: Uint8List.fromList(utf8.encode(input.title!)),
        dek: dek,
      );
    }

    Uint8List? newEncryptedContent;
    if (input.content != null) {
      newEncryptedContent = await _cryptoService.encryptContent(
        plaintext: Uint8List.fromList(utf8.encode(input.content!)),
        dek: dek,
      );
    }

    Uint8List? newEncryptedLocation;
    if (input.location != null) {
      if (input.location!.isNotEmpty) {
        newEncryptedLocation = await _cryptoService.encryptContent(
          plaintext: Uint8List.fromList(utf8.encode(input.location!)),
          dek: dek,
        );
      }
    }

    // Convert tags to comma-separated string
    String? tagsString;
    if (input.tags != null) {
      tagsString = input.tags!.isNotEmpty ? input.tags!.join(',') : null;
    }

    final companion = LifeLogEntriesCompanion(
      entryDate: input.entryDate != null
          ? Value(input.entryDate!)
          : const Value.absent(),
      entryType: input.entryType != null
          ? Value(input.entryType!.name)
          : const Value.absent(),
      encryptedTitle: newEncryptedTitle != null
          ? Value(newEncryptedTitle)
          : const Value.absent(),
      encryptedContent: newEncryptedContent != null
          ? Value(newEncryptedContent)
          : const Value.absent(),
      encryptedLocation: input.location != null
          ? Value(newEncryptedLocation)
          : const Value.absent(),
      mood: input.mood != null ? Value(input.mood!.name) : const Value.absent(),
      tags: input.tags != null ? Value(tagsString) : const Value.absent(),
      updatedAt: Value(DateTime.now()),
    );

    await _lifeLogDao.updateEntry(id, companion);
    return getEntryById(id);
  }

  @override
  Future<bool> deleteEntry(String id) {
    return _lifeLogDao.deleteEntry(id);
  }

  @override
  Future<List<DateTime>> getMonthsWithEntries() {
    return _lifeLogDao.getMonthsWithEntries();
  }

  @override
  Future<Map<DateTime, int>> getEntryCountsByDate(int year, int month) async {
    final entries = await getEntriesForMonth(year, month);
    final counts = <DateTime, int>{};

    for (final entry in entries) {
      final dateOnly = DateTime(
        entry.entryDate.year,
        entry.entryDate.month,
        entry.entryDate.day,
      );
      counts[dateOnly] = (counts[dateOnly] ?? 0) + 1;
    }

    return counts;
  }

  /// Decrypt an entry row into a model.
  Future<LifeLogEntryModel> _decryptEntry(LifeLogEntry row) async {
    // Decrypt DEK
    final dek = await _cryptoService.decryptDek(
      encryptedDek: row.encryptedDek,
      vaultRootKey: _vaultRootKey,
    );

    // Decrypt title
    final titleBytes = await _cryptoService.decryptContent(
      ciphertext: row.encryptedTitle,
      dek: dek,
    );
    final title = utf8.decode(titleBytes);

    // Decrypt content
    final contentBytes = await _cryptoService.decryptContent(
      ciphertext: row.encryptedContent,
      dek: dek,
    );
    final content = utf8.decode(contentBytes);

    // Decrypt location if present
    String? location;
    if (row.encryptedLocation != null) {
      final locationBytes = await _cryptoService.decryptContent(
        ciphertext: row.encryptedLocation!,
        dek: dek,
      );
      location = utf8.decode(locationBytes);
    }

    // Parse entry type
    final entryType = LifeLogEntryType.values.firstWhere(
      (t) => t.name == row.entryType,
      orElse: () => LifeLogEntryType.diary,
    );

    // Parse mood
    Mood? mood;
    if (row.mood != null) {
      mood = Mood.values.where((m) => m.name == row.mood).firstOrNull;
    }

    // Parse tags
    final tags = row.tags?.split(',').where((t) => t.isNotEmpty).toList() ?? [];

    return LifeLogEntryModel(
      id: row.id,
      entryDate: row.entryDate,
      entryType: entryType,
      title: title,
      content: content,
      location: location,
      mood: mood,
      tags: tags,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
