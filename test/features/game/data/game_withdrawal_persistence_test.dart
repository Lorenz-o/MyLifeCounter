
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:my_life_counter/features/game/data/game_session_repository.dart';
import 'package:my_life_counter/features/game/domain/game_action.dart';
import 'package:my_life_counter/features/game/domain/game_exit.dart';
import 'package:my_life_counter/features/game/domain/game_status.dart';
import 'package:my_life_counter/features/game/presentation/controllers/game_session_controller.dart';

void main() {
  late Directory tempDirectory;
  late String databasePath;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'my_life_counter_withdrawal_test_',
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
    'voluntary withdrawal survives database reopen',
        () async {
      final database = await AppDatabase.openForTesting(databasePath);

      final controller = await GameSessionController.initialize(
        repository: GameSessionRepository(appDatabase: database),
      );
      controller.startPreparedGame();
      try {
        await controller.flushPersistence();

        // Associa un profilo al giocatore che si ritirerà.
        controller.updatePlayerProfile(
          gamePlayerId: 'seat-1',
          profileId: 'profile-1',
        );

        // Il ritiro di un giocatore non deve terminare
        // una partita con altri tre giocatori ancora attivi.
        controller.withdraw('seat-1');

        expect(controller.game.status, GameStatus.inProgress);
        expect(
          controller.game.players
              .firstWhere((player) => player.id == 'seat-1')
              .isWithdrawn,
          isTrue,
        );

        expect(controller.game.exitEvents, hasLength(1));
        expect(
          controller.game.exitEvents.single.type,
          GameExitType.withdrawn,
        );
        expect(controller.game.exitEvents.single.reason, isNull);

        await controller.flushPersistence();
      } finally {
        await controller.shutdown();
      }

      // Simula la riapertura dell'app.
      final reopenedDatabase =
      await AppDatabase.openForTesting(databasePath);

      try {
        final repository = GameSessionRepository(
          appDatabase: reopenedDatabase,
        );

        final restoredSession = await repository.loadActiveSession();

        expect(restoredSession, isNotNull);

        final restoredGame = restoredSession!.game;

        expect(restoredGame.status, GameStatus.inProgress);
        expect(restoredGame.players, hasLength(4));

        final withdrawnPlayer = restoredGame.players.firstWhere(
              (player) => player.id == 'seat-1',
        );

        expect(withdrawnPlayer.isWithdrawn, isTrue);
        expect(withdrawnPlayer.playerId, 'profile-1');
        expect(withdrawnPlayer.withdrawnAt, isNotNull);

        expect(restoredGame.exitEvents, hasLength(1));

        final exitEvent = restoredGame.exitEvents.single;

        expect(exitEvent.playerId, 'seat-1');
        expect(exitEvent.type, GameExitType.withdrawn);
        expect(exitEvent.reason, isNull);
        expect(exitEvent.isWithdrawal, isTrue);
        expect(exitEvent.isElimination, isFalse);

        // Anche la cronologia delle azioni deve conservare
        // il ritiro come azione distinta.
        expect(restoredSession.actions, hasLength(1));

        final withdrawalAction = restoredSession.actions.single;

        expect(withdrawalAction.type, GameActionType.withdrawal);
        expect(withdrawalAction.playerId, 'seat-1');
        expect(withdrawalAction.amount, 0);
        expect(withdrawalAction.isUndone, isFalse);
      } finally {
        await reopenedDatabase.close();
      }
    },
  );
}

