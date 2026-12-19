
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
      'recovered_session_discard_test_',
    );

    databasePath =
    '${tempDirectory.path}${Platform.pathSeparator}test.db';
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  test(
    'discarding a recovered session abandons it and starts a new game',
        () async {
      final firstDatabase = await AppDatabase.openForTesting(databasePath);

      final firstController = await GameSessionController.initialize(
        repository: GameSessionRepository(appDatabase: firstDatabase),
      );

      late String recoveredGameId;

      try {
        await firstController.flushPersistence();

        recoveredGameId = firstController.game.id;
        firstController.startPreparedGame();
        firstController.adjustLife('seat-1', -5);

        await firstController.flushPersistence();
      } finally {
        await firstController.shutdown();
      }

      // Simula un nuovo avvio dell'app.
      final secondDatabase = await AppDatabase.openForTesting(databasePath);

      final controller = await GameSessionController.initialize(
        repository: GameSessionRepository(appDatabase: secondDatabase),
      );

      try {
        expect(controller.hasRecoverableSession, isTrue);
        expect(controller.game.id, recoveredGameId);
        expect(controller.game.players.first.life, 35);

        controller.discardRecoveredSessionAndStartNewGame(
          format: GameFormat.standard,
          playerCount: 2,
        );

        await controller.flushPersistence();

        expect(controller.hasRecoverableSession, isFalse);
        expect(controller.game.id, isNot(recoveredGameId));
        expect(controller.game.format, GameFormat.standard);
        expect(controller.game.players, hasLength(2));
        expect(controller.game.isInProgress, isTrue);
        expect(controller.game.players.first.life, 20);

        final history = await GameSessionRepository(
          appDatabase: secondDatabase,
        ).loadHistory();

        final archivedGame = history.singleWhere(
              (game) => game.id == recoveredGameId,
        );

        expect(archivedGame.status, GameStatus.abandoned);
        expect(archivedGame.players.first.life, 35);
        expect(archivedGame.finishedAt, isNotNull);
      } finally {
        await controller.shutdown();
      }

      // Dopo il nuovo avvio, deve essere recuperabile solo la nuova partita.
      final thirdDatabase = await AppDatabase.openForTesting(databasePath);

      final restoredController = await GameSessionController.initialize(
        repository: GameSessionRepository(appDatabase: thirdDatabase),
      );

      try {
        expect(restoredController.hasRecoverableSession, isTrue);
        expect(restoredController.game.id, isNot(recoveredGameId));
        expect(restoredController.game.format, GameFormat.standard);
        expect(restoredController.game.isInProgress, isTrue);
      } finally {
        await restoredController.shutdown();
      }
    },
  );

  test(
    'starts a new game normally when there is no recovered session',
        () async {
      final database = await AppDatabase.openForTesting(databasePath);

      final controller = await GameSessionController.initialize(
        repository: GameSessionRepository(appDatabase: database),
      );

      try {
        await controller.flushPersistence();

        expect(controller.hasRecoverableSession, isFalse);

        controller.discardRecoveredSessionAndStartNewGame(
          format: GameFormat.modern,
          playerCount: 2,
        );

        await controller.flushPersistence();

        expect(controller.game.format, GameFormat.modern);
        expect(controller.game.players, hasLength(2));
        expect(controller.game.isInProgress, isTrue);
        expect(controller.hasRecoverableSession, isFalse);
      } finally {
        await controller.shutdown();
      }
    },
  );
}
