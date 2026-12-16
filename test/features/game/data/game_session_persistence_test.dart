
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:my_life_counter/features/game/data/game_session_repository.dart';
import 'package:my_life_counter/features/game/data/game_session_state_codec.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/table_configuration.dart';
import 'package:my_life_counter/features/players/data/player_repository.dart';
import 'package:my_life_counter/features/players/domain/player.dart';

void main() {
  late Directory tempDirectory;
  late String databasePath;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'my_life_counter_test_',
    );
    databasePath = '${tempDirectory.path}${Platform.pathSeparator}test.db';
  });

  tearDown(() async {
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test('profiles and game associations survive database reopen', () async {
    final createdAt = DateTime(2026, 12, 16, 10);
    final startedAt = DateTime(2026, 12, 16, 10, 5);

    final profile = Player(
      id: 'profile-1',
      name: 'Giocatore Uno',
      createdAt: createdAt,
    );

    // Prima apertura: creazione e salvataggio.
    final firstDatabase = await AppDatabase.openForTesting(databasePath);

    final playerRepository = PlayerRepository(
      appDatabase: firstDatabase,
    );

    final sessionRepository = GameSessionRepository(
      appDatabase: firstDatabase,
    );

    await playerRepository.save(profile);

    var game = Game.create(
      id: 'persistence-test',
      format: GameFormat.commander,
      createdAt: createdAt,
    );

    game = game.addPlayer(
      game.createPlayer(
        id: 'seat-1',
        displayName: 'Giocatore Uno',
      ),
    );

    game = game.addPlayer(
      game.createPlayer(
        id: 'seat-2',
        displayName: 'Giocatore Due',
      ),
    );

    game = game.start(startedAt: startedAt);

    game = game.updatePlayerProfile(
      gamePlayerId: 'seat-1',
      profileId: profile.id,
    );

    final undoEntries = [
      GameUndoEntry(
        actionIndex: 0,
        gameBefore: game,
      ),
    ];

    await sessionRepository.save(
      game: game,
      actions: const [],
      tableConfiguration: TableConfiguration(playerCount: 2),
      undoEntries: undoEntries,
    );

    await firstDatabase.close();

    // Seconda apertura: simulazione del riavvio dell'app.
    final secondDatabase = await AppDatabase.openForTesting(databasePath);

    try {
      final restoredPlayerRepository = PlayerRepository(
        appDatabase: secondDatabase,
      );

      final restoredSessionRepository = GameSessionRepository(
        appDatabase: secondDatabase,
      );

      final restoredProfile = await restoredPlayerRepository.findById(
        'profile-1',
      );

      final restoredSession = await restoredSessionRepository.loadActiveSession();

      expect(restoredProfile, isNotNull);
      expect(restoredProfile!.name, 'Giocatore Uno');

      expect(restoredSession, isNotNull);
      expect(restoredSession!.game.id, 'persistence-test');
      expect(restoredSession.game.isInProgress, isTrue);

      final restoredPlayer = restoredSession.game.players.firstWhere(
            (player) => player.id == 'seat-1',
      );

      expect(restoredPlayer.playerId, 'profile-1');
      expect(restoredPlayer.displayName, 'Giocatore Uno');

      expect(restoredSession.undoEntries, hasLength(1));

      final restoredUndoGame =
          restoredSession.undoEntries.first.gameBefore;

      final undoPlayer = restoredUndoGame.players.firstWhere(
            (player) => player.id == 'seat-1',
      );

      expect(undoPlayer.playerId, 'profile-1');
    } finally {
      await secondDatabase.close();
    }
  });
}

