
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDirectory;
  late String databasePath;

  setUp(() async {
    sqfliteFfiInit();

    tempDirectory = await Directory.systemTemp.createTemp(
      'my_life_counter_database_migration_test_',
    );

    databasePath =
    '${tempDirectory.path}${Platform.pathSeparator}migration.db';
  });

  tearDown(() async {
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test('upgrades version 1 to version 2 without losing game sessions',
          () async {
        final versionOneDatabase = await databaseFactoryFfi.openDatabase(
          databasePath,
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: (db, version) async {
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

              await db.insert('game_sessions', {
                'id': 'existing-game',
                'status': 'completed',
                'format': 'commander',
                'game_json': '{"legacy":true}',
                'actions_json': '[]',
                'undo_json': '{}',
                'created_at': '2026-12-01T10:00:00.000',
                'updated_at': '2026-12-01T11:00:00.000',
              });
            },
          ),
        );

        await versionOneDatabase.close();

        final upgradedDatabase = await AppDatabase.openForTesting(
          databasePath,
        );

        try {
          expect(
            await upgradedDatabase.database.getVersion(),
            AppDatabase.schemaVersion,
          );

          final tables = await upgradedDatabase.database.rawQuery(
            '''
        SELECT name
        FROM sqlite_master
        WHERE type = 'table'
        ''',
          );

          final tableNames = tables
              .map((row) => row['name'] as String)
              .toSet();

          expect(tableNames, contains('game_sessions'));
          expect(tableNames, contains('players'));

          final indexes = await upgradedDatabase.database.rawQuery(
            '''
        SELECT name
        FROM sqlite_master
        WHERE type = 'index'
        ''',
          );

          final indexNames = indexes
              .map((row) => row['name'] as String)
              .toSet();

          expect(indexNames, contains('idx_players_name'));
          expect(indexNames, contains('idx_game_sessions_status'));
          expect(indexNames, contains('idx_game_sessions_created_at'));

          final savedGames = await upgradedDatabase.database.query(
            'game_sessions',
            where: 'id = ?',
            whereArgs: ['existing-game'],
          );

          expect(savedGames, hasLength(1));
          expect(savedGames.single['status'], 'completed');
          expect(savedGames.single['format'], 'commander');
          expect(savedGames.single['game_json'], '{"legacy":true}');

          final players = await upgradedDatabase.database.query('players');

          expect(players, isEmpty);
        } finally {
          await upgradedDatabase.close();
        }
      });
}

