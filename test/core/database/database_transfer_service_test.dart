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
    database = await AppDatabase.openForTesting('${directory.path}/test.db');
    transfer = DatabaseTransferService(appDatabase: database);
  });

  tearDown(() async {
    await database.close();
    await directory.delete(recursive: true);
  });

  Map<String, Object?> player({
    String id = 'player-1',
    String name = 'Alice',
  }) => {
    'id': id,
    'name': name,
    'created_at': '2026-01-01T10:00:00.000',
    'avatar_id': null,
  };

  Map<String, Object?> backup({
    Object? players = const [],
    Object? sessions = const [],
    Object version = 1,
  }) => {
    'format': 'my_life_counter_backup',
    'version': version,
    'exportedAt': '2026-01-01T10:00:00.000Z',
    'players': players,
    'gameSessions': sessions,
  };

  Uint8List bytes(Object value) =>
      Uint8List.fromList(utf8.encode(jsonEncode(value)));

  test('exports and restores player profiles and game sessions', () async {
    await database.database.insert('players', player());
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
    await database.database.insert('players', player());

    await expectLater(
      transfer.importJson(bytes({'format': 'other', 'version': 1})),
      throwsA(isA<FormatException>()),
    );
    expect(await database.database.query('players'), hasLength(1));
  });

  test('rejects malformed JSON and unsupported future versions', () async {
    await expectLater(
      transfer.importJson(Uint8List.fromList(utf8.encode('{broken'))),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      transfer.importJson(bytes(backup(version: 2))),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects invalid field types and unknown columns before replacement', () async {
    await database.database.insert('players', player());

    await expectLater(
      transfer.importJson(bytes(backup(players: [
        {...player(), 'name': 123},
      ]))),
      throwsA(isA<FormatException>()),
    );
    await expectLater(
      transfer.importJson(bytes(backup(players: [
        {...player(), 'unexpected': 'value'},
      ]))),
      throwsA(isA<FormatException>()),
    );
    expect(await database.database.query('players'), hasLength(1));
    expect((await database.database.query('players')).single['name'], 'Alice');
  });

  test('rolls back replacement when a database constraint fails', () async {
    await database.database.insert('players', player());

    await expectLater(
      transfer.importJson(bytes(backup(players: [
        player(id: 'duplicate'),
        player(id: 'duplicate', name: 'Bob'),
      ]))),
      throwsA(anything),
    );

    final rows = await database.database.query('players');
    expect(rows, hasLength(1));
    expect(rows.single['id'], 'player-1');
    expect(rows.single['name'], 'Alice');
  });

  test('keeps the local card catalogue untouched by imports', () async {
    await database.database.insert('card_identities', {
      'oracle_id': 'oracle-1',
      'name': 'Sol Ring',
      'type_line': 'Artifact',
      'oracle_text': 'Add two colorless mana.',
    });

    await transfer.importJson(bytes(backup(players: [player()])));

    final cards = await database.database.query('card_identities');
    expect(cards, hasLength(1));
    expect(cards.single['name'], 'Sol Ring');
  });

  test('does not include the card catalogue in exports', () async {
    await database.database.insert('card_identities', {
      'oracle_id': 'oracle-1',
      'name': 'Sol Ring',
      'type_line': 'Artifact',
      'oracle_text': 'Add two colorless mana.',
    });

    final exported = utf8.decode(await transfer.exportJson());
    expect(exported, contains('"players"'));
    expect(exported, contains('"gameSessions"'));
    expect(exported, isNot(contains('card_printings')));
    expect(exported, isNot(contains('Sol Ring')));
  });
}
