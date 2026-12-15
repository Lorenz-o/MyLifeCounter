
import '../../game/domain/game.dart';
import '../../game/domain/game_format.dart';

class PlayerFormatStatistics {
  final String playerId;
  final String playerName;
  final GameFormat format;
  final int matches;
  final int wins;
  final int draws;
  final int losses;

  const PlayerFormatStatistics({
    required this.playerId,
    required this.playerName,
    required this.format,
    required this.matches,
    required this.wins,
    required this.draws,
    required this.losses,
  });

  double get winRate => matches == 0 ? 0 : wins / matches;
}

class TeamFormatStatistics {
  final List<String> playerIds;
  final List<String> playerNames;
  final int matches;
  final int wins;
  final int draws;
  final int losses;

  TeamFormatStatistics({
    required List<String> playerIds,
    required List<String> playerNames,
    required this.matches,
    required this.wins,
    required this.draws,
    required this.losses,
  })  : playerIds = List.unmodifiable(playerIds),
        playerNames = List.unmodifiable(playerNames);

  double get winRate => matches == 0 ? 0 : wins / matches;
}

class FormatStatistics {
  final Map<String, PlayerFormatStatistics> players;
  final Map<String, TeamFormatStatistics> teams;

  FormatStatistics({
    required Map<String, PlayerFormatStatistics> players,
    required Map<String, TeamFormatStatistics> teams,
  })  : players = Map.unmodifiable(players),
        teams = Map.unmodifiable(teams);
}

class FormatStatisticsCalculator {
  FormatStatistics calculate(
      Iterable<Game> games, {
        required GameFormat format,
      }) {
    final playerTotals = <String, _PlayerTotals>{};
    final teamTotals = <String, _TeamTotals>{};

    for (final game in games) {
      if (!game.isCompleted || game.format != format) continue;

      if (format == GameFormat.twoHeadedGiant) {
        _accumulateTeams(game, teamTotals);
      } else {
        _accumulatePlayers(game, playerTotals);
      }
    }

    return FormatStatistics(
      players: {
        for (final entry in playerTotals.entries)
          entry.key: PlayerFormatStatistics(
            playerId: entry.key,
            playerName: entry.value.playerName,
            format: format,
            matches: entry.value.matches,
            wins: entry.value.wins,
            draws: entry.value.draws,
            losses: entry.value.losses,
          ),
      },
      teams: {
        for (final entry in teamTotals.entries)
          entry.key: TeamFormatStatistics(
            playerIds: entry.value.playerIds,
            playerNames: entry.value.playerNames,
            matches: entry.value.matches,
            wins: entry.value.wins,
            draws: entry.value.draws,
            losses: entry.value.losses,
          ),
      },
    );
  }

  void _accumulatePlayers(
      Game game,
      Map<String, _PlayerTotals> totals,
      ) {
    final firstPlaceCount =
        game.placements.values.where((position) => position == 1).length;

    for (final player in game.players) {
      final profileId = player.playerId;
      final placement = game.placements[player.id];

      if (profileId == null || placement == null) continue;

      final entry = totals.putIfAbsent(
        profileId,
            () => _PlayerTotals(player.displayName),
      );

      entry.matches++;

      if (placement == 1 && firstPlaceCount > 1) {
        entry.draws++;
      } else if (placement == 1) {
        entry.wins++;
      } else {
        entry.losses++;
      }
    }
  }

  void _accumulateTeams(
      Game game,
      Map<String, _TeamTotals> totals,
      ) {
    final firstPlaceCount =
        game.teamPlacements.values.where((position) => position == 1).length;

    for (final team in game.teams) {
      final placement = game.teamPlacements[team.id];

      if (placement == null) continue;

      final members = team.playerIds.map((id) {
        return game.players.firstWhere((player) => player.id == id);
      }).toList();

      if (members.any((player) => player.playerId == null)) continue;

      // Ordina le coppie ID/nome insieme: non separare mai i due elenchi.
      final profiles = members
          .map((player) => (
      id: player.playerId!,
      name: player.displayName,
      ))
          .toList()
        ..sort((a, b) => a.id.compareTo(b.id));

      final profileIds = profiles.map((profile) => profile.id).toList();
      final profileNames = profiles.map((profile) => profile.name).toList();

      // JSON evita collisioni dovute a separatori presenti negli ID.
      final key = _teamKey(profileIds);

      final entry = totals.putIfAbsent(
        key,
            () => _TeamTotals(profileIds, profileNames),
      );

      entry.matches++;

      if (placement == 1 && firstPlaceCount > 1) {
        entry.draws++;
      } else if (placement == 1) {
        entry.wins++;
      } else {
        entry.losses++;
      }
    }
  }

  String _teamKey(List<String> ids) {
    // Gli ID sono già ordinati.
    return ids.map((id) => '${id.length}:$id').join();
  }
}

class _PlayerTotals {
  final String playerName;
  int matches = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;

  _PlayerTotals(this.playerName);
}

class _TeamTotals {
  final List<String> playerIds;
  final List<String> playerNames;
  int matches = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;

  _TeamTotals(this.playerIds, this.playerNames);
}
