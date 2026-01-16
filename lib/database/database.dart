import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:uuid/uuid.dart';

import 'tables/tables.dart';

part 'database.g.dart';

/// Main Drift database with SQLCipher encryption.
///
/// All data is stored encrypted at rest using SQLCipher.
/// The encryption key is derived from the Vault Root Key.
@DriftDatabase(
  tables: [
    Cards,
    Records,
    Attachments,
    CardRecordLinks,
    CanvasPositions,
    FilingSuggestions,
    LifeLogEntries,
    SyncMetadata,
    PendingChanges,
    SyncState,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase._(super.e);

  /// Open the database with SQLCipher encryption.
  ///
  /// [encryptionKey] should be a 32-byte key derived from VRK.
  static Future<AppDatabase> open({
    required List<int> encryptionKey,
    String? dbName,
  }) async {
    final dbPath = await _getDatabasePath(dbName ?? 'vaultnbinder.db');

    // Apply SQLCipher workaround for Android
    await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();

    // Open SQLite with SQLCipher
    final db = sqlite3.open(dbPath);

    // Apply encryption key
    final keyHex = encryptionKey
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    db.execute("PRAGMA key = \"x'$keyHex'\";");

    // Recommended SQLCipher settings
    db.execute('PRAGMA cipher_page_size = 4096;');
    db.execute('PRAGMA kdf_iter = 256000;');
    db.execute('PRAGMA cipher_hmac_algorithm = HMAC_SHA512;');
    db.execute('PRAGMA cipher_kdf_algorithm = PBKDF2_HMAC_SHA512;');

    final database = AppDatabase._(
      NativeDatabase.opened(db),
    );

    return database;
  }

  /// Open an in-memory database for testing (unencrypted).
  static AppDatabase inMemory() {
    return AppDatabase._(
      NativeDatabase.memory(),
    );
  }

  static Future<String> _getDatabasePath(String dbName) async {
    if (Platform.isAndroid || Platform.isIOS) {
      final appDir = await getApplicationDocumentsDirectory();
      return p.join(appDir.path, dbName);
    } else if (Platform.isMacOS || Platform.isLinux || Platform.isWindows) {
      final appDir = await getApplicationSupportDirectory();
      final dbDir = Directory(p.join(appDir.path, 'VaultNBinder'));
      if (!await dbDir.exists()) {
        await dbDir.create(recursive: true);
      }
      return p.join(dbDir.path, dbName);
    }
    // Fallback
    final appDir = await getApplicationDocumentsDirectory();
    return p.join(appDir.path, dbName);
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Migration from version 1 to 2: Add life log fields to cards table
        if (from < 2) {
          await _migrateV1ToV2(m);
        }
      },
      beforeOpen: (details) async {
        // Enable foreign keys
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }

  /// Migration v1 -> v2: Add life log fields to cards table.
  ///
  /// This allows cards to optionally be "logged" in the life log view.
  /// Also migrates existing life_log_entries to cards.
  Future<void> _migrateV1ToV2(Migrator m) async {
    // Add new nullable columns to cards table
    await customStatement(
        'ALTER TABLE cards ADD COLUMN logged_at INTEGER NULL');
    await customStatement(
        'ALTER TABLE cards ADD COLUMN encrypted_log_title BLOB NULL');
    await customStatement(
        'ALTER TABLE cards ADD COLUMN encrypted_location BLOB NULL');
    await customStatement('ALTER TABLE cards ADD COLUMN mood TEXT NULL');
    await customStatement('ALTER TABLE cards ADD COLUMN tags TEXT NULL');
    await customStatement(
        'ALTER TABLE cards ADD COLUMN log_category TEXT NULL');

    // Migrate existing life_log_entries to cards
    await _migrateLifeLogEntriesToCards();
  }

  /// Migrate existing life_log_entries to cards with life log fields set.
  ///
  /// Each life log entry becomes a card with:
  /// - loggedAt = entryDate
  /// - encryptedLogTitle = encryptedTitle
  /// - logCategory = entryType
  /// - Content and DEK are copied
  Future<void> _migrateLifeLogEntriesToCards() async {
    final uuid = const Uuid();

    // Read all non-deleted life log entries
    final entries = await customSelect(
      '''
      SELECT id, entry_date, entry_type, encrypted_title, encrypted_content,
             encrypted_dek, encrypted_location, mood, tags, created_at, updated_at
      FROM life_log_entries
      WHERE is_deleted = 0
      ''',
    ).get();

    // Insert each entry as a card
    for (final entry in entries) {
      final cardId = uuid.v4();
      final entryDate = entry.read<int>('entry_date');
      final entryType = entry.read<String>('entry_type');
      final encryptedContent = entry.read<Uint8List>('encrypted_content');
      final encryptedDek = entry.read<Uint8List>('encrypted_dek');
      final encryptedTitle = entry.read<Uint8List>('encrypted_title');
      final encryptedLocation = entry.readNullable<Uint8List>('encrypted_location');
      final mood = entry.readNullable<String>('mood');
      final tags = entry.readNullable<String>('tags');
      final createdAt = entry.read<int>('created_at');
      final updatedAt = entry.read<int>('updated_at');

      // Map entry type to log category
      final logCategory = switch (entryType) {
        'diary' => 'diary',
        'event' => 'event',
        'milestone' => 'milestone',
        'memory' => 'memory',
        _ => 'diary',
      };

      await customStatement(
        '''
        INSERT INTO cards (
          id, encrypted_content, encrypted_dek, card_type, filing_status,
          created_at, updated_at, is_deleted, sync_version,
          logged_at, encrypted_log_title, encrypted_location, mood, tags, log_category
        ) VALUES (?, ?, ?, 'text', 'unfiled', ?, ?, 0, 0, ?, ?, ?, ?, ?, ?)
        ''',
        [
          cardId,
          encryptedContent,
          encryptedDek,
          createdAt,
          updatedAt,
          entryDate,
          encryptedTitle,
          encryptedLocation,
          mood,
          tags,
          logCategory,
        ],
      );
    }
  }
}
