import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';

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
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle future schema migrations here
      },
      beforeOpen: (details) async {
        // Enable foreign keys
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}
