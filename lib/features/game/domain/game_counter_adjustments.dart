import 'game.dart';
import 'game_format.dart';
import 'game_player.dart';
import 'game_status.dart';
import 'game_team.dart';

extension GameCounterAdjustments on Game {
  Game adjustPoisonCounters(
    String playerId,
    int amount, {
    DateTime? occurredAt,
  }) {
    if (amount >= 0) {
      return addPoisonCounters(playerId, amount, occurredAt: occurredAt);
    }

    _requireCounterAdjustmentAllowed();

    final player = _activePlayer(playerId);
    final updatedPoison = player.poisonCounters + amount;
    if (updatedPoison < 0) {
      throw ArgumentError.value(
        amount,
        'amount',
        'Poison counters cannot become negative.',
      );
    }

    final actionTime = occurredAt ?? DateTime.now();
    _validateCounterActionTime(actionTime);

    final updatedPlayer = player.copyWith(
      poisonCounters: updatedPoison,
      clearEliminationReason: player.eliminationReason ==
              EliminationReason.poison ||
          exitEvents.any(
            (event) =>
                event.playerId == playerId &&
                event.reason == EliminationReason.poison,
          ),
    );
    final updatedPlayers = players.map((candidate) {
      return candidate.id == playerId ? updatedPlayer : candidate;
    }).toList();

    if (usesSharedTeamPoison) {
      final teamId = player.teamId;
      if (teamId == null) {
        throw StateError('Player is not assigned to a team');
      }
      final team = teams.firstWhere((candidate) => candidate.id == teamId);
      final totalPoison = team.poisonCountersFor(updatedPlayers);
      if (totalPoison < Game.twoHeadedGiantPoisonThreshold) {
        final restoredIds = team.playerIds.toSet();
        final restoredPlayers = updatedPlayers.map((candidate) {
          if (!restoredIds.contains(candidate.id) ||
              candidate.eliminationReason != EliminationReason.poison) {
            return candidate;
          }
          return candidate.copyWith(clearEliminationReason: true);
        }).toList();
        return _restoreAfterCounterElimination(
          restoredPlayers,
          restoredIds,
        );
      }
    } else if (updatedPoison < GamePlayer.poisonEliminationThreshold &&
        exitEvents.any(
          (event) =>
              event.playerId == playerId &&
              event.reason == EliminationReason.poison,
        )) {
      return _restoreAfterCounterElimination(
        updatedPlayers,
        {playerId},
      );
    }

    return _copyWithState(updatedPlayers);
  }

