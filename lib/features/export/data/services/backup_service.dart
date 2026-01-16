import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../encryption/data/services/crypto_service.dart';
import '../../../binder/domain/entities/record_entity.dart';
import '../../../cards/domain/entities/card_entity.dart';
import '../../../life_log/domain/entities/life_log_entry.dart' as life_log;
import '../../domain/entities/export_entities.dart';

/// Service for creating and restoring encrypted backups.
class BackupService {
  final CryptoService _cryptoService;

  BackupService({required CryptoService cryptoService})
      : _cryptoService = cryptoService;

  /// Current backup format version.
  static const int backupVersion = 1;

  /// Magic bytes to identify VaultNBinder backup files.
  static final Uint8List magicBytes = Uint8List.fromList([0x56, 0x4E, 0x42, 0x4B]); // "VNBK"

  /// Create an encrypted backup archive.
  Future<ExportResult> createBackup({
    required List<CardModel> cards,
    required List<RecordModel> records,
    required List<life_log.LifeLogEntryModel> lifeLogEntries,
    required List<CardRecordLinkModel> links,
    required Uint8List vaultRootKey,
    String? customPassword,
    void Function(double progress, String item)? onProgress,
  }) async {
    // Prepare backup data
    onProgress?.call(0.1, 'Preparing data...');

    final backupData = BackupData(
      version: backupVersion,
      createdAt: DateTime.now(),
      cards: cards,
      records: records,
      lifeLogEntries: lifeLogEntries,
      links: links,
    );

    // Serialize to JSON
    onProgress?.call(0.3, 'Serializing...');
    final jsonData = jsonEncode(backupData.toJson());
    final plaintext = Uint8List.fromList(utf8.encode(jsonData));

    // Encrypt
    onProgress?.call(0.5, 'Encrypting...');
    final encryptionKey = customPassword != null
        ? await _deriveKeyFromPassword(customPassword)
        : vaultRootKey;

    final encrypted = await _cryptoService.encryptContent(
      plaintext: plaintext,
      dek: encryptionKey,
    );

    // Build backup file
    onProgress?.call(0.7, 'Building archive...');
    final backupFile = _buildBackupFile(encrypted, customPassword != null);

    // Save to file
    onProgress?.call(0.9, 'Saving...');
    final outputDir = await getApplicationDocumentsDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final filePath = '${outputDir.path}/vaultnbinder_backup_$timestamp.vnbk';

    final file = File(filePath);
    await file.writeAsBytes(backupFile);

    final fileSize = await file.length();

    return ExportResult(
      filePath: filePath,
      fileSize: fileSize,
      type: ExportType.encryptedBackup,
      exportedAt: DateTime.now(),
      recordCount: cards.length + records.length + lifeLogEntries.length,
    );
  }

  /// Restore from an encrypted backup.
  Future<BackupData> restoreBackup({
    required String filePath,
    required Uint8List vaultRootKey,
    String? customPassword,
    void Function(double progress, String item)? onProgress,
  }) async {
    onProgress?.call(0.1, 'Reading file...');

    final file = File(filePath);
    if (!await file.exists()) {
      throw BackupException('Backup file not found');
    }

    final fileData = await file.readAsBytes();

    // Validate magic bytes
    if (fileData.length < 8 ||
        fileData[0] != magicBytes[0] ||
        fileData[1] != magicBytes[1] ||
        fileData[2] != magicBytes[2] ||
        fileData[3] != magicBytes[3]) {
      throw BackupException('Invalid backup file format');
    }

    // Parse header
    final version = fileData[4];
    final hasCustomPassword = fileData[5] == 1;
    // Reserved bytes at 6, 7

    if (version > backupVersion) {
      throw BackupException(
          'Backup was created with a newer version. Please update the app.');
    }

    if (hasCustomPassword && customPassword == null) {
      throw BackupException('This backup requires a password');
    }

    // Extract encrypted data
    final encryptedData = fileData.sublist(8);

    // Decrypt
    onProgress?.call(0.4, 'Decrypting...');
    final decryptionKey = hasCustomPassword
        ? await _deriveKeyFromPassword(customPassword!)
        : vaultRootKey;

    Uint8List plaintext;
    try {
      plaintext = await _cryptoService.decryptContent(
        ciphertext: encryptedData,
        dek: decryptionKey,
      );
    } catch (e) {
      throw BackupException('Decryption failed. Wrong password?');
    }

    // Parse JSON
    onProgress?.call(0.7, 'Parsing data...');
    final jsonString = utf8.decode(plaintext);
    final json = jsonDecode(jsonString) as Map<String, dynamic>;

    onProgress?.call(0.9, 'Restoring...');
    return BackupData.fromJson(json);
  }

