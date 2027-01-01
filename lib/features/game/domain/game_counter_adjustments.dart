import 'game.dart';
import 'game_player.dart';
import 'game_status.dart';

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
      clearEliminationReason: amount < 0 &&
          (player.eliminationReason == EliminationReason.poison ||
              exitEvents.any(
                (event) =>
                    event.playerId == playerId &&
                    event.reason == EliminationReason.poison,
              )),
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
        return _restoreAfterPoisonElimination(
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
      return _restoreAfterPoisonElimination(
        updatedPlayers,
        {playerId},
      );
    }

    return _copyWithPlayers(updatedPlayers);
  }

  Game _restoreAfterPoisonElimination(
    List<GamePlayer> updatedPlayers,
    Set<String> restoredPlayerIds,
  ) {
    final updatedEvents = exitEvents.where(
      (event) => !restoredPlayerIds.contains(event.playerId),
    ).toList();

    // A poison elimination may have completed the match. If it is reversed,
    // reopen the match and discard the now-invalid final placements.
    return Game(
      id: id,
      format: format,
      configuration: configuration,
      players: updatedPlayers,
      teams: teams,
      exitEvents: updatedEvents,
      createdAt: createdAt,
      startedAt: startedAt,
      status: GameStatus.inProgress,
    );
  }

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

    final updatedDamageMap = Map<String, int>.from(
      player.commanderDamageReceived,
    );

    if (updatedDamage == 0) {
      updatedDamageMap.remove(commanderId);
    } else {
      updatedDamageMap[commanderId] = updatedDamage;
    }

    final updatedPlayer = player.copyWith(
      commanderDamageReceived: updatedDamageMap,
    );

    return _copyWithPlayers(
      players.map((candidate) {
        return candidate.id == playerId ? updatedPlayer : candidate;
      }).toList(),
    );
  }

  GamePlayer _activePlayer(String playerId) {
    final player = players.where((candidate) => candidate.id == playerId);

    if (player.isEmpty) {
      throw ArgumentError('Player not found');
    }

    final result = player.first;

    return result;
  }

  void _requireCounterAdjustmentAllowed() {
    final canUndoPoisonElimination =
        status == GameStatus.completed &&
        exitEvents.any((event) => event.reason == EliminationReason.poison);
    if (status != GameStatus.inProgress && !canUndoPoisonElimination) {
      throw StateError('Counter adjustments require an active game.');
    }
  }

  void _validateCounterActionTime(DateTime actionTime) {
    if (startedAt == null || actionTime.isBefore(startedAt!)) {
      throw ArgumentError('Action time cannot precede game start.');
    }
  }

  Game _copyWithPlayers(List<GamePlayer> updatedPlayers) {
    return Game(
      id: id,
      format: format,
      configuration: configuration,
      players: updatedPlayers,
      teams: teams,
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