  /// Correcting Commander damage also restores the corresponding life.
  /// Positive damage is handled by Game.addCommanderDamage, which applies
  /// both changes atomically.
  Game adjustCommanderDamage({
    required String playerId,
    required String commanderId,
    required int amount,
    DateTime? occurredAt,
  }) {
    if (amount >= 0) {
      return addCommanderDamage(
        playerId: playerId,
        commanderId: commanderId,
        amount: amount,
        occurredAt: occurredAt,
      );
    }

    _requireCounterAdjustmentAllowed();

    if (commanderId.trim().isEmpty) {
      throw ArgumentError.value(commanderId, 'commanderId');
    }

    final player = _activePlayer(playerId);
    final currentDamage = player.commanderDamageReceived[commanderId] ?? 0;
    final updatedDamage = currentDamage + amount;
    if (updatedDamage < 0) {
      throw ArgumentError.value(
        amount,
        'amount',
        'Commander damage cannot become negative.',
      );
    }

    final actionTime = occurredAt ?? DateTime.now();
    _validateCounterActionTime(actionTime);

    final updatedDamageMap =
        Map<String, int>.from(player.commanderDamageReceived);
    if (updatedDamage == 0) {
      updatedDamageMap.remove(commanderId);
    } else {
      updatedDamageMap[commanderId] = updatedDamage;
    }

    // In individual formats life belongs to the player. In Two-Headed Giant
    // life is stored on the team and is adjusted below.
    final updatedPlayer = player.copyWith(
      life: format.isTwoHeadedGiant ? player.life : player.life - amount,
      commanderDamageReceived: updatedDamageMap,
    );
    final updatedPlayers = players.map((candidate) {
      return candidate.id == playerId ? updatedPlayer : candidate;
    }).toList();

    if (!format.isTwoHeadedGiant) {
      if (player.isEliminated && !updatedPlayer.isEliminated) {
        return _restoreAfterCounterElimination(
          updatedPlayers,
          {playerId},
        );
      }
      return _copyWithState(updatedPlayers);
    }

    final teamId = player.teamId;
    if (teamId == null) {
      throw StateError('Shared team Commander damage requires a team.');
    }
    final team = teams.firstWhere((candidate) => candidate.id == teamId);
    final updatedTeam = team.adjustLife(-amount);
    final updatedTeams = teams.map((candidate) {
      return candidate.id == teamId ? updatedTeam : candidate;
    }).toList();

    final previousTeamDamage =
        commanderDamageForTeam(teamId)[commanderId] ?? 0;
    final updatedTeamDamage = updatedPlayers
        .where((candidate) => team.containsPlayer(candidate.id))
        .fold<int>(
          0,
          (total, candidate) =>
              total + (candidate.commanderDamageReceived[commanderId] ?? 0),
        );
    final previousTeamPoison = team.poisonCountersFor(players);
    final updatedTeamPoison = team.poisonCountersFor(updatedPlayers);

    final teamWasOut = team.isEliminated ||
        previousTeamDamage >= GamePlayer.commanderDamageEliminationThreshold ||
        previousTeamPoison >= Game.twoHeadedGiantPoisonThreshold;
    final teamRemainsOut = updatedTeam.isEliminated ||
        updatedTeamDamage >= GamePlayer.commanderDamageEliminationThreshold ||
        updatedTeamPoison >= Game.twoHeadedGiantPoisonThreshold;

    if (teamWasOut && !teamRemainsOut) {
      final restoredIds = team.playerIds.toSet();
      final restoredPlayers = updatedPlayers.map((candidate) {
        if (!restoredIds.contains(candidate.id) ||
            (candidate.eliminationReason != EliminationReason.life &&
                candidate.eliminationReason !=
                    EliminationReason.commanderDamage)) {
          return candidate;
        }
        return candidate.copyWith(clearEliminationReason: true);
      }).toList();

      return _restoreAfterCounterElimination(
        restoredPlayers,
        restoredIds,
        updatedTeams: updatedTeams,
      );
    }

    return _copyWithState(updatedPlayers, updatedTeams: updatedTeams);
  }

  GamePlayer _activePlayer(String playerId) {
    final matchingPlayers =
        players.where((candidate) => candidate.id == playerId);
    if (matchingPlayers.isEmpty) {
      throw ArgumentError('Player not found');
    }
    return matchingPlayers.first;
  }

  void _requireCounterAdjustmentAllowed() {
    final canUndoCounterElimination =
        status == GameStatus.completed &&
        exitEvents.any(
          (event) =>
              event.reason == EliminationReason.poison ||
              event.reason == EliminationReason.life ||
              event.reason == EliminationReason.commanderDamage,
        );
    if (status != GameStatus.inProgress && !canUndoCounterElimination) {
      throw StateError('Counter adjustments require an active game.');
    }
  }

  void _validateCounterActionTime(DateTime actionTime) {
    if (startedAt == null || actionTime.isBefore(startedAt!)) {
      throw ArgumentError('Action time cannot precede game start.');
    }
  }

  Game _restoreAfterCounterElimination(
    List<GamePlayer> updatedPlayers,
    Set<String> restoredPlayerIds, {
    List<GameTeam>? updatedTeams,
  }) {
    final updatedEvents = exitEvents.where(
      (event) => !restoredPlayerIds.contains(event.playerId),
    ).toList();

    // Reversing an elimination can reopen a match that had been completed.
    return Game(
      id: id,
      format: format,
      configuration: configuration,
      players: updatedPlayers,
      teams: updatedTeams ?? teams,
      exitEvents: updatedEvents,
      createdAt: createdAt,
      startedAt: startedAt,
      status: GameStatus.inProgress,
    );
  }

  Game _copyWithState(
    List<GamePlayer> updatedPlayers, {
    List<GameTeam>? updatedTeams,
  }) {
    return Game(
      id: id,
      format: format,
      configuration: configuration,
      players: updatedPlayers,
      teams: updatedTeams ?? teams,
      exitEvents: exitEvents,
      createdAt: createdAt,
      startedAt: startedAt,
      finishedAt: finishedAt,
      status: status,
      placements: placements,
      teamPlacements: teamPlacements,
    );
  }
}