  /// Validate a backup file without decrypting.
  Future<BackupInfo> validateBackup(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw BackupException('Backup file not found');
    }

    final fileData = await file.readAsBytes();

    // Validate magic bytes
    if (fileData.length < 8 ||
        fileData[0] != magicBytes[0] ||
        fileData[1] != magicBytes[1] ||
        fileData[2] != magicBytes[2] ||
        fileData[3] != magicBytes[3]) {
      throw BackupException('Invalid backup file format');
    }

    final version = fileData[4];
    final hasCustomPassword = fileData[5] == 1;
    final fileSize = fileData.length;

    return BackupInfo(
      version: version,
      requiresPassword: hasCustomPassword,
      fileSize: fileSize,
    );
  }

  /// Build the backup file with header.
  Uint8List _buildBackupFile(Uint8List encryptedData, bool hasCustomPassword) {
    final builder = BytesBuilder();

    // Magic bytes (4 bytes)
    builder.add(magicBytes);

    // Version (1 byte)
    builder.addByte(backupVersion);

    // Has custom password flag (1 byte)
    builder.addByte(hasCustomPassword ? 1 : 0);

    // Reserved (2 bytes)
    builder.add([0, 0]);

    // Encrypted data
    builder.add(encryptedData);

    return builder.toBytes();
  }

  /// Derive an encryption key from a password.
  Future<Uint8List> _deriveKeyFromPassword(String password) async {
    // Use the crypto service's key derivation
    // For simplicity, we'll use a fixed salt for backup password derivation
    // In production, you'd want to store a random salt in the backup header
    final salt = Uint8List.fromList(
      utf8.encode('VaultNBinder-Backup-Salt-v1'),
    );

    return _cryptoService.deriveKeyFromPasscode(
      passcode: password,
      salt: salt,
    );
  }
}

/// Exception thrown during backup operations.
class BackupException implements Exception {
  final String message;

  BackupException(this.message);

  @override
  String toString() => 'BackupException: $message';
}

/// Information about a backup file.
class BackupInfo {
  final int version;
  final bool requiresPassword;
  final int fileSize;

  const BackupInfo({
    required this.version,
    required this.requiresPassword,
    required this.fileSize,
  });

  String get fileSizeString {
    final kb = fileSize / 1024;
    if (kb >= 1024) {
      return '${(kb / 1024).toStringAsFixed(1)} MB';
    }
    return '${kb.toStringAsFixed(0)} KB';
  }
}

/// Data structure for backup contents.
class BackupData {
  final int version;
  final DateTime createdAt;
  final List<CardModel> cards;
  final List<RecordModel> records;
  final List<life_log.LifeLogEntryModel> lifeLogEntries;
  final List<CardRecordLinkModel> links;

