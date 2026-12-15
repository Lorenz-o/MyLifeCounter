import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/presentation/controllers/game_session_controller.dart';

void main() {
  group('GameSessionController', () {
    late GameSessionController controller;

    setUp(() {
      controller = GameSessionController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('starts a four-player Commander game', () {
      final game = controller.game;

      expect(game.format, GameFormat.commander);
      expect(game.players, hasLength(4));
      expect(game.isInProgress, isTrue);

      for (final player in game.players) {
        expect(player.life, 40);
        expect(player.commanderIds, isNotEmpty);
      }
    });

    test('updates player life', () {
      controller.adjustLife('seat-1', -1);

      expect(controller.game.players.first.life, 39);
    });

    test('supports ten-point life changes', () {
      controller.adjustLife('seat-1', 10);

      expect(controller.game.players.first.life, 50);
    });

    test('adds poison counters', () {
      controller.addPoison('seat-1', 3);

      expect(controller.game.players.first.poisonCounters, 3);
    });

    test('tracks Commander damage by commander ID', () {
      controller.addCommanderDamage(
        playerId: 'seat-1',
        commanderId: 'commander-seat-2',
        amount: 5,
      );

      expect(
        controller
            .game
            .players
            .first
            .commanderDamageReceived['commander-seat-2'],
        5,
      );
    });

    test('starts a Standard game with two players and 20 life', () {
      controller.startNewGame(format: GameFormat.standard, playerCount: 2);

      expect(controller.game.format, GameFormat.standard);
      expect(controller.game.players, hasLength(2));
      expect(controller.game.players.first.life, 20);
    });

    test('starts a Two-Headed Giant game with two teams', () {
      controller.startNewGame(
        format: GameFormat.twoHeadedGiant,
        playerCount: 4,
      );

      expect(controller.game.players, hasLength(4));
      expect(controller.game.teams, hasLength(2));
      expect(controller.game.teams.first.life, 30);
    });

    test('shares life between Two-Headed Giant teammates', () {
      controller.startNewGame(
        format: GameFormat.twoHeadedGiant,
        playerCount: 4,
      );

      controller.adjustLife('seat-1', -5);

      expect(controller.game.teams.first.life, 25);
      expect(controller.game.teams.last.life, 30);
    });

    test('shares poison threshold between Two-Headed Giant teammates', () {
      controller.startNewGame(
        format: GameFormat.twoHeadedGiant,
        playerCount: 4,
      );

      controller.addPoison('seat-1', 8);
      controller.addPoison('seat-2', 7);

      expect(
        controller.game.teams.first.poisonCountersFor(controller.game.players),
        15,
      );

      expect(controller.game.isCompleted, isTrue);
    });
  });
}
