import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class AppDatabase {
  AppDatabase._(this.database);

  final Database database;

  static const int schemaVersion = 2;
  static const String databaseName = 'my_life_counter.db';

  static Future<AppDatabase> open() async {
    final directory = await getApplicationSupportDirectory();

    await directory.create(recursive: true);

    final path = p.join(directory.path, databaseName);

    if (!kIsWeb && Platform.isWindows) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final db = await openDatabase(
      path,
      version: schemaVersion,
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
        onCreate: _createSchema,
        onUpgrade: _upgradeSchema,
      ),
    );

    return AppDatabase._(db);
  }


  static Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE game_sessions (
        id TEXT PRIMARY KEY,
        status TEXT NOT NULL,
        format TEXT NOT NULL,
        game_json TEXT NOT NULL,
        actions_json TEXT NOT NULL,
        undo_json TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_game_sessions_status
      ON game_sessions(status)
    ''');

    await db.execute('''
      CREATE INDEX idx_game_sessions_created_at
      ON game_sessions(created_at DESC)
    ''');
    await db.execute('''
      CREATE TABLE players (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        created_at TEXT NOT NULL,
        avatar_id TEXT
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_players_name
      ON players(name COLLATE NOCASE)
    ''');
  }

  static Future<void> _upgradeSchema(
      Database db,
      int oldVersion,
      int newVersion,
      ) async {
    if (oldVersion < 2) {
      await db.execute('''
      CREATE TABLE players (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        created_at TEXT NOT NULL,
        avatar_id TEXT
      )
    ''');

      await db.execute('''
      CREATE INDEX idx_players_name
      ON players(name COLLATE NOCASE)
    ''');
    }
  }

  Future<void> close() => database.close();
}