  const BackupData({
    required this.version,
    required this.createdAt,
    required this.cards,
    required this.records,
    required this.lifeLogEntries,
    required this.links,
  });

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'createdAt': createdAt.toIso8601String(),
      'cards': cards.map((c) => _cardToJson(c)).toList(),
      'records': records.map((r) => _recordToJson(r)).toList(),
      'lifeLogEntries': lifeLogEntries.map((e) => _lifeLogEntryToJson(e)).toList(),
      'links': links.map((l) => _linkToJson(l)).toList(),
    };
  }

  factory BackupData.fromJson(Map<String, dynamic> json) {
    return BackupData(
      version: json['version'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      cards: (json['cards'] as List<dynamic>)
          .map((c) => _cardFromJson(c as Map<String, dynamic>))
          .toList(),
      records: (json['records'] as List<dynamic>)
          .map((r) => _recordFromJson(r as Map<String, dynamic>))
          .toList(),
      lifeLogEntries: (json['lifeLogEntries'] as List<dynamic>)
          .map((e) => _lifeLogEntryFromJson(e as Map<String, dynamic>))
          .toList(),
      links: (json['links'] as List<dynamic>)
          .map((l) => _linkFromJson(l as Map<String, dynamic>))
          .toList(),
    );
  }

  // Serialization helpers
  static Map<String, dynamic> _cardToJson(CardModel card) {
    return {
      'id': card.id,
      'content': card.content,
      'cardType': card.cardType.name,
      'filingStatus': card.filingStatus.name,
      'createdAt': card.createdAt.toIso8601String(),
      'updatedAt': card.updatedAt.toIso8601String(),
      'isDeleted': card.isDeleted,
    };
  }

  static CardModel _cardFromJson(Map<String, dynamic> json) {
    return CardModel(
      id: json['id'] as String,
      content: json['content'] as String,
      cardType: CardType.values.firstWhere((t) => t.name == json['cardType']),
      filingStatus: FilingStatus.values.firstWhere((s) => s.name == json['filingStatus']),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isDeleted: json['isDeleted'] as bool? ?? false,
    );
  }

  static Map<String, dynamic> _recordToJson(RecordModel record) {
    return {
      'id': record.id,
      'label': record.label,
      'recordType': record.recordType.name,
      'data': record.data.toJson(),
      'parentId': record.parentId,
      'sortOrder': record.sortOrder,
      'createdAt': record.createdAt.toIso8601String(),
      'updatedAt': record.updatedAt.toIso8601String(),
      'isDeleted': record.isDeleted,
    };
  }

  static RecordModel _recordFromJson(Map<String, dynamic> json) {
    return RecordModel(
      id: json['id'] as String,
      label: json['label'] as String,
      recordType: RecordType.values.firstWhere((t) => t.name == json['recordType']),
      data: RecordData.fromJson(json['data'] as Map<String, dynamic>),
      parentId: json['parentId'] as String?,
      sortOrder: json['sortOrder'] as int? ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isDeleted: json['isDeleted'] as bool? ?? false,
    );
  }

  static Map<String, dynamic> _lifeLogEntryToJson(life_log.LifeLogEntryModel entry) {
    return {
      'id': entry.id,
      'title': entry.title,
      'content': entry.content,
      'entryType': entry.entryType.name,
      'entryDate': entry.entryDate.toIso8601String(),
      'mood': entry.mood?.name,
      'location': entry.location,
      'tags': entry.tags,
      'createdAt': entry.createdAt.toIso8601String(),
      'updatedAt': entry.updatedAt.toIso8601String(),
    };
  }

  static life_log.LifeLogEntryModel _lifeLogEntryFromJson(Map<String, dynamic> json) {
    return life_log.LifeLogEntryModel(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      entryType: life_log.LifeLogEntryType.values.firstWhere((t) => t.name == json['entryType']),
      entryDate: DateTime.parse(json['entryDate'] as String),
      mood: json['mood'] != null
          ? life_log.Mood.values.firstWhere((m) => m.name == json['mood'])
          : null,
      location: json['location'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  static Map<String, dynamic> _linkToJson(CardRecordLinkModel link) {
    return {
      'id': link.id,
      'cardId': link.cardId,
      'recordId': link.recordId,
      'fieldMapping': link.fieldMapping,
      'createdAt': link.createdAt.toIso8601String(),
    };
  }

  static CardRecordLinkModel _linkFromJson(Map<String, dynamic> json) {
    return CardRecordLinkModel(
      id: json['id'] as String,
      cardId: json['cardId'] as String,
      recordId: json['recordId'] as String,
      fieldMapping: json['fieldMapping'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
