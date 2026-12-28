import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDirectory;
  late String databasePath;

  setUp(() async {
    sqfliteFfiInit();
    tempDirectory = await Directory.systemTemp.createTemp('mlc_migration_');
    databasePath = '${tempDirectory.path}${Platform.pathSeparator}migration.db';
  });

  tearDown(() async {
    if (await tempDirectory.exists()) await tempDirectory.delete(recursive: true);
  });

  test('upgrades version 1 without losing existing games', () async {
    final oldDb = await databaseFactoryFfi.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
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
          await db.insert('game_sessions', {
            'id': 'existing-game', 'status': 'completed', 'format': 'commander',
            'game_json': '{"legacy":true}', 'actions_json': '[]', 'undo_json': '{}',
            'created_at': '2026-12-01T10:00:00.000',
            'updated_at': '2026-12-01T11:00:00.000',
          });
        },
      ),
    );
    await oldDb.close();

    final db = await AppDatabase.openForTesting(databasePath);
    try {
      expect(await db.database.getVersion(), AppDatabase.schemaVersion);
      final tables = await db.database.rawQuery("SELECT name FROM sqlite_master WHERE type='table'");
      final names = tables.map((row) => row['name'] as String).toSet();
      expect(names, containsAll(['game_sessions', 'players', 'card_identities', 'card_printings']));
      final games = await db.database.query('game_sessions', where: 'id = ?', whereArgs: ['existing-game']);
      expect(games.single['game_json'], '{"legacy":true}');
      final indexes = await db.database.rawQuery("SELECT name FROM sqlite_master WHERE type='index'");
      final indexNames = indexes.map((row) => row['name'] as String).toSet();
      expect(indexNames, containsAll([
        'idx_players_name', 'idx_card_identities_name', 'idx_card_printings_oracle_id',
        'idx_card_printings_set_code', 'idx_card_printings_language',
        'idx_card_printings_artist', 'idx_game_sessions_status',
        'idx_game_sessions_created_at',
      ]));
    } finally {
      await db.close();
    }
  });

  test('fresh database creates catalog tables and enables foreign keys', () async {
    final db = await AppDatabase.openForTesting(databasePath);
    try {
      final result = await db.database.rawQuery('PRAGMA foreign_keys');
      expect(result.single['foreign_keys'], 1);
      final tables = await db.database.rawQuery("SELECT name FROM sqlite_master WHERE type='table'");
      final names = tables.map((row) => row['name'] as String).toSet();
      expect(names, containsAll(['card_identities', 'card_printings']));
    } finally {
      await db.close();
    }
  });
}
