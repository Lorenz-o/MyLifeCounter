import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/game_status.dart';
import 'package:my_life_counter/features/game/presentation/controllers/game_session_controller.dart';

void main() {
  group('GameSessionController preparation', () {
    late GameSessionController controller;

    setUp(() {
      controller = GameSessionController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('prepares a Commander game without starting it', () {
      controller.prepareNewGame(
        format: GameFormat.commander,
        playerCount: 4,
      );

      expect(controller.game.status, GameStatus.preparing);
      expect(controller.game.players, hasLength(4));
      expect(controller.game.startedAt, isNull);

      for (final player in controller.game.players) {
        expect(player.life, 40);
        expect(player.commanderIds, isNotEmpty);
      }
    });

    test('starts a prepared game', () {
      controller.prepareNewGame(
        format: GameFormat.standard,
        playerCount: 2,
      );

      controller.startPreparedGame();

      expect(controller.game.status, GameStatus.inProgress);
      expect(controller.game.startedAt, isNotNull);
      expect(controller.game.players, hasLength(2));
    });

    test('cancels a prepared game', () {
      controller.prepareNewGame(
        format: GameFormat.commander,
        playerCount: 4,
      );

      controller.cancelPreparedGame();

      expect(controller.game.status, GameStatus.cancelled);
      expect(controller.game.finishedAt, isNotNull);
    });

    test('does not allow starting a game twice', () {
      controller.prepareNewGame(
        format: GameFormat.standard,
        playerCount: 2,
      );

      controller.startPreparedGame();

      expect(
        controller.startPreparedGame,
        throwsStateError,
      );
    });

    test('does not allow cancelling a started game', () {
      controller.prepareNewGame(
        format: GameFormat.standard,
        playerCount: 2,
      );

      controller.startPreparedGame();

      expect(
        controller.cancelPreparedGame,
        throwsStateError,
      );
    });

    test('prepares Two-Headed Giant with two teams', () {
      controller.prepareNewGame(
        format: GameFormat.twoHeadedGiant,
        playerCount: 4,
      );

      expect(controller.game.status, GameStatus.preparing);
      expect(controller.game.players, hasLength(4));
      expect(controller.game.teams, hasLength(2));

      controller.startPreparedGame();

      expect(controller.game.status, GameStatus.inProgress);
    });
  });
}
