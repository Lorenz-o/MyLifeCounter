import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_counter_adjustments.dart';
import 'package:my_life_counter/features/game/domain/game_configuration.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/game_player.dart';
import 'package:my_life_counter/features/game/domain/game_team.dart';
import 'package:my_life_counter/features/game/domain/game_status.dart';


void main() {
  group('Two-Headed Giant rules', () {
    final createdAt = DateTime(2026, 12, 16, 10);
    final startedAt = DateTime(2026, 12, 16, 10, 1);

    Game createGame({
      GameFormat format = GameFormat.twoHeadedGiant,
    }) {
      final configuration = GameConfiguration.defaultsFor(format);

      var game = Game.create(
        id: '2hg-test',
        format: format,
        createdAt: createdAt,
      );

      for (var i = 1; i <= 4; i++) {
        game = game.addPlayer(
          game.createPlayer(
            id: 'p$i',
            displayName: 'Player $i',
            commanderIds: format == GameFormat.twoHeadedGiantCommander
                ? ['commander-p$i']
                : const [],
          ),
        );
      }

      game = game.addTeam(
        GameTeam(
          id: 'team-a',
          name: 'Team A',
          playerIds: const ['p1', 'p2'],
          startingLife: configuration.startingLife,
        ),
      );

      game = game.addTeam(
        GameTeam(
          id: 'team-b',
          name: 'Team B',
          playerIds: const ['p3', 'p4'],
          startingLife: configuration.startingLife,
        ),
      );

      return game.start(startedAt: startedAt);
    }

    test('commander damage is shared across teammates', () {
      final initial = createGame(
        format: GameFormat.twoHeadedGiantCommander,
      );
      expect(initial.teams.map((team) => team.life), everyElement(60));

      final updated = initial.addCommanderDamage(
        playerId: 'p1',
        commanderId: 'commander-p3',
        amount: 11,
      )
          .addCommanderDamage(
        playerId: 'p2',
        commanderId: 'commander-p3',
        amount: 10,
      );

      expect(
        updated.commanderDamageForTeam('team-a')['commander-p3'],
        21,
      );

      expect(
        updated.players
            .where((player) => player.teamId == 'team-a')
            .every((player) => player.isEliminated),
        isTrue,
      );

      expect(updated.status, GameStatus.completed);
      expect(updated.winningTeamIds, {'team-b'});
      expect(
        updated.exitEvents
            .where((event) => event.teamId == 'team-a')
            .every((event) => event.reason == EliminationReason.commanderDamage),
        isTrue,
      );
    });

    test('21 Commander damage to one teammate eliminates the whole team', () {
      final updated = createGame(
        format: GameFormat.twoHeadedGiantCommander,
      ).addCommanderDamage(
        playerId: 'p1',
        commanderId: 'commander-p3',
        amount: 21,
      );

      expect(updated.status, GameStatus.completed);
      expect(
        updated.players
            .where((player) => player.teamId == 'team-a')
            .every((player) => player.isEliminated),
        isTrue,
      );
      expect(
        updated.exitEvents
            .where((event) => event.teamId == 'team-a')
            .map((event) => event.playerId)
            .toSet(),
        {'p1', 'p2'},
      );
    });

    test('Commander damage also lowers shared team life and correction restores it', () {
      final initial = createGame(
        format: GameFormat.twoHeadedGiantCommander,
      );
      final startingLife = initial.teams.firstWhere(
        (team) => team.id == 'team-a',
      ).life;

      final eliminated = initial.addCommanderDamage(
        playerId: 'p1',
        commanderId: 'commander-p3',
        amount: 21,
      );

      expect(
        eliminated.teams.firstWhere((team) => team.id == 'team-a').life,
        startingLife - 21,
      );
      expect(eliminated.status, GameStatus.completed);

      final corrected = eliminated.adjustCommanderDamage(
        playerId: 'p1',
        commanderId: 'commander-p3',
        amount: -1,
      );

      expect(
        corrected.teams.firstWhere((team) => team.id == 'team-a').life,
        startingLife - 20,
      );
      expect(
        corrected.commanderDamageForTeam('team-a')['commander-p3'],
        20,
      );
      expect(corrected.status, GameStatus.inProgress);
      expect(
        corrected.players
            .where((player) => player.teamId == 'team-a')
            .every((player) => !player.isEliminated),
        isTrue,
      );
      expect(corrected.exitEvents, isEmpty);
      expect(corrected.placements, isEmpty);
    });

    test('does not combine damage from different commanders across teammates', () {
      final updated = createGame(
        format: GameFormat.twoHeadedGiantCommander,
      )
          .addCommanderDamage(
        playerId: 'p1',
        commanderId: 'commander-p3',
        amount: 15,
      )
          .addCommanderDamage(
        playerId: 'p2',
        commanderId: 'commander-p4',
        amount: 15,
      );

      expect(updated.status, GameStatus.inProgress);
      expect(
        updated.players
            .where((player) => player.teamId == 'team-a')
            .every((player) => !player.isEliminated),
        isTrue,
      );
    });

    test('does not allow commander damage from a teammate', () {
      expect(
            () => createGame(
          format: GameFormat.twoHeadedGiantCommander,
        ).addCommanderDamage(
          playerId: 'p1',
          commanderId: 'commander-p2',
          amount: 1,
        ),
        throwsArgumentError,
      );
    });

    test('standard 2HG rejects Commander damage', () {
      expect(
        () => createGame().addCommanderDamage(
          playerId: 'p1',
          commanderId: 'commander-p3',
          amount: 1,
        ),
        throwsStateError,
      );
    });

    test('starts with four players and two teams', () {
      final game = createGame();

      expect(game.status, GameStatus.inProgress);
      expect(game.teams, hasLength(2));
      expect(game.usesSharedTeamLife, isTrue);
      expect(game.usesSharedTeamPoison, isTrue);
      expect(
        game.players.every((player) => !player.usesSharedTeamCommanderDamage),
        isTrue,
      );
    });

    test('shares life between teammates', () {
      final updated = createGame().adjustPlayerLife('p1', -7);

      expect(updated.teams.first.life, 23);
      expect(updated.teams.firstWhere((team) => team.id == 'team-a').life, 23);
    });

    test('eliminates the whole team when shared life reaches zero', () {
      final updated = createGame().adjustPlayerLife('p1', -30);

      expect(updated.players.firstWhere((p) => p.id == 'p1').isEliminated, isTrue);
      expect(updated.players.firstWhere((p) => p.id == 'p2').isEliminated, isTrue);

      expect(
        updated.exitEvents.map((event) => event.playerId).toSet(),
        {'p1', 'p2'},
      );

      expect(updated.status, GameStatus.completed);
      expect(updated.winningTeamIds, {'team-b'});
    });

    test('shares poison counters across teammates', () {
      final updated = createGame()
          .addPoisonCounters('p1', 8)
          .addPoisonCounters('p2', 7);

      expect(updated.teams.first.poisonCountersFor(updated.players), 15);
      expect(updated.players.firstWhere((p) => p.id == 'p1').isEliminated, isTrue);
      expect(updated.players.firstWhere((p) => p.id == 'p2').isEliminated, isTrue);
      expect(updated.status, GameStatus.completed);
      expect(updated.winningTeamIds, {'team-b'});
    });


    test('reverses shared poison elimination for both teammates', () {
      final eliminated = createGame()
          .addPoisonCounters('p1', 8)
          .addPoisonCounters('p2', 7);

      expect(eliminated.status, GameStatus.completed);

      final restored = eliminated.adjustPoisonCounters('p2', -1);

      expect(restored.status, GameStatus.inProgress);
      expect(restored.teams.first.poisonCountersFor(restored.players), 14);
      expect(
        restored.players
            .where((player) => player.teamId == 'team-a')
            .every((player) => !player.isEliminated),
        isTrue,
      );
      expect(restored.exitEvents, isEmpty);
      expect(restored.placements, isEmpty);
    });

    test('does not eliminate a team below the shared poison threshold', () {
      final updated = createGame()
          .addPoisonCounters('p1', 8)
          .addPoisonCounters('p2', 6);

      expect(updated.teams.first.poisonCountersFor(updated.players), 14);
      expect(updated.status, GameStatus.inProgress);
    });

    test('withdrawing one teammate eliminates the whole team', () {
      final updated = createGame().withdrawPlayer(
        'p1',
        withdrawnAt: DateTime(2026, 12, 16, 10, 2),
      );

      expect(updated.players.firstWhere((p) => p.id == 'p1').isWithdrawn, isTrue);
      expect(updated.players.firstWhere((p) => p.id == 'p2').isEliminated, isTrue);

      expect(
        updated.exitEvents.map((event) => event.playerId).toSet(),
        {'p1', 'p2'},
      );

      expect(
        updated.exitEvents.firstWhere((event) => event.playerId == 'p1').isWithdrawal,
        isTrue,
      );
    });

    test('rejects a 2HG configuration without shared team life', () {
      final invalidConfiguration = GameConfiguration(
        startingLife: 30,
        minPlayers: 4,
        maxPlayers: 4,
        teamMode: true,
        sharedTeamLife: false,
      );

      expect(
            () => Game(
          id: 'invalid-2hg',
          format: GameFormat.twoHeadedGiant,
          configuration: invalidConfiguration,
          players: const <GamePlayer>[],
          createdAt: createdAt,
        ),
        throwsArgumentError,
      );
    });
  });
}
