import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_counter_adjustments.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';

void main() {
  group('GameCounterAdjustments', () {
    late Game game;

    setUp(() {
      final createdAt = DateTime(2026, 12, 15);

      game = Game.create(
        id: 'counter-test',
        format: GameFormat.commander,
        createdAt: createdAt,
      );

      game = game.addPlayer(
        game.createPlayer(
          id: 'player-1',
          displayName: 'Player 1',
          commanderIds: const ['commander-1'],
        ),
      );

      game = game.addPlayer(
        game.createPlayer(
          id: 'player-2',
          displayName: 'Player 2',
          commanderIds: const ['commander-2', 'commander-3'],
        ),
      );

      game = game.start(startedAt: DateTime(2026, 12, 15, 10));
    });

    test('increases and decreases poison counters', () {
      final updated = game
          .adjustPoisonCounters('player-1', 3)
          .adjustPoisonCounters('player-1', -1);

      expect(updated.players.first.poisonCounters, 2);
    });


    test('reverses poison elimination and reopens a completed game', () {
      final eliminated = game.addPoisonCounters('player-1', 10);

      expect(eliminated.status.name, 'completed');
      expect(eliminated.players.first.isEliminated, isTrue);

      final restored = eliminated.adjustPoisonCounters('player-1', -1);

      expect(restored.status.name, 'inProgress');
      expect(restored.players.first.poisonCounters, 9);
      expect(restored.players.first.isEliminated, isFalse);
      expect(restored.exitEvents, isEmpty);
      expect(restored.placements, isEmpty);
    });

    test('does not allow poison counters below zero', () {
      expect(
        () => game.adjustPoisonCounters('player-1', -1),
        throwsArgumentError,
      );
    });

    test('increases and decreases commander damage', () {
      final updated = game
          .adjustCommanderDamage(
            playerId: 'player-1',
            commanderId: 'commander-2',
            amount: 8,
          )
          .adjustCommanderDamage(
            playerId: 'player-1',
            commanderId: 'commander-2',
            amount: -3,
          );

      expect(updated.players.first.commanderDamageReceived['commander-2'], 5);
      expect(
        updated.players.first.life,
        game.configuration.startingLife - 5,
      );
    });

    test('Commander damage also reduces life and a correction restores it', () {
      final damaged = game.adjustCommanderDamage(
        playerId: 'player-1',
        commanderId: 'commander-2',
        amount: 21,
      );

      expect(damaged.players.first.life, game.configuration.startingLife - 21);
      expect(damaged.players.first.commanderDamageReceived['commander-2'], 21);
      expect(damaged.players.first.isEliminated, isTrue);
      expect(damaged.status.name, 'completed');

      final corrected = damaged.adjustCommanderDamage(
        playerId: 'player-1',
        commanderId: 'commander-2',
        amount: -1,
      );

      expect(corrected.players.first.life, game.configuration.startingLife - 20);
      expect(corrected.players.first.commanderDamageReceived['commander-2'], 20);
      expect(corrected.players.first.isEliminated, isFalse);
      expect(corrected.status.name, 'inProgress');
      expect(corrected.exitEvents, isEmpty);
      expect(corrected.placements, isEmpty);
    });

    test('keeps damage from different commanders separate', () {
      final updated = game
          .adjustCommanderDamage(
            playerId: 'player-1',
            commanderId: 'commander-2',
            amount: 12,
          )
          .adjustCommanderDamage(
            playerId: 'player-1',
            commanderId: 'commander-3',
            amount: 9,
          );

      final player = updated.players.first;

      expect(player.commanderDamageReceived['commander-2'], 12);
      expect(player.commanderDamageReceived['commander-3'], 9);
      expect(player.isEliminated, isFalse);
    });

    test('does not allow commander damage below zero', () {
      expect(
        () => game.adjustCommanderDamage(
          playerId: 'player-1',
          commanderId: 'commander-2',
          amount: -1,
        ),
        throwsArgumentError,
      );
    });

    test('removes a commander entry when damage returns to zero', () {
      final updated = game
          .adjustCommanderDamage(
            playerId: 'player-1',
            commanderId: 'commander-2',
            amount: 1,
          )
          .adjustCommanderDamage(
            playerId: 'player-1',
            commanderId: 'commander-2',
            amount: -1,
          );

      expect(
        updated.players.first.commanderDamageReceived.containsKey(
          'commander-2',
        ),
        isFalse,
      );
    });

    test('does not change the original game', () {
      final updated = game.adjustPoisonCounters('player-1', 2);

      expect(game.players.first.poisonCounters, 0);
      expect(updated.players.first.poisonCounters, 2);
    });
  });
}
