
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:my_life_counter/features/game/data/game_session_repository.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/table_configuration.dart';
import 'package:my_life_counter/features/game/presentation/controllers/game_session_controller.dart';
import 'package:my_life_counter/features/players/data/player_repository.dart';
import 'package:my_life_counter/features/players/domain/player.dart';

void main() {
  late Directory tempDirectory;
  late String databasePath;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'my_life_counter_recovery_test_',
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
    'recovers controller state, profile association and undo after restart',
        () async {
      final firstDatabase =
      await AppDatabase.openForTesting(databasePath);

      try {
        final playerRepository = PlayerRepository(
          appDatabase: firstDatabase,
        );

        final sessionRepository = GameSessionRepository(
          appDatabase: firstDatabase,
        );

        await playerRepository.save(
          Player(
            id: 'profile-1',
            name: 'Giocatore Uno',
            createdAt: DateTime(2026, 12, 16, 10),
          ),
        );

        final controller = await GameSessionController.initialize(
          repository: sessionRepository,
        );

        try {
          await controller.flushPersistence();

          controller.updatePlayerProfile(
            gamePlayerId: 'seat-1',
            profileId: 'profile-1',
          );

          controller.adjustLife('seat-1', -3);

          controller.setTableLayout(
            TableLayoutPreset.threeColumns,
          );

          controller.togglePlayerRotation(1);

          await controller.flushPersistence();

          expect(controller.game.players.first.life, 37);
          expect(controller.canUndo, isTrue);
        } finally {
          await controller.shutdown();
        }
      } catch (_) {
        // La chiusura del controller gestisce già il database
        // quando l'inizializzazione è arrivata a buon fine.
        rethrow;
      }

      // Simula un nuovo avvio dell'app con un nuovo database handle.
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

        expect(recoveredController.game.players.first.life, 37);
        expect(recoveredController.actions, hasLength(1));
        expect(recoveredController.canUndo, isTrue);

        expect(
          recoveredController.tableConfiguration.layout,
          TableLayoutPreset.threeColumns,
        );

        expect(
          recoveredController.tableConfiguration.rotatedPlayers,
          contains(1),
        );

        final restoredPlayer = recoveredController.game.players
            .firstWhere((player) => player.id == 'seat-1');

        expect(restoredPlayer.playerId, 'profile-1');
        expect(restoredPlayer.displayName, 'Giocatore 1');

        // Conferma il ripristino della partita.
        recoveredController.resumeRecoveredSession();

        expect(recoveredController.hasRecoverableSession, isFalse);

        // Verifica che Undo funzioni anche dopo il riavvio.
        expect(recoveredController.undo(), isTrue);

        expect(
          recoveredController.game.players.first.life,
          40,
        );

        expect(
          recoveredController.game.players.first.playerId,
          'profile-1',
        );

        expect(recoveredController.actions.first.isUndone, isTrue);

        await recoveredController.flushPersistence();
      } finally {
        await recoveredController.shutdown();
      }
    },
  );
}

