import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:my_life_counter/core/database/database_transfer_service.dart';

void main() {
  late Directory directory;
  late AppDatabase database;
  late DatabaseTransferService transfer;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('mlc_transfer_test');
    database = await AppDatabase.openForTesting(
      '${directory.path}/test.db',
    );
    transfer = DatabaseTransferService(appDatabase: database);
  });

  tearDown(() async {
    await database.close();
    await directory.delete(recursive: true);
  });

  test('exports and restores player profiles and game sessions', () async {
    await database.database.insert('players', {
      'id': 'player-1',
      'name': 'Alice',
      'created_at': '2026-01-01T10:00:00.000',
      'avatar_id': null,
    });
    await database.database.insert('game_sessions', {
      'id': 'game-1',
      'status': 'completed',
      'format': 'commander',
      'game_json': '{}',
      'actions_json': '[]',
      'undo_json': '{}',
      'created_at': '2026-01-01T10:00:00.000',
      'updated_at': '2026-01-01T11:00:00.000',
    });

    final exported = await transfer.exportJson();
    await database.database.delete('players');
    await database.database.delete('game_sessions');
    await transfer.importJson(exported);

    expect(await database.database.query('players'), hasLength(1));
    expect(await database.database.query('game_sessions'), hasLength(1));
  });

  test('rejects invalid files without replacing current data', () async {
    await database.database.insert('players', {
      'id': 'player-1',
      'name': 'Alice',
      'created_at': '2026-01-01T10:00:00.000',
      'avatar_id': null,
    });

    expect(
      () => transfer.importJson(
        Uint8List.fromList(utf8.encode('{"format":"other","version":1}')),
      ),
      throwsA(isA<FormatException>()),
    );
    expect(await database.database.query('players'), hasLength(1));
  });

  test('does not include the card catalogue in exports', () async {
    final exported = utf8.decode(await transfer.exportJson());
    expect(exported, contains('"players"'));
    expect(exported, contains('"gameSessions"'));
    expect(exported, isNot(contains('card_printings')));
  });
}
