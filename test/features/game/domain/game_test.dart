import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/game_player.dart';
import 'package:my_life_counter/features/game/domain/game_status.dart';

void main() {
  group('Game', () {
    final createdAt = DateTime(2026, 12, 14);
    final startedAt = DateTime(2026, 12, 14, 15);
    final finishedAt = DateTime(2026, 12, 14, 16);

    late Game game;
    late GamePlayer player1;
    late GamePlayer player2;

    setUp(() {
      player1 = GamePlayer(
        id: 'gp-1',
        displayName: 'Player 1',
        startingLife: 40,
      );

      player2 = GamePlayer(
        id: 'gp-2',
        displayName: 'Player 2',
        startingLife: 40,
      );

      game = Game(
        id: 'game-1',
        format: GameFormat.commander,
        players: [player1, player2],
        createdAt: createdAt,
      );
    });

    test('creates a game in preparing state', () {
      expect(game.status, GameStatus.preparing);
      expect(game.players.length, 2);
      expect(game.startedAt, isNull);
      expect(game.finishedAt, isNull);
    });

    test('adds a player during preparation', () {
      final player3 = GamePlayer(
        id: 'gp-3',
        displayName: 'Player 3',
        startingLife: 40,
      );

      final updated = game.addPlayer(player3);

      expect(updated.players.length, 3);
      expect(game.players.length, 2);
    });

    test('removes a player during preparation', () {
      final updated = game.removePlayer('gp-2');

      expect(updated.players.length, 1);
      expect(updated.players.first.id, 'gp-1');
    });

    test('rejects duplicate player IDs', () {
      expect(() => game.addPlayer(player1), throwsArgumentError);
    });

    test('starts with at least two players', () {
      final updated = game.start(startedAt: startedAt);

      expect(updated.status, GameStatus.inProgress);
      expect(updated.startedAt, startedAt);
    });

    test('rejects starting with fewer than two players', () {
      final singlePlayerGame = Game(
        id: 'game-2',
        format: GameFormat.commander,
        players: [player1],
        createdAt: createdAt,
      );

      expect(
        () => singlePlayerGame.start(startedAt: startedAt),
        throwsStateError,
      );
    });

    test('allows a player to withdraw', () {
      final started = game.start(startedAt: startedAt);
      final updated = started.withdrawPlayer('gp-1', withdrawnAt: finishedAt);

      expect(updated.players.first.isWithdrawn, isTrue);
      expect(updated.players.first.withdrawnAt, finishedAt);
      expect(updated.players.length, 2);
    });

    test('completes with winners and final placements', () {
      final started = game.start(startedAt: startedAt);

      final completed = started.complete(
        placements: {'gp-1': 1, 'gp-2': 2},
        finishedAt: finishedAt,
      );

      expect(completed.status, GameStatus.completed);
      expect(completed.winnerIds, {'gp-1'});
      expect(completed.placements['gp-2'], 2);
    });

    test('supports tied winners', () {
      final started = game.start(startedAt: startedAt);

      final completed = started.complete(
        placements: {'gp-1': 1, 'gp-2': 1},
        finishedAt: finishedAt,
      );

      expect(completed.winnerIds, {'gp-1', 'gp-2'});
    });

    test('cancels a game before starting', () {
      final cancelled = game.cancel(cancelledAt: startedAt);

      expect(cancelled.status, GameStatus.cancelled);
      expect(cancelled.finishedAt, startedAt);
    });

    test('abandons a game after starting', () {
      final started = game.start(startedAt: startedAt);
      final abandoned = started.abandon(abandonedAt: finishedAt);

      expect(abandoned.status, GameStatus.abandoned);
      expect(abandoned.finishedAt, finishedAt);
      expect(abandoned.winnerIds, isEmpty);
    });

    test('does not allow adding players after starting', () {
      final started = game.start(startedAt: startedAt);

      final player3 = GamePlayer(
        id: 'gp-3',
        displayName: 'Player 3',
        startingLife: 40,
      );

      expect(() => started.addPlayer(player3), throwsStateError);
    });

    test('does not allow removing players after starting', () {
      final started = game.start(startedAt: startedAt);

      expect(() => started.removePlayer('gp-1'), throwsStateError);
    });

    test('does not allow withdrawing twice', () {
      final started = game.start(startedAt: startedAt);
      final withdrawn = started.withdrawPlayer('gp-1', withdrawnAt: finishedAt);

      expect(
        () => withdrawn.withdrawPlayer('gp-1', withdrawnAt: finishedAt),
        throwsStateError,
      );
    });

    test('does not allow completing a cancelled game', () {
      final cancelled = game.cancel(cancelledAt: startedAt);

      expect(
        () => cancelled.complete(
          placements: {'gp-1': 1, 'gp-2': 2},
          finishedAt: finishedAt,
        ),
        throwsStateError,
      );
    });

    test('rejects placements containing unknown players', () {
      final started = game.start(startedAt: startedAt);

      expect(
        () => started.complete(
          placements: {'gp-1': 1, 'unknown': 2},
          finishedAt: finishedAt,
        ),
        throwsArgumentError,
      );
    });
  });
}
