
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:my_life_counter/features/game/data/game_session_repository.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/game_status.dart';
import 'package:my_life_counter/features/game/domain/table_configuration.dart';

void main() {
  late Directory tempDirectory;
  late String databasePath;
  late AppDatabase database;
  late GameSessionRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'my_life_counter_repository_test_',
    );

    databasePath =
    '${tempDirectory.path}${Platform.pathSeparator}test.db';

    database = await AppDatabase.openForTesting(databasePath);

    repository = GameSessionRepository(
      appDatabase: database,
    );
  });

  tearDown(() async {
    await database.close();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<void> saveGame(Game game) async {
    await repository.save(
      game: game,
      actions: const [],
      tableConfiguration: TableConfiguration(
        playerCount: game.players.length,
      ),
      undoEntries: const [],
    );
  }

  Game createGame({
    required String id,
    required DateTime createdAt,
    required GameStatus targetStatus,
  }) {
    var game = Game.create(
      id: id,
      format: GameFormat.commander,
      createdAt: createdAt,
    );

    game = game.addPlayer(
      game.createPlayer(
        id: 'seat-1',
        displayName: 'Giocatore Uno',
        playerId: 'profile-$id-1',
      ),
    );

    game = game.addPlayer(
      game.createPlayer(
        id: 'seat-2',
        displayName: 'Giocatore Due',
        playerId: 'profile-$id-2',
      ),
    );

    if (targetStatus == GameStatus.cancelled) {
      return game.cancel(
        cancelledAt: createdAt.add(const Duration(minutes: 2)),
      );
    }

    game = game.start(
      startedAt: createdAt.add(const Duration(minutes: 1)),
    );

    switch (targetStatus) {
      case GameStatus.inProgress:
        return game;

      case GameStatus.abandoned:
        return game.abandon(
          abandonedAt: createdAt.add(const Duration(minutes: 2)),
        );

      case GameStatus.completed:
        return game.adjustPlayerLife(
          'seat-1',
          -40,
          occurredAt: createdAt.add(const Duration(minutes: 2)),
        );

      case GameStatus.preparing:
      case GameStatus.cancelled:
        throw ArgumentError(
          'Unsupported target status: $targetStatus',
        );
    }
  }

  test(
    'history filters terminal games, orders by creation date and applies limit',
        () async {
      final completed = createGame(
        id: 'completed-game',
        createdAt: DateTime(2026, 12, 1),
        targetStatus: GameStatus.completed,
      );

      final abandoned = createGame(
        id: 'abandoned-game',
        createdAt: DateTime(2026, 12, 2),
        targetStatus: GameStatus.abandoned,
      );

      final cancelled = createGame(
        id: 'cancelled-game',
        createdAt: DateTime(2026, 12, 3),
        targetStatus: GameStatus.cancelled,
      );

      final active = createGame(
        id: 'active-game',
        createdAt: DateTime(2026, 12, 4),
        targetStatus: GameStatus.inProgress,
      );

      // Salvataggio intenzionalmente non ordinato.
      await saveGame(abandoned);
      await saveGame(active);
      await saveGame(completed);
      await saveGame(cancelled);

      final history = await repository.loadHistory();

      expect(history, hasLength(3));

      expect(
        history.map((game) => game.id).toList(),
        [
          'cancelled-game',
          'abandoned-game',
          'completed-game',
        ],
      );

      expect(
        history.any((game) => game.status == GameStatus.inProgress),
        isFalse,
      );

      final limitedHistory = await repository.loadHistory(limit: 2);

      expect(limitedHistory, hasLength(2));
      expect(
        limitedHistory.map((game) => game.id).toList(),
        [
          'cancelled-game',
          'abandoned-game',
        ],
      );

      expect(
            () => repository.loadHistory(limit: 0),
        throwsArgumentError,
      );

      expect(
            () => repository.loadHistory(limit: -1),
        throwsArgumentError,
      );
    },
  );

  test(
    'loads sessions by ID and separates active from completed games',
        () async {
      final completed = createGame(
        id: 'completed-game',
        createdAt: DateTime(2026, 12, 1),
        targetStatus: GameStatus.completed,
      );

      final active = createGame(
        id: 'active-game',
        createdAt: DateTime(2026, 12, 2),
        targetStatus: GameStatus.inProgress,
      );

      await saveGame(completed);
      await saveGame(active);

      final loadedCompleted = await repository.loadSession(
        'completed-game',
      );

      expect(loadedCompleted, isNotNull);
      expect(loadedCompleted!.game.status, GameStatus.completed);
      expect(loadedCompleted.game.winnerIds, {'seat-2'});

      final loadedActive = await repository.loadSession('active-game');

      expect(loadedActive, isNotNull);
      expect(loadedActive!.game.status, GameStatus.inProgress);

      expect(
        await repository.loadSession('missing-game'),
        isNull,
      );

      final activeSession = await repository.loadActiveSession();

      expect(activeSession, isNotNull);
      expect(activeSession!.game.id, 'active-game');

      final completedGames = await repository.loadAllCompletedGames();

      expect(completedGames, hasLength(1));
      expect(completedGames.single.id, 'completed-game');
    },
  );

  test(
    'deletes a session without deleting other sessions',
        () async {
      final first = createGame(
        id: 'game-to-delete',
        createdAt: DateTime(2026, 12, 1),
        targetStatus: GameStatus.completed,
      );

      final second = createGame(
        id: 'game-to-keep',
        createdAt: DateTime(2026, 12, 2),
        targetStatus: GameStatus.abandoned,
      );

      await saveGame(first);
      await saveGame(second);

      await repository.deleteSession('game-to-delete');

      expect(
        await repository.loadSession('game-to-delete'),
        isNull,
      );

      final history = await repository.loadHistory();

      expect(history, hasLength(1));
      expect(history.single.id, 'game-to-keep');

      // Eliminare una sessione inesistente non deve eliminare
      // o modificare le altre sessioni.
      await repository.deleteSession('missing-game');

      expect(
        (await repository.loadHistory()).single.id,
        'game-to-keep',
      );
    },
  );
  test(
    'clears unfinished sessions while preserving completed history',
    () async {
      final completed = createGame(
        id: 'completed-game',
        createdAt: DateTime(2026, 12, 1),
        targetStatus: GameStatus.completed,
      );
      final active = createGame(
        id: 'active-game',
        createdAt: DateTime(2026, 12, 2),
        targetStatus: GameStatus.inProgress,
      );
      var preparing = Game.create(
        id: 'preparing-game',
        format: GameFormat.commander,
        createdAt: DateTime(2026, 12, 3),
      );
      preparing = preparing.addPlayer(
        preparing.createPlayer(id: 'seat-1', displayName: 'Giocatore 1'),
      );

      await saveGame(completed);
      await saveGame(active);
      await saveGame(preparing);

      await repository.clearActiveSessions();

      expect(await repository.loadSession('active-game'), isNull);
      expect(await repository.loadSession('preparing-game'), isNull);
      expect((await repository.loadHistory()).map((game) => game.id),
          ['completed-game']);
    },
  );

}


