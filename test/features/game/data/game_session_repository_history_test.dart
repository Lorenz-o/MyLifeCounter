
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
  late AppDatabase database;
  late GameSessionRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'game_session_history_test_',
    );

    final path =
        '${tempDirectory.path}${Platform.pathSeparator}test.db';

    database = await AppDatabase.openForTesting(path);
    repository = GameSessionRepository(appDatabase: database);
  });

  tearDown(() async {
    await database.close();
    await tempDirectory.delete(recursive: true);
  });

  Future<Game> createGame({
    required String id,
    required DateTime createdAt,
    required GameStatus finalStatus,
  }) async {
    var game = Game.create(
      id: id,
      format: GameFormat.commander,
      createdAt: createdAt,
    );

    game = game.addPlayer(
      game.createPlayer(id: 'seat-1', displayName: 'Giocatore 1'),
    );
    game = game.addPlayer(
      game.createPlayer(id: 'seat-2', displayName: 'Giocatore 2'),
    );

    switch (finalStatus) {
      case GameStatus.preparing:
        break;

      case GameStatus.inProgress:
        game = game.start(startedAt: createdAt.add(const Duration(minutes: 1)));

      case GameStatus.completed:
        game = game.start(startedAt: createdAt.add(const Duration(minutes: 1)));
        game = game.complete(
          placements: const {'seat-1': 1, 'seat-2': 2},
          finishedAt: createdAt.add(const Duration(minutes: 30)),
        );

      case GameStatus.cancelled:
        game = game.cancel(
          cancelledAt: createdAt.add(const Duration(minutes: 1)),
        );

      case GameStatus.abandoned:
        game = game.start(startedAt: createdAt.add(const Duration(minutes: 1)));
        game = game.abandon(
          abandonedAt: createdAt.add(const Duration(minutes: 30)),
        );
    }

    return game;
  }

  Future<void> saveGame(Game game) {
    return repository.save(
      game: game,
      actions: const [],
      tableConfiguration: TableConfiguration(
        playerCount: game.players.length,
      ),
      undoEntries: const [],
    );
  }

  test('history includes completed, abandoned and cancelled games only',
          () async {
        final base = DateTime(2026, 12, 1, 10);

        final completed = await createGame(
          id: 'completed',
          createdAt: base,
          finalStatus: GameStatus.completed,
        );

        final abandoned = await createGame(
          id: 'abandoned',
          createdAt: base.add(const Duration(days: 1)),
          finalStatus: GameStatus.abandoned,
        );

        final cancelled = await createGame(
          id: 'cancelled',
          createdAt: base.add(const Duration(days: 2)),
          finalStatus: GameStatus.cancelled,
        );

        final active = await createGame(
          id: 'active',
          createdAt: base.add(const Duration(days: 3)),
          finalStatus: GameStatus.inProgress,
        );

        await saveGame(completed);
        await saveGame(abandoned);
        await saveGame(cancelled);
        await saveGame(active);

        final history = await repository.loadHistory();

        expect(
          history.map((game) => game.id).toSet(),
          {'completed', 'abandoned', 'cancelled'},
        );

        expect(
          history.any((game) => game.status == GameStatus.inProgress),
          isFalse,
        );
        expect(history, hasLength(3));
      });

  test('history is ordered by creation date descending', () async {
    final base = DateTime(2026, 12, 1, 10);

    for (var i = 1; i <= 3; i++) {
      await saveGame(
        await createGame(
          id: 'game-$i',
          createdAt: base.add(Duration(days: i)),
          finalStatus: GameStatus.completed,
        ),
      );
    }

    final history = await repository.loadHistory();

    expect(
      history.map((game) => game.id).toList(),
      ['game-3', 'game-2', 'game-1'],
    );
  });

  test('history respects the requested limit', () async {
    final base = DateTime(2026, 12, 1, 10);

    for (var i = 1; i <= 4; i++) {
      await saveGame(
        await createGame(
          id: 'game-$i',
          createdAt: base.add(Duration(days: i)),
          finalStatus: GameStatus.completed,
        ),
      );
    }

    final history = await repository.loadHistory(limit: 2);

    expect(history, hasLength(2));
    expect(
      history.map((game) => game.id).toList(),
      ['game-4', 'game-3'],
    );
  });

  test('history rejects zero or negative limits', () async {
    await expectLater(
      repository.loadHistory(limit: 0),
      throwsArgumentError,
    );

    await expectLater(
      repository.loadHistory(limit: -1),
      throwsArgumentError,
    );
  });

  test('completed games excludes abandoned and cancelled sessions',
          () async {
        final base = DateTime(2026, 12, 1, 10);

        await saveGame(
          await createGame(
            id: 'completed',
            createdAt: base,
            finalStatus: GameStatus.completed,
          ),
        );

        await saveGame(
          await createGame(
            id: 'abandoned',
            createdAt: base.add(const Duration(days: 1)),
            finalStatus: GameStatus.abandoned,
          ),
        );

        await saveGame(
          await createGame(
            id: 'cancelled',
            createdAt: base.add(const Duration(days: 2)),
            finalStatus: GameStatus.cancelled,
          ),
        );

        final completedGames = await repository.loadAllCompletedGames();

        expect(completedGames, hasLength(1));
        expect(completedGames.single.id, 'completed');
        expect(completedGames.single.status, GameStatus.completed);
      });

  test('deletes only the requested session', () async {
    final base = DateTime(2026, 12, 1, 10);

    await saveGame(
      await createGame(
        id: 'game-1',
        createdAt: base,
        finalStatus: GameStatus.completed,
      ),
    );

    await saveGame(
      await createGame(
        id: 'game-2',
        createdAt: base.add(const Duration(days: 1)),
        finalStatus: GameStatus.abandoned,
      ),
    );

    await repository.deleteSession('game-1');

    expect(await repository.loadSession('game-1'), isNull);
    expect(await repository.loadSession('game-2'), isNotNull);

    final history = await repository.loadHistory();

    expect(history, hasLength(1));
    expect(history.single.id, 'game-2');
  });

  test('deleting a nonexistent session is harmless', () async {
    await repository.deleteSession('missing-game');

    expect(await repository.loadHistory(), isEmpty);
  });
}

