
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:my_life_counter/features/game/data/game_session_repository.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/game_status.dart';
import 'package:my_life_counter/features/game/domain/table_configuration.dart';
import 'package:my_life_counter/features/statistics/domain/format_statistics.dart';

void main() {
  late Directory tempDirectory;
  late String databasePath;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'my_life_counter_cancellation_test_',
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
    'cancelled games remain in history but are excluded from statistics',
        () async {
      final createdAt = DateTime(2026, 12, 16, 10);
      final cancelledAt = DateTime(2026, 12, 16, 10, 5);

      // Crea una partita Commander ancora in preparazione.
      var game = Game.create(
        id: 'cancelled-game',
        format: GameFormat.commander,
        createdAt: createdAt,
      );

      game = game.addPlayer(
        game.createPlayer(
          id: 'seat-1',
          displayName: 'Giocatore Uno',
          playerId: 'profile-1',
        ),
      );

      game = game.addPlayer(
        game.createPlayer(
          id: 'seat-2',
          displayName: 'Giocatore Due',
          playerId: 'profile-2',
        ),
      );

      expect(game.status, GameStatus.preparing);

      // Annulla la partita prima del suo avvio.
      game = game.cancel(cancelledAt: cancelledAt);

      expect(game.status, GameStatus.cancelled);
      expect(game.startedAt, isNull);
      expect(game.finishedAt, cancelledAt);
      expect(game.placements, isEmpty);

      // Prima apertura e salvataggio.
      final database = await AppDatabase.openForTesting(databasePath);

      try {
        final repository = GameSessionRepository(
          appDatabase: database,
        );

        await repository.save(
          game: game,
          actions: const [],
          tableConfiguration: TableConfiguration(playerCount: 2),
          undoEntries: const [],
        );
      } finally {
        await database.close();
      }

      // Riapertura del database.
      final reopenedDatabase =
      await AppDatabase.openForTesting(databasePath);

      try {
        final repository = GameSessionRepository(
          appDatabase: reopenedDatabase,
        );

        final history = await repository.loadHistory();
        final completedGames = await repository.loadAllCompletedGames();

        expect(history, hasLength(1));

        final restoredGame = history.single;

        expect(restoredGame.id, 'cancelled-game');
        expect(restoredGame.format, GameFormat.commander);
        expect(restoredGame.status, GameStatus.cancelled);
        expect(restoredGame.startedAt, isNull);
        expect(restoredGame.finishedAt, cancelledAt);
        expect(restoredGame.players, hasLength(2));
        expect(restoredGame.players[0].playerId, 'profile-1');
        expect(restoredGame.players[1].playerId, 'profile-2');

        // Una partita annullata non è una partita completata.
        expect(completedGames, isEmpty);

        // Non deve generare vittorie, sconfitte o pareggi.
        final statistics = FormatStatisticsCalculator().calculate(
          history,
          format: GameFormat.commander,
        );

        expect(statistics.players, isEmpty);
        expect(statistics.teams, isEmpty);
      } finally {
        await reopenedDatabase.close();
      }
    },
  );
}

