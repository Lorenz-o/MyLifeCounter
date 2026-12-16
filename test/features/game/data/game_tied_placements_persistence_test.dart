
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:my_life_counter/features/game/data/game_session_repository.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_configuration.dart';
import 'package:my_life_counter/features/game/domain/game_exit.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/game_player.dart';
import 'package:my_life_counter/features/game/domain/game_status.dart';
import 'package:my_life_counter/features/game/domain/table_configuration.dart';
import 'package:my_life_counter/features/game/data/game_session_state_codec.dart';

void main() {
  late Directory tempDirectory;
  late String databasePath;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'my_life_counter_tied_placements_test_',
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
    'simultaneous eliminations and tied placements survive database reopen',
        () async {
      final createdAt = DateTime(2026, 12, 16, 10);
      final startedAt = DateTime(2026, 12, 16, 10, 5);
      final simultaneousExit = DateTime(2026, 12, 16, 10, 30);
      final finalExit = DateTime(2026, 12, 16, 10, 45);

      final configuration =
      GameConfiguration.defaultsFor(GameFormat.commander);

      var game = Game(
        id: 'tied-placements-test',
        format: GameFormat.commander,
        configuration: configuration,
        players: [
          for (var i = 1; i <= 4; i++)
            GamePlayer(
              id: 'seat-$i',
              playerId: 'profile-$i',
              displayName: 'Giocatore $i',
              startingLife: configuration.startingLife,
            ),
        ],
        createdAt: createdAt,
      );

      game = game.start(startedAt: startedAt);

      // Due giocatori vengono eliminati nello stesso istante.
      game = game
          .adjustPlayerLife(
        'seat-1',
        -configuration.startingLife,
        occurredAt: simultaneousExit,
      )
          .adjustPlayerLife(
        'seat-2',
        -configuration.startingLife,
        occurredAt: simultaneousExit,
      );

      expect(game.status, GameStatus.inProgress);
      expect(game.exitEvents, hasLength(2));

      // Il terzo giocatore viene eliminato successivamente.
      // Il quarto vince automaticamente.
      game = game.adjustPlayerLife(
        'seat-3',
        -configuration.startingLife,
        occurredAt: finalExit,
      );

      expect(game.status, GameStatus.completed);
      expect(game.winnerIds, {'seat-4'});

      expect(game.placements, {
        'seat-4': 1,
        'seat-3': 2,
        'seat-1': 3,
        'seat-2': 3,
      });

      final firstTwoExits = game.exitEvents
          .where((event) => event.occurredAt == simultaneousExit)
          .toList();

      expect(firstTwoExits, hasLength(2));
      expect(
        firstTwoExits.every(
              (event) => event.type == GameExitType.eliminated,
        ),
        isTrue,
      );

      final database = await AppDatabase.openForTesting(databasePath);

      try {
        final repository = GameSessionRepository(
          appDatabase: database,
        );

        await repository.save(
          game: game,
          actions: const [],
          tableConfiguration: TableConfiguration(playerCount: 4),
          undoEntries: const <GameUndoEntry>[],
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

        expect(history, hasLength(1));

        final restoredGame = history.single;

        expect(restoredGame.status, GameStatus.completed);
        expect(restoredGame.winnerIds, {'seat-4'});

        expect(restoredGame.placements, {
          'seat-4': 1,
          'seat-3': 2,
          'seat-1': 3,
          'seat-2': 3,
        });

        expect(restoredGame.exitEvents, hasLength(3));

        final restoredSimultaneousExits = restoredGame.exitEvents
            .where((event) => event.occurredAt == simultaneousExit)
            .toList();

        expect(restoredSimultaneousExits, hasLength(2));

        expect(
          restoredSimultaneousExits.map((event) => event.playerId).toSet(),
          {'seat-1', 'seat-2'},
        );

        expect(
          restoredSimultaneousExits.every(
                (event) => event.type == GameExitType.eliminated,
          ),
          isTrue,
        );
      } finally {
        await reopenedDatabase.close();
      }
    },
  );
}

