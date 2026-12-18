
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:my_life_counter/features/game/data/game_session_repository.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/game_player.dart';
import 'package:my_life_counter/features/game/presentation/controllers/game_session_controller.dart';

void main() {
  late Directory tempDirectory;
  late String databasePath;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'my_life_counter_2hg_recovery_test_',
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
    'recovers 2HG shared poison counters, supports undo and eliminates the team',
        () async {
      final firstDatabase =
      await AppDatabase.openForTesting(databasePath);

      final controller = await GameSessionController.initialize(
        repository: GameSessionRepository(
          appDatabase: firstDatabase,
        ),
      );

      try {
        controller.startNewGame(
          format: GameFormat.twoHeadedGiant,
          playerCount: 4,
        );

        controller.adjustPoison('seat-1', 8);
        controller.adjustPoison('seat-2', 6);

        expect(
          controller.game.teams
              .firstWhere((team) => team.id == 'team-1')
              .poisonCountersFor(controller.game.players),
          14,
        );

        expect(controller.game.isInProgress, isTrue);
        expect(controller.canUndo, isTrue);

        await controller.flushPersistence();
      } finally {
        await controller.shutdown();
      }

      // Simula il riavvio dell'app.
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
        expect(recoveredController.game.isInProgress, isTrue);

        expect(
          recoveredController.game.teams
              .firstWhere((team) => team.id == 'team-1')
              .poisonCountersFor(recoveredController.game.players),
          14,
        );

        expect(recoveredController.canUndo, isTrue);

        recoveredController.resumeRecoveredSession();

        // Annulla i 6 segnalini veleno assegnati al secondo giocatore.
        expect(recoveredController.undo(), isTrue);

        expect(
          recoveredController.game.teams
              .firstWhere((team) => team.id == 'team-1')
              .poisonCountersFor(recoveredController.game.players),
          8,
        );

        expect(recoveredController.game.isInProgress, isTrue);

        // Porta il totale della squadra alla soglia di 15.
        recoveredController.adjustPoison('seat-2', 7);

        expect(recoveredController.game.isCompleted, isTrue);
        expect(recoveredController.game.winningTeamIds, {'team-2'});

        final teamExits = recoveredController.game.exitEvents
            .where((event) => event.teamId == 'team-1')
            .toList();

        expect(teamExits, hasLength(2));
        expect(
          teamExits.every(
                (event) => event.reason == EliminationReason.poison,
          ),
          isTrue,
        );

        expect(
          recoveredController.game.players
              .where((player) => player.teamId == 'team-1')
              .every((player) => player.isEliminated),
          isTrue,
        );

        await recoveredController.flushPersistence();
      } finally {
        await recoveredController.shutdown();
      }
    },
  );
}
