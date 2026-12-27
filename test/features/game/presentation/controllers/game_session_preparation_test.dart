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
    test('does not allow changing an official format configuration', () {
      controller.prepareNewGame(
        format: GameFormat.standard,
        playerCount: 2,
      );

      expect(
            () => controller.updatePreparedConfiguration(
          startingLife: 30,
          minPlayers: 2,
          maxPlayers: 2,
        ),
        throwsStateError,
      );

      expect(controller.game.configuration.startingLife, 20);
    });

    test('allows Casual starting life customization', () {
      controller.prepareNewGame(
        format: GameFormat.casual,
        playerCount: 4,
      );

      controller.updateCasualStartingLife(30);

      expect(controller.game.configuration.startingLife, 30);

      for (final player in controller.game.players) {
        expect(player.startingLife, 30);
        expect(player.life, 30);
      }
    });

    test('allows adding players to Casual up to six', () {
      controller.prepareNewGame(
        format: GameFormat.casual,
        playerCount: 4,
      );

      controller.addCasualPlayer();
      controller.addCasualPlayer();

      expect(controller.game.players, hasLength(6));
      expect(controller.tableConfiguration.playerCount, 6);
    });


    test('allows Casual to use the full preparation configuration', () {
      controller.prepareNewGame(format: GameFormat.casual, playerCount: 4);
      controller.updatePreparedConfiguration(
        startingLife: 25,
        minPlayers: 2,
        maxPlayers: 6,
        teamMode: true,
        sharedTeamLife: true,
        commanderEnabled: true,
        customRules: const ['Niente mulligan gratuito'],
      );
      expect(controller.game.configuration.startingLife, 25);
      expect(controller.game.configuration.customRules, ['Niente mulligan gratuito']);
      expect(controller.game.teams, hasLength(2));
      expect(controller.game.players.every((player) => player.commanderIds.isNotEmpty), isTrue);
    });

    test('adds and removes participants while preserving Custom teams', () {
      controller.prepareNewGame(format: GameFormat.custom, playerCount: 4);
      controller.updatePreparedConfiguration(
        startingLife: 30,
        minPlayers: 2,
        maxPlayers: 6,
        teamMode: true,
        sharedTeamLife: true,
      );
      controller.addCasualPlayer();
      expect(controller.game.players, hasLength(5));
      expect(controller.game.teams.fold<int>(0, (total, team) => total + team.playerCount), 5);
      controller.removeCasualPlayer();
      expect(controller.game.players, hasLength(4));
      expect(controller.game.teams, hasLength(2));
      expect(controller.game.teams.every((team) => team.playerCount >= 1), isTrue);
    });

    test('supports Commander damage in configurable formats but not Duel Commander', () {
      controller.prepareNewGame(format: GameFormat.custom, playerCount: 2);
      controller.updatePreparedConfiguration(
        startingLife: 20,
        minPlayers: 2,
        maxPlayers: 6,
        commanderEnabled: true,
      );
      expect(controller.game.usesCommanderDamage, isTrue);
      controller.prepareNewGame(format: GameFormat.duelCommander, playerCount: 2);
      expect(controller.game.usesCommanderDamage, isFalse);
    });

    test('allows Custom starting life and participant count changes', () {
      controller.prepareNewGame(
        format: GameFormat.custom,
        playerCount: 3,
      );

      controller.updateCasualStartingLife(30);
      controller.addCasualPlayer();
      controller.removeCasualPlayer();

      expect(controller.game.configuration.startingLife, 30);
      expect(controller.game.players, hasLength(3));
      expect(controller.game.players.every((player) => player.life == 30), isTrue);
    });

    test('configures Custom teams and shared team life before starting', () {
      controller.prepareNewGame(
        format: GameFormat.custom,
        playerCount: 4,
      );

      controller.updatePreparedConfiguration(
        startingLife: 35,
        minPlayers: 4,
        maxPlayers: 4,
        teamMode: true,
        sharedTeamLife: true,
        commanderEnabled: true,
        customRules: const ['Regola di prova'],
      );

      expect(controller.game.teams, hasLength(2));
      expect(controller.game.teams.map((team) => team.playerCount), everyElement(2));
      expect(controller.game.configuration.customRules, ['Regola di prova']);
      expect(controller.game.configuration.commanderEnabled, isTrue);

      controller.startPreparedGame();
      expect(controller.game.status, GameStatus.inProgress);
      expect(controller.game.usesSharedTeamLife, isTrue);
    });

    test('moves Custom players between teams and keeps both teams valid', () {
      controller.prepareNewGame(
        format: GameFormat.custom,
        playerCount: 4,
      );
      controller.updatePreparedConfiguration(
        startingLife: 30,
        minPlayers: 4,
        maxPlayers: 4,
        teamMode: true,
        sharedTeamLife: true,
      );

      final movedPlayer = controller.game.teams.first.playerIds.first;
      controller.moveCustomPlayerToTeam(
        playerId: movedPlayer,
        teamIndex: 1,
      );

      expect(controller.game.teams[0].playerCount, 1);
      expect(controller.game.teams[1].playerCount, 3);
      expect(controller.game.players.firstWhere(
        (player) => player.id == movedPlayer,
      ).teamId, controller.game.teams[1].id);
    });

    test('does not allow adding more than six Casual players', () {
      controller.prepareNewGame(
        format: GameFormat.casual,
        playerCount: 6,
      );

      expect(
        controller.addCasualPlayer,
        throwsStateError,
      );

      expect(controller.game.players, hasLength(6));
    });

    test('allows removing Casual players down to two', () {
      controller.prepareNewGame(
        format: GameFormat.casual,
        playerCount: 4,
      );

      controller.removeCasualPlayer();
      controller.removeCasualPlayer();

      expect(controller.game.players, hasLength(2));
      expect(controller.tableConfiguration.playerCount, 2);
    });

    test('does not allow removing Casual players below two', () {
      controller.prepareNewGame(
        format: GameFormat.casual,
        playerCount: 2,
      );

      expect(
        controller.removeCasualPlayer,
        throwsStateError,
      );

      expect(controller.game.players, hasLength(2));
    });

    test('does not allow Casual customization in an official format', () {
      controller.prepareNewGame(
        format: GameFormat.commander,
        playerCount: 4,
      );

      expect(
            () => controller.updateCasualStartingLife(30),
        throwsStateError,
      );

      expect(
        controller.addCasualPlayer,
        throwsStateError,
      );

      expect(
        controller.removeCasualPlayer,
        throwsStateError,
      );
    });

    test('keeps Casual configuration changes before game start', () {
      controller.prepareNewGame(
        format: GameFormat.casual,
        playerCount: 3,
      );

      controller.updateCasualStartingLife(25);
      controller.addCasualPlayer();

      controller.startPreparedGame();

      expect(controller.game.status, GameStatus.inProgress);
      expect(controller.game.players, hasLength(4));
      expect(controller.game.configuration.startingLife, 25);
      expect(
        controller.game.players.every((player) => player.life == 25),
        isTrue,
      );
    });
  });
}
