
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:my_life_counter/features/game/data/game_session_repository.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/table_configuration.dart';
import 'package:my_life_counter/features/players/data/player_repository.dart';
import 'package:my_life_counter/features/players/domain/player.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late PlayerRepository playerRepository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'my_life_counter_player_repository_test_',
    );

    final path =
        '${tempDirectory.path}${Platform.pathSeparator}test.db';

    database = await AppDatabase.openForTesting(path);
    playerRepository = PlayerRepository(appDatabase: database);
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Player createPlayer({
    required String id,
    required String name,
    String? avatarId,
    DateTime? createdAt,
  }) {
    return Player(
      id: id,
      name: name,
      avatarId: avatarId,
      createdAt: createdAt ?? DateTime(2026, 12, 16),
    );
  }

  test('saves and restores a player profile', () async {
    final player = createPlayer(
      id: 'profile-1',
      name: 'Lorenzo',
      avatarId: 'avatar-01',
    );

    await playerRepository.save(player);

    final restored = await playerRepository.findById('profile-1');

    expect(restored, isNotNull);
    expect(restored!.id, 'profile-1');
    expect(restored.name, 'Lorenzo');
    expect(restored.avatarId, 'avatar-01');
    expect(restored.createdAt, player.createdAt);
  });

  test('trims the name when saving', () async {
    await playerRepository.save(
      createPlayer(
        id: 'profile-trim',
        name: '  Lorenzo  ',
      ),
    );

    final restored = await playerRepository.findById('profile-trim');

    expect(restored, isNotNull);
    expect(restored!.name, 'Lorenzo');
  });

  test('returns null when the profile does not exist', () async {
    final result = await playerRepository.findById('missing-profile');

    expect(result, isNull);
  });

  test('rejects duplicate profile names without relying on localized text', () async {
    await playerRepository.save(
      createPlayer(id: 'profile-1', name: 'Lorenzo'),
    );

    await expectLater(
      playerRepository.save(
        createPlayer(id: 'profile-2', name: '  lorenzo  '),
      ),
      throwsA(isA<DuplicatePlayerNameException>()),
    );
  });

  test('updates an existing profile without creating a duplicate', () async {
    final createdAt = DateTime(2026, 12, 1);

    await playerRepository.save(
      createPlayer(
        id: 'profile-1',
        name: 'Lorenzo',
        createdAt: createdAt,
      ),
    );

    await playerRepository.save(
      createPlayer(
        id: 'profile-1',
        name: 'Lory',
        avatarId: 'avatar-02',
        createdAt: createdAt,
      ),
    );

    final profiles = await playerRepository.loadAll();

    expect(profiles, hasLength(1));
    expect(profiles.single.id, 'profile-1');
    expect(profiles.single.name, 'Lory');
    expect(profiles.single.avatarId, 'avatar-02');
    expect(profiles.single.createdAt, createdAt);
  });

  test('loads profiles alphabetically without case sensitivity', () async {
    await playerRepository.save(
      createPlayer(id: 'profile-1', name: 'Zelda'),
    );
    await playerRepository.save(
      createPlayer(id: 'profile-2', name: 'alice'),
    );
    await playerRepository.save(
      createPlayer(id: 'profile-3', name: 'Marco'),
    );
    await playerRepository.save(
      createPlayer(id: 'profile-4', name: 'bruno'),
    );

    final profiles = await playerRepository.loadAll();

    expect(
      profiles.map((player) => player.name).toList(),
      ['alice', 'bruno', 'Marco', 'Zelda'],
    );
  });

  test('deletes only the requested profile', () async {
    await playerRepository.save(
      createPlayer(id: 'profile-1', name: 'Lorenzo'),
    );
    await playerRepository.save(
      createPlayer(id: 'profile-2', name: 'Marco'),
    );

    await playerRepository.delete('profile-1');

    expect(await playerRepository.findById('profile-1'), isNull);

    final remaining = await playerRepository.loadAll();

    expect(remaining, hasLength(1));
    expect(remaining.single.id, 'profile-2');
  });

  test('deleting a profile preserves historical game snapshots', () async {
    final profile = createPlayer(
      id: 'profile-history',
      name: 'Giocatore storico',
    );

    await playerRepository.save(profile);

    var game = Game.create(
      id: 'historical-game',
      format: GameFormat.commander,
      createdAt: DateTime(2026, 12, 16),
    );

    game = game.addPlayer(
      game.createPlayer(
        id: 'seat-1',
        displayName: 'Giocatore storico',
        playerId: profile.id,
      ),
    );

    game = game.addPlayer(
      game.createPlayer(
        id: 'seat-2',
        displayName: 'Ospite',
      ),
    );

    game = game.start(startedAt: DateTime(2026, 12, 16, 10));

    final gameRepository = GameSessionRepository(
      appDatabase: database,
    );

    await gameRepository.save(
      game: game,
      actions: const [],
      tableConfiguration: TableConfiguration(playerCount: 2),
      undoEntries: const [],
    );

    await playerRepository.delete(profile.id);

    expect(await playerRepository.findById(profile.id), isNull);

    final historicalSession = await gameRepository.loadSession(
      'historical-game',
    );

    expect(historicalSession, isNotNull);
    expect(
      historicalSession!.game.players.first.playerId,
      profile.id,
    );
    expect(
      historicalSession.game.players.first.displayName,
      'Giocatore storico',
    );
  });

  test('deleting a nonexistent profile is harmless', () async {
    await playerRepository.save(
      createPlayer(id: 'profile-1', name: 'Lorenzo'),
    );

    await playerRepository.delete('missing-profile');

    final profiles = await playerRepository.loadAll();

    expect(profiles, hasLength(1));
    expect(profiles.single.id, 'profile-1');
  });
}

