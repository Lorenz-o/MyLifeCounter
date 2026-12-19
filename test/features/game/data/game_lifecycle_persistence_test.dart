
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:my_life_counter/features/game/data/game_session_repository.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/game_status.dart';
import 'package:my_life_counter/features/game/presentation/controllers/game_session_controller.dart';
import 'package:my_life_counter/features/statistics/domain/format_statistics.dart';

void main() {
  late Directory tempDirectory;
  late String databasePath;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'my_life_counter_lifecycle_test_',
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
    'abandoned games remain in history but are excluded from statistics',
        () async {
      final database = await AppDatabase.openForTesting(databasePath);

      final controller = await GameSessionController.initialize(
        repository: GameSessionRepository(appDatabase: database),
      );

      late String abandonedGameId;

      try {
        await controller.flushPersistence();
        controller.startPreparedGame();
        // Associa un profilo alla partita Commander iniziale.
        controller.updatePlayerProfile(
          gamePlayerId: 'seat-1',
          profileId: 'profile-commander',
        );

        abandonedGameId = controller.game.id;

        // Avviare una nuova partita abbandona quella ancora in corso.
        controller.startNewGame(
          format: GameFormat.standard,
          playerCount: 2,
        );

        await controller.flushPersistence();

        expect(controller.game.format, GameFormat.standard);
        expect(controller.game.isInProgress, isTrue);

        // Associa i profili alla partita Standard.
        controller.updatePlayerProfile(
          gamePlayerId: 'seat-1',
          profileId: 'profile-standard-a',
        );

        controller.updatePlayerProfile(
          gamePlayerId: 'seat-2',
          profileId: 'profile-standard-b',
        );

        // L'eliminazione del primo giocatore completa automaticamente
        // la partita e assegna la vittoria al secondo.
        controller.adjustLife('seat-1', -20);

        expect(controller.game.status, GameStatus.completed);
        expect(controller.game.winnerIds, {'seat-2'});

        await controller.flushPersistence();
      } finally {
        await controller.shutdown();
      }

      // Riapre il database per verificare i dati persistiti.
      final reopenedDatabase =
      await AppDatabase.openForTesting(databasePath);

      try {
        final repository = GameSessionRepository(
          appDatabase: reopenedDatabase,
        );

        final history = await repository.loadHistory();
        final completedGames = await repository.loadAllCompletedGames();

        final abandonedGame = history.firstWhere(
              (game) => game.id == abandonedGameId,
        );

        expect(abandonedGame.status, GameStatus.abandoned);

        expect(
          completedGames,
          hasLength(1),
        );

        final completedGame = completedGames.single;

        expect(completedGame.status, GameStatus.completed);
        expect(completedGame.winnerIds, {'seat-2'});

        // Le statistiche Commander non devono conteggiare
        // la partita abbandonata.
        final commanderStats = FormatStatisticsCalculator().calculate(
          history,
          format: GameFormat.commander,
        );

        expect(commanderStats.players, isEmpty);

        // La partita Standard completata deve invece essere conteggiata.
        final standardStats = FormatStatisticsCalculator().calculate(
          completedGames,
          format: GameFormat.standard,
        );

        final winner = standardStats.players['profile-standard-b']!;
        final loser = standardStats.players['profile-standard-a']!;

        expect(winner.matches, 1);
        expect(winner.wins, 1);
        expect(winner.losses, 0);

        expect(loser.matches, 1);
        expect(loser.wins, 0);
        expect(loser.losses, 1);
      } finally {
        await reopenedDatabase.close();
      }
    },
  );
}

