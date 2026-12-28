import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class AppDatabase {
  AppDatabase._(this.database);
  final Database database;
  static const int schemaVersion = 4;
  static const String databaseName = 'my_life_counter.db';

  static Future<AppDatabase> open() async {
    final directory = await getApplicationSupportDirectory();
    await directory.create(recursive: true);
    if (!kIsWeb && Platform.isWindows) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    final db = await openDatabase(
      p.join(directory.path, databaseName),
      version: schemaVersion,
      onConfigure: _configure,
      onCreate: _createSchema,
      onUpgrade: _upgradeSchema,
    );
    return AppDatabase._(db);
  }

  @visibleForTesting
  static Future<AppDatabase> openForTesting(String path) async {
    sqfliteFfiInit();
    final db = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: _configure,
        onCreate: _createSchema,
        onUpgrade: _upgradeSchema,
      ),
    );
    return AppDatabase._(db);
  }

  static Future<void> _configure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE game_sessions (
        id TEXT PRIMARY KEY, status TEXT NOT NULL, format TEXT NOT NULL,
        game_json TEXT NOT NULL, actions_json TEXT NOT NULL,
        undo_json TEXT NOT NULL, created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_game_sessions_status ON game_sessions(status)');
    await db.execute('CREATE INDEX idx_game_sessions_created_at ON game_sessions(created_at DESC)');
    await _createPlayersSchema(db);
    await _createCardCatalogSchema(db);
  }

  static Future<void> _createPlayersSchema(Database db) async {
    await db.execute('''
      CREATE TABLE players (
        id TEXT PRIMARY KEY, name TEXT NOT NULL, created_at TEXT NOT NULL,
        avatar_id TEXT
      )
    ''');
    await db.execute('CREATE INDEX idx_players_name ON players(name COLLATE NOCASE)');
  }

  static Future<void> _createCardCatalogSchema(Database db) async {
    await db.execute('''
      CREATE TABLE card_identities (
        oracle_id TEXT PRIMARY KEY, name TEXT NOT NULL, mana_cost TEXT,
        type_line TEXT NOT NULL, oracle_text TEXT NOT NULL DEFAULT '',
        colors_json TEXT NOT NULL DEFAULT '[]',
        color_identity_json TEXT NOT NULL DEFAULT '[]'
      )
    ''');
    await db.execute('CREATE INDEX idx_card_identities_name ON card_identities(name COLLATE NOCASE)');
    await db.execute('''
      CREATE TABLE card_printings (
        id TEXT PRIMARY KEY, oracle_id TEXT NOT NULL, set_code TEXT NOT NULL,
        set_name TEXT NOT NULL, collector_number TEXT NOT NULL,
        language TEXT NOT NULL, artist TEXT, released_at TEXT,
        image_uris_json TEXT, printed_name TEXT, printed_type_line TEXT,
        printed_text TEXT, is_foil INTEGER NOT NULL DEFAULT 0,
        is_etched INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (oracle_id) REFERENCES card_identities(oracle_id)
          ON DELETE CASCADE
      )
    ''');
    await db.execute('CREATE INDEX idx_card_printings_oracle_id ON card_printings(oracle_id)');
    await db.execute('CREATE INDEX idx_card_printings_set_code ON card_printings(set_code)');
    await db.execute('CREATE INDEX idx_card_printings_language ON card_printings(language)');
    await db.execute('CREATE INDEX idx_card_printings_artist ON card_printings(artist COLLATE NOCASE)');
    await db.execute('CREATE INDEX idx_card_printings_printed_name ON card_printings(printed_name COLLATE NOCASE)');
  }

  static Future<void> _upgradeCardPrintingsSchema(Database db) async {
    await db.execute('ALTER TABLE card_printings ADD COLUMN printed_name TEXT');
    await db.execute('ALTER TABLE card_printings ADD COLUMN printed_type_line TEXT');
    await db.execute('ALTER TABLE card_printings ADD COLUMN printed_text TEXT');
    await db.execute('CREATE INDEX idx_card_printings_printed_name ON card_printings(printed_name COLLATE NOCASE)');
  }

  static Future<void> _upgradeSchema(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) await _createPlayersSchema(db);
    if (oldVersion < 3) {
      await _createCardCatalogSchema(db);
    } else if (oldVersion < 4) {
      await _upgradeCardPrintingsSchema(db);
    }
  }

  Future<void> close() => database.close();
}
