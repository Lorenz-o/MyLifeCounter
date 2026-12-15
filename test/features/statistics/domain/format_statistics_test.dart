
import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_configuration.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/game_player.dart';
import 'package:my_life_counter/features/game/domain/game_status.dart';
import 'package:my_life_counter/features/game/domain/game_team.dart';
import 'package:my_life_counter/features/statistics/domain/format_statistics.dart';

void main() {
  final calculator = FormatStatisticsCalculator();

  final createdAt = DateTime(2026, 12, 1);
  final startedAt = DateTime(2026, 12, 1, 10);
  final finishedAt = DateTime(2026, 12, 1, 11);

  Game individualGame({
    required String id,
    GameFormat format = GameFormat.commander,
    Map<String, int> placements = const {
      'seat-1': 1,
      'seat-2': 2,
    },
    String? firstProfile = 'profile-a',
    String? secondProfile = 'profile-b',
  }) {
    final configuration = GameConfiguration.defaultsFor(format);

    return Game(
      id: id,
      format: format,
      configuration: configuration,
      players: [
        GamePlayer(
          id: 'seat-1',
          playerId: firstProfile,
          displayName: 'Alice',
          startingLife: configuration.startingLife,
        ),
        GamePlayer(
          id: 'seat-2',
          playerId: secondProfile,
          displayName: 'Bob',
          startingLife: configuration.startingLife,
        ),
      ],
      createdAt: createdAt,
      startedAt: startedAt,
      finishedAt: finishedAt,
      status: GameStatus.completed,
      placements: placements,
    );
  }

  Game twoHeadedGiantGame({
    required String id,
    required Map<String, int> teamPlacements,
    String? profile1 = 'profile-z',
    String? profile2 = 'profile-a',
    String? profile3 = 'profile-x',
    String? profile4 = 'profile-y',
  }) {
    const team1Id = 'team-1';
    const team2Id = 'team-2';

    final configuration =
    GameConfiguration.defaultsFor(GameFormat.twoHeadedGiant);

    final players = [
      GamePlayer(
        id: 'seat-1',
        playerId: profile1,
        displayName: 'Zeta',
        startingLife: configuration.startingLife,
        teamId: team1Id,
      ),
      GamePlayer(
        id: 'seat-2',
        playerId: profile2,
        displayName: 'Alpha',
        startingLife: configuration.startingLife,
        teamId: team1Id,
      ),
      GamePlayer(
        id: 'seat-3',
        playerId: profile3,
        displayName: 'Xavier',
        startingLife: configuration.startingLife,
        teamId: team2Id,
      ),
      GamePlayer(
        id: 'seat-4',
        playerId: profile4,
        displayName: 'Yvonne',
        startingLife: configuration.startingLife,
        teamId: team2Id,
      ),
    ];

    return Game(
      id: id,
      format: GameFormat.twoHeadedGiant,
      configuration: configuration,
      players: players,
      teams: [
        GameTeam(
          id: team1Id,
          name: 'Team 1',
          playerIds: const ['seat-1', 'seat-2'],
          startingLife: configuration.startingLife,
        ),
        GameTeam(
          id: team2Id,
          name: 'Team 2',
          playerIds: const ['seat-3', 'seat-4'],
          startingLife: configuration.startingLife,
        ),
      ],
      createdAt: createdAt,
      startedAt: startedAt,
      finishedAt: finishedAt,
      status: GameStatus.completed,
      placements: {
        for (final player in players)
          player.id: teamPlacements[player.teamId]!,
      },
      teamPlacements: teamPlacements,
    );
  }

  group('FormatStatisticsCalculator - individual formats', () {
    test('aggregates matches, wins and losses by profile', () {
      final games = [
        individualGame(id: 'game-1'),
        individualGame(
          id: 'game-2',
          placements: {
            'seat-1': 2,
            'seat-2': 1,
          },
        ),
      ];

      final result = calculator.calculate(
        games,
        format: GameFormat.commander,
      );

      final alice = result.players['profile-a']!;

      expect(alice.matches, 2);
      expect(alice.wins, 1);
      expect(alice.draws, 0);
      expect(alice.losses, 1);
    });

    test('counts shared first place as a draw', () {
      final game = individualGame(
        id: 'game-tie',
        placements: {
          'seat-1': 1,
          'seat-2': 1,
        },
      );

      final result = calculator.calculate(
        [game],
        format: GameFormat.commander,
      );

      expect(result.players['profile-a']!.wins, 0);
      expect(result.players['profile-a']!.draws, 1);
      expect(result.players['profile-b']!.draws, 1);
    });

    test('does not attribute guest results to profiles', () {
      final game = individualGame(
        id: 'game-guest',
        secondProfile: null,
      );

      final result = calculator.calculate(
        [game],
        format: GameFormat.commander,
      );

      expect(result.players, hasLength(1));
      expect(result.players.containsKey('profile-a'), isTrue);
      expect(result.players.containsKey('profile-b'), isFalse);
    });

    test('keeps statistics separate by format', () {
      final games = [
        individualGame(id: 'commander-1'),
        individualGame(
          id: 'modern-1',
          format: GameFormat.modern,
        ),
      ];

      final commander = calculator.calculate(
        games,
        format: GameFormat.commander,
      );

      final modern = calculator.calculate(
        games,
        format: GameFormat.modern,
      );

      expect(commander.players['profile-a']!.matches, 1);
      expect(modern.players['profile-a']!.matches, 1);
    });

    test('ignores games belonging to another format', () {
      final games = [
        individualGame(id: 'modern-1', format: GameFormat.modern),
      ];

      final result = calculator.calculate(
        games,
        format: GameFormat.commander,
      );

      expect(result.players, isEmpty);
    });
  });

  group('FormatStatisticsCalculator - Two-Headed Giant', () {
    test('keeps profile IDs associated with their names', () {
      final game = twoHeadedGiantGame(
        id: '2hg-1',
        teamPlacements: {
          'team-1': 1,
          'team-2': 2,
        },
      );

      final result = calculator.calculate(
        [game],
        format: GameFormat.twoHeadedGiant,
      );

      final team = result.teams.values.firstWhere(
            (entry) => entry.playerIds.contains('profile-a'),
      );

      expect(team.playerIds, ['profile-a', 'profile-z']);
      expect(team.playerNames, ['Alpha', 'Zeta']);
      expect(team.wins, 1);
    });

    test('counts tied winning teams as draws', () {
      final game = twoHeadedGiantGame(
        id: '2hg-tie',
        teamPlacements: {
          'team-1': 1,
          'team-2': 1,
        },
      );

      final result = calculator.calculate(
        [game],
        format: GameFormat.twoHeadedGiant,
      );

      expect(result.teams, hasLength(2));

      for (final team in result.teams.values) {
        expect(team.wins, 0);
        expect(team.draws, 1);
        expect(team.losses, 0);
      }
    });

    test('excludes a team containing a guest profile', () {
      final game = twoHeadedGiantGame(
        id: '2hg-guest',
        profile2: null,
        teamPlacements: {
          'team-1': 1,
          'team-2': 2,
        },
      );

      final result = calculator.calculate(
        [game],
        format: GameFormat.twoHeadedGiant,
      );

      expect(result.teams, hasLength(1));
      expect(result.teams.values.single.playerIds, ['profile-x', 'profile-y']);
    });
  });
}

