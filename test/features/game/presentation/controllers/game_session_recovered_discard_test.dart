
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:my_life_counter/features/game/data/game_session_repository.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/game_status.dart';
import 'package:my_life_counter/features/game/presentation/controllers/game_session_controller.dart';

void main() {
  late Directory tempDirectory;
  late String databasePath;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'my_life_counter_discard_recovery_test_',
    );

    databasePath =
    '${tempDirectory.path}${Platform.pathSeparator}test.db';
  });

  tearDown(() async {
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test(
    'discarding a recovered session archives it and persists the new game',
        () async {
      late String abandonedGameId;

      // Prima apertura: crea una sessione e modifica lo stato.
      final firstDatabase =
      await AppDatabase.openForTesting(databasePath);

      final firstController = await GameSessionController.initialize(
        repository: GameSessionRepository(
          appDatabase: firstDatabase,
        ),
      );

      try {
        await firstController.flushPersistence();

        firstController.updatePlayerProfile(
          gamePlayerId: 'seat-1',
          profileId: 'profile-1',
        );

        firstController.adjustLife('seat-1', -5);

        abandonedGameId = firstController.game.id;

        await firstController.flushPersistence();

        expect(firstController.game.players.first.life, 35);
      } finally {
        await firstController.shutdown();
      }

      // Seconda apertura: la sessione deve essere recuperabile.
      final secondDatabase =
      await AppDatabase.openForTesting(databasePath);

      final recoveredController =
      await GameSessionController.initialize(
        repository: GameSessionRepository(
          appDatabase: secondDatabase,
        ),
      );

      try {
        expect(recoveredController.hasRecoverableSession, isTrue);
        expect(recoveredController.game.id, abandonedGameId);
        expect(recoveredController.game.isInProgress, isTrue);
        expect(recoveredController.game.players.first.life, 35);

        expect(
          recoveredController.game.players.first.playerId,
          'profile-1',
        );

        // Scarta la sessione recuperata e avvia una partita Standard.
        recoveredController.discardRecoveredSessionAndStartNewGame(
          format: GameFormat.standard,
          playerCount: 2,
        );

        expect(recoveredController.hasRecoverableSession, isFalse);
        expect(recoveredController.game.format, GameFormat.standard);
        expect(recoveredController.game.status, GameStatus.inProgress);
        expect(recoveredController.game.players, hasLength(2));

        expect(
          recoveredController.game.id,
          isNot(abandonedGameId),
        );

        await recoveredController.flushPersistence();
      } finally {
        await recoveredController.shutdown();
      }

      // Terza apertura: controlla lo stato effettivamente persistito.
      final thirdDatabase =
      await AppDatabase.openForTesting(databasePath);

      try {
        final repository = GameSessionRepository(
          appDatabase: thirdDatabase,
        );

        final history = await repository.loadHistory();

        expect(history, hasLength(1));

        final abandonedGame = history.single;

        expect(abandonedGame.id, abandonedGameId);
        expect(abandonedGame.status, GameStatus.abandoned);
        expect(abandonedGame.players.first.life, 35);
        expect(abandonedGame.players.first.playerId, 'profile-1');

        final activeSession = await repository.loadActiveSession();

        expect(activeSession, isNotNull);
        expect(activeSession!.game.format, GameFormat.standard);
        expect(activeSession.game.status, GameStatus.inProgress);
        expect(activeSession.game.players, hasLength(2));

        expect(
          activeSession.game.id,
          isNot(abandonedGameId),
        );

        // La vecchia partita non deve risultare completata.
        final completedGames = await repository.loadAllCompletedGames();

        expect(completedGames, isEmpty);
      } finally {
        await thirdDatabase.close();
      }
    },
  );
}

