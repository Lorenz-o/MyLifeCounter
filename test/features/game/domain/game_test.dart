import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_configuration.dart';
import 'package:my_life_counter/features/game/domain/game_exit.dart';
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
    late GameConfiguration configuration;

    setUp(() {
      configuration = GameConfiguration.defaultsFor(GameFormat.commander);

      player1 = GamePlayer(
        id: 'gp-1',
        displayName: 'Player 1',
        startingLife: configuration.startingLife,
        commanderIds: const ['commander-1'],
      );

      player2 = GamePlayer(
        id: 'gp-2',
        displayName: 'Player 2',
        startingLife: configuration.startingLife,
        commanderIds: const ['commander-2', 'commander-3'],
      );

      game = Game(
        id: 'game-1',
        format: GameFormat.commander,
        configuration: configuration,
        players: [player1, player2],
        createdAt: createdAt,
      );
    });
    Game createCasualGame({int playerCount = 2}) {
      final casualConfiguration =
      GameConfiguration.defaultsFor(GameFormat.casual);

      return Game(
        id: 'casual-game',
        format: GameFormat.casual,
        configuration: casualConfiguration,
        players: List.generate(
          playerCount,
              (index) => GamePlayer(
            id: 'casual-player-${index + 1}',
            displayName: 'Player ${index + 1}',
            startingLife: casualConfiguration.startingLife,
          ),
        ),
        createdAt: createdAt,
      );
    }
    test('creates a game in preparing state', () {
      expect(game.status, GameStatus.preparing);
      expect(game.players.length, 2);
      expect(game.startedAt, isNull);
      expect(game.finishedAt, isNull);
      expect(game.exitEvents, isEmpty);
    });

    test('rejects the same commander ID assigned to two players', () {
      final duplicateCommanderPlayer = GamePlayer(
        id: 'gp-3',
        displayName: 'Player 3',
        startingLife: 40,
        commanderIds: const ['commander-1'],
      );

      expect(
        () => game.addPlayer(duplicateCommanderPlayer),
        throwsArgumentError,
      );
    });

    test('rejects damage referencing an unknown commander', () {
      final invalidPlayer = player1.copyWith(
        commanderDamageReceived: const {'unknown-commander': 5},
      );

      expect(
        () => Game(
          id: 'invalid-game',
          format: GameFormat.commander,
          configuration: configuration,
          players: [invalidPlayer, player2],
          createdAt: createdAt,
        ),
        throwsArgumentError,
      );
    });

    test('rejects damage from the player s own commander', () {
      final invalidPlayer = player1.copyWith(
        commanderDamageReceived: const {'commander-1': 5},
      );

      expect(
        () => Game(
          id: 'invalid-game',
          format: GameFormat.commander,
          configuration: configuration,
          players: [invalidPlayer, player2],
          createdAt: createdAt,
        ),
        throwsArgumentError,
      );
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
        configuration: configuration,
        players: [player1],
        createdAt: createdAt,
      );

      expect(
        () => singlePlayerGame.start(startedAt: startedAt),
        throwsStateError,
      );
    });

    test('allows a player to withdraw and completes automatically', () {
      final started = game.start(startedAt: startedAt);
      final updated = started.withdrawPlayer('gp-1', withdrawnAt: finishedAt);

      expect(updated.players.first.isWithdrawn, isTrue);
      expect(updated.players.first.withdrawnAt, finishedAt);
      expect(updated.players.length, 2);

      expect(updated.status, GameStatus.completed);
      expect(updated.winnerIds, {'gp-2'});
      expect(updated.placements['gp-2'], 1);
      expect(updated.placements['gp-1'], 2);
      expect(updated.finishedAt, finishedAt);
      expect(updated.exitEvents, hasLength(1));
      expect(updated.exitEvents.first.type, GameExitType.withdrawn);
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

    test('creates a game with default format configuration', () {
      final newGame = Game.create(
        id: 'game-new',
        format: GameFormat.commander,
        createdAt: createdAt,
      );

      expect(newGame.configuration.startingLife, 40);
      expect(newGame.configuration.commanderEnabled, isTrue);
      expect(newGame.players, isEmpty);
      expect(newGame.status, GameStatus.preparing);
    });

    test('creates players using configured starting life', () {
      final newPlayer = game.createPlayer(
        id: 'gp-new',
        displayName: 'New Player',
      );

      expect(newPlayer.startingLife, 40);
      expect(newPlayer.life, 40);
    });

    test('creates players with multiple commanders', () {
      final newPlayer = game.createPlayer(
        id: 'gp-new',
        displayName: 'New Player',
        commanderIds: ['commander-1', 'commander-2'],
      );

      expect(newPlayer.commanderIds, ['commander-1', 'commander-2']);
    });

    test('normalizes added player life to game configuration', () {
      final player = GamePlayer(
        id: 'gp-3',
        displayName: 'Player 3',
        startingLife: 20,
        life: 10,
      );

      final updated = game.addPlayer(player);

      expect(updated.players.last.startingLife, 40);
      expect(updated.players.last.life, 40);
    });

    test('rejects adding players beyond configured maximum', () {
      var updated = game;

      for (var i = 3; i <= 6; i++) {
        updated = updated.addPlayer(
          GamePlayer(id: 'gp-$i', displayName: 'Player $i', startingLife: 40),
        );
      }

      expect(updated.players.length, 6);

      expect(
        () => updated.addPlayer(
          GamePlayer(id: 'gp-7', displayName: 'Player 7', startingLife: 40),
        ),
        throwsStateError,
      );
    });

    test('updates Casual configuration during preparation', () {
      final casualGame = createCasualGame();

      final newConfiguration = casualGame.configuration.copyWith(
        startingLife: 30,
        maxPlayers: 4,
      );

      final updated = casualGame.updateConfiguration(newConfiguration);

      expect(updated.configuration.startingLife, 30);
      expect(updated.players.first.life, 30);
      expect(updated.players.first.startingLife, 30);
      expect(casualGame.players.first.life, 20);
    });

    test('rejects Casual configuration exceeding current player count', () {
      final casualGame = createCasualGame(playerCount: 4);

      final configurationForTwo = casualGame.configuration.copyWith(
        maxPlayers: 2,
      );

      expect(
            () => casualGame.updateConfiguration(configurationForTwo),
        throwsArgumentError,
      );
    });

    test('rejects starting with unsupported player count', () {
      final restrictiveConfiguration = GameConfiguration(
        startingLife: 20,
        minPlayers: 3,
        maxPlayers: 4,
      );

      final restrictedGame = Game(
        id: 'restricted-game',
        format: GameFormat.standard,
        configuration: restrictiveConfiguration,
        players: [
          GamePlayer(id: 'gp-1', displayName: 'Player 1', startingLife: 20),
          GamePlayer(id: 'gp-2', displayName: 'Player 2', startingLife: 20),
        ],
        createdAt: createdAt,
      );

      expect(
        () => restrictedGame.start(startedAt: startedAt),
        throwsStateError,
      );
    });

    test('cannot update configuration after starting', () {
      final started = game.start(startedAt: startedAt);

      expect(
        () => started.updateConfiguration(
          configuration.copyWith(startingLife: 30),
        ),
        throwsStateError,
      );
    });

    group('Player elimination', () {
      late Game startedGame;

      setUp(() {
        startedGame = game.start(startedAt: startedAt);
      });

      test('eliminates a player when life reaches zero', () {
        final updated = startedGame.adjustPlayerLife('gp-1', -40);

        expect(updated.players.first.life, 0);
        expect(updated.players.first.isEliminated, isTrue);
        expect(
          updated.players.first.resolvedEliminationReason,
          EliminationReason.life,
        );
        expect(updated.players.length, 2);
        expect(startedGame.players.first.life, 40);
      });

      test('eliminates a player at 10 poison counters', () {
        final updated = startedGame.addPoisonCounters('gp-1', 10);

        expect(updated.players.first.poisonCounters, 10);
        expect(updated.players.first.isEliminated, isTrue);
        expect(
          updated.players.first.resolvedEliminationReason,
          EliminationReason.poison,
        );
      });

      test('eliminates a player at 21 damage from one commander', () {
        final updated = startedGame.addCommanderDamage(
          playerId: 'gp-1',
          commanderId: 'commander-2',
          amount: 21,
        );

        expect(updated.players.first.isEliminated, isTrue);
        expect(
          updated.players.first.resolvedEliminationReason,
          EliminationReason.commanderDamage,
        );
      });

      test('does not combine damage from different commanders', () {
        final updated = startedGame
            .addCommanderDamage(
              playerId: 'gp-1',
              commanderId: 'commander-2',
              amount: 15,
            )
            .addCommanderDamage(
              playerId: 'gp-1',
              commanderId: 'commander-3',
              amount: 15,
            );

        expect(updated.players.first.isEliminated, isFalse);
      });

      test('records elimination event with reason and timestamp', () {
        final updated = startedGame.adjustPlayerLife(
          'gp-1',
          -40,
          occurredAt: finishedAt,
        );

        expect(updated.exitEvents, hasLength(1));

        final event = updated.exitEvents.first;

        expect(event.playerId, 'gp-1');
        expect(event.type, GameExitType.eliminated);
        expect(event.reason, EliminationReason.life);
        expect(event.occurredAt, finishedAt);
        expect(event.isElimination, isTrue);
        expect(event.isWithdrawal, isFalse);
      });

      test('records poison elimination with the correct reason', () {
        final updated = startedGame.addPoisonCounters(
          'gp-1',
          10,
          occurredAt: finishedAt,
        );

        expect(updated.exitEvents.single.reason, EliminationReason.poison);
      });

      test('records commander damage elimination with the correct reason', () {
        final updated = startedGame.addCommanderDamage(
          playerId: 'gp-1',
          commanderId: 'commander-2',
          amount: 21,
          occurredAt: finishedAt,
        );

        expect(
          updated.exitEvents.single.reason,
          EliminationReason.commanderDamage,
        );
        expect(updated.status, GameStatus.completed);
        expect(updated.winnerIds, {'gp-2'});
        expect(updated.placements['gp-1'], 2);
        expect(updated.placements['gp-2'], 1);
        expect(updated.finishedAt, finishedAt);
      });

      test('records withdrawals as separate exit events', () {
        final updated = startedGame.withdrawPlayer(
          'gp-1',
          withdrawnAt: finishedAt,
        );

        expect(updated.exitEvents, hasLength(1));

        final event = updated.exitEvents.first;

        expect(event.playerId, 'gp-1');
        expect(event.type, GameExitType.withdrawn);
        expect(event.reason, isNull);
        expect(event.occurredAt, finishedAt);
        expect(event.isWithdrawal, isTrue);
        expect(event.isElimination, isFalse);
      });

      test('automatically completes when one player remains', () {
        final updated = startedGame.adjustPlayerLife(
          'gp-1',
          -40,
          occurredAt: finishedAt,
        );

        expect(updated.status, GameStatus.completed);
        expect(updated.winnerIds, {'gp-2'});
        expect(updated.placements['gp-2'], 1);
        expect(updated.placements['gp-1'], 2);
        expect(updated.finishedAt, finishedAt);
      });

      test('automatically completes when the last opponent withdraws', () {
        final updated = startedGame.withdrawPlayer(
          'gp-1',
          withdrawnAt: finishedAt,
        );

        expect(updated.status, GameStatus.completed);
        expect(updated.winnerIds, {'gp-2'});
        expect(updated.players.first.isWithdrawn, isTrue);
      });

      test('keeps eliminated player in the game', () {
        final updated = startedGame.adjustPlayerLife('gp-1', -40);

        expect(updated.players.length, 2);
        expect(updated.players.first.id, 'gp-1');
        expect(updated.players.first.isEliminated, isTrue);
      });

      test('prevents modifying an eliminated player', () {
        final eliminated = startedGame.adjustPlayerLife('gp-1', -40);

        expect(() => eliminated.adjustPlayerLife('gp-1', 5), throwsStateError);
      });

      test('prevents modifying a withdrawn player', () {
        final withdrawn = startedGame.withdrawPlayer(
          'gp-1',
          withdrawnAt: finishedAt,
        );

        expect(() => withdrawn.adjustPlayerLife('gp-1', -5), throwsStateError);
      });

      test('rejects actions for unknown players', () {
        expect(
          () => startedGame.adjustPlayerLife('unknown', -1),
          throwsArgumentError,
        );
      });

      test('does not allow counter changes before starting', () {
        expect(() => game.addPoisonCounters('gp-1', 1), throwsStateError);
      });
      test('rejects damage from an unknown commander', () {
        expect(
          () => startedGame.addCommanderDamage(
            playerId: 'gp-1',
            commanderId: 'unknown-commander',
            amount: 1,
          ),
          throwsArgumentError,
        );
      });

      test('rejects damage from the player s own commander', () {
        expect(
          () => startedGame.addCommanderDamage(
            playerId: 'gp-1',
            commanderId: 'commander-1',
            amount: 1,
          ),
          throwsArgumentError,
        );
      });
    });

    group('Final placements from exit history', () {
      late Game fourPlayerGame;

      setUp(() {
        fourPlayerGame = game
            .addPlayer(
              GamePlayer(id: 'gp-3', displayName: 'Player 3', startingLife: 40),
            )
            .addPlayer(
              GamePlayer(id: 'gp-4', displayName: 'Player 4', startingLife: 40),
            )
            .start(startedAt: startedAt);
      });

      test('calculates placements from elimination order', () {
        final firstExit = DateTime(2026, 12, 14, 15, 10);
        final secondExit = DateTime(2026, 12, 14, 15, 20);
        final thirdExit = DateTime(2026, 12, 14, 15, 30);

        final updated = fourPlayerGame
            .adjustPlayerLife('gp-1', -40, occurredAt: firstExit)
            .adjustPlayerLife('gp-2', -40, occurredAt: secondExit)
            .adjustPlayerLife('gp-3', -40, occurredAt: thirdExit);

        expect(updated.status, GameStatus.completed);
        expect(updated.winnerIds, {'gp-4'});
        expect(updated.placements['gp-4'], 1);
        expect(updated.placements['gp-3'], 2);
        expect(updated.placements['gp-2'], 3);
        expect(updated.placements['gp-1'], 4);
      });

      test('assigns equal placements to simultaneous eliminations', () {
        final simultaneousExit = DateTime(2026, 12, 14, 15, 10);
        final lastExit = DateTime(2026, 12, 14, 15, 20);

        final updated = fourPlayerGame
            .adjustPlayerLife('gp-1', -40, occurredAt: simultaneousExit)
            .adjustPlayerLife('gp-2', -40, occurredAt: simultaneousExit)
            .adjustPlayerLife('gp-3', -40, occurredAt: lastExit);

        expect(updated.status, GameStatus.completed);
        expect(updated.winnerIds, {'gp-4'});
        expect(updated.placements['gp-4'], 1);
        expect(updated.placements['gp-3'], 2);
        expect(updated.placements['gp-1'], 3);
        expect(updated.placements['gp-2'], 3);
      });

      test('includes voluntary withdrawals in final ranking', () {
        final firstExit = DateTime(2026, 12, 14, 15, 10);
        final secondExit = DateTime(2026, 12, 14, 15, 20);
        final thirdExit = DateTime(2026, 12, 14, 15, 30);

        final updated = fourPlayerGame
            .withdrawPlayer('gp-1', withdrawnAt: firstExit)
            .adjustPlayerLife('gp-2', -40, occurredAt: secondExit)
            .withdrawPlayer('gp-3', withdrawnAt: thirdExit);

        expect(updated.status, GameStatus.completed);
        expect(updated.placements['gp-4'], 1);
        expect(updated.placements['gp-3'], 2);
        expect(updated.placements['gp-2'], 3);
        expect(updated.placements['gp-1'], 4);
      });
    });
  });
}
