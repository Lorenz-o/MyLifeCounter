import 'package:my_life_counter/features/game/domain/game_configuration.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/game_player.dart';
import 'package:my_life_counter/features/game/domain/game_status.dart';

import 'game_exit.dart';
import 'game_team.dart';

class Game {
  static const int twoHeadedGiantPoisonThreshold = 15;

  final String id;
  final GameFormat format;
  final GameConfiguration configuration;
  final List<GamePlayer> players;
  final List<GameTeam> teams;
  final List<GameExit> exitEvents;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final GameStatus status;

  /// Piazzamenti individuali.
  /// In 2HG i componenti della stessa squadra hanno lo stesso piazzamento.
  final Map<String, int> placements;

  /// Piazzamenti delle squadre, indicizzati per team ID.
  final Map<String, int> teamPlacements;

  Game({
    required this.id,
    required this.format,
    required this.configuration,
    required List<GamePlayer> players,
    required this.createdAt,
    List<GameTeam> teams = const [],
    List<GameExit> exitEvents = const [],
    this.startedAt,
    this.finishedAt,
    this.status = GameStatus.preparing,
    Map<String, int> placements = const {},
    Map<String, int> teamPlacements = const {},
  }) : players = List.unmodifiable(players),
       teams = List.unmodifiable(teams),
       exitEvents = List.unmodifiable(exitEvents),
       placements = Map.unmodifiable(placements),
       teamPlacements = Map.unmodifiable(teamPlacements) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Game ID cannot be empty');
    }

    if (players.map((p) => p.id).toSet().length != players.length) {
      throw ArgumentError('Player IDs must be unique');
    }

    if (GameConfiguration.officialFormats.contains(format)) {
      final defaults = GameConfiguration.defaultsFor(format);
      final matchesOfficialRules =
          configuration.startingLife == defaults.startingLife &&
          configuration.minPlayers == defaults.minPlayers &&
          configuration.maxPlayers == defaults.maxPlayers &&
          configuration.teamMode == defaults.teamMode &&
          configuration.sharedTeamLife == defaults.sharedTeamLife &&
          configuration.commanderEnabled == defaults.commanderEnabled &&
          configuration.customRules.isEmpty;
      if (!matchesOfficialRules) {
        throw ArgumentError(
          'Official format configuration cannot be customized.',
        );
      }
    }

    if (players.length > configuration.maxPlayers) {
      throw ArgumentError('Too many players for this configuration');
    }

    if (players.any(
      (player) => player.startingLife != configuration.startingLife,
    )) {
      throw ArgumentError('Player starting life must match game configuration');
    }

    if (this.placements.values.any((position) => position < 1) ||
        this.teamPlacements.values.any((position) => position < 1)) {
      throw ArgumentError('Placements must be positive');
    }

    final playerIds = players.map((p) => p.id).toSet();

    if (!playerIds.containsAll(this.placements.keys)) {
      throw ArgumentError('Placements contain unknown players');
    }

    final teamIds = teams.map((team) => team.id).toSet();

    if (teamIds.length != teams.length) {
      throw ArgumentError('Team IDs must be unique');
    }

    if (!teamIds.containsAll(this.teamPlacements.keys)) {
      throw ArgumentError('Team placements contain unknown teams');
    }

    final assignedPlayerIds = <String>{};

    for (final team in teams) {
      if (team.startingLife != configuration.startingLife) {
        throw ArgumentError('Team starting life must match game configuration');
      }

      for (final playerId in team.playerIds) {
        if (!playerIds.contains(playerId)) {
          throw ArgumentError('Team contains an unknown player');
        }

        if (!assignedPlayerIds.add(playerId)) {
          throw ArgumentError('A player cannot belong to multiple teams');
        }

        final player = players.firstWhere((p) => p.id == playerId);

        if (player.teamId != team.id) {
          throw ArgumentError(
            'Player teamId must match the corresponding team',
          );
        }
      }
    }

    if (!configuration.teamMode && teams.isNotEmpty) {
      throw ArgumentError(
        'Teams cannot be assigned when team mode is disabled',
      );
    }

    if (format.isTwoHeadedGiant &&
        (!configuration.teamMode || !configuration.sharedTeamLife)) {
      throw ArgumentError(
        'Two-Headed Giant requires team mode and shared team life',
      );

    }

    final exitedPlayerIds = this.exitEvents
        .map((event) => event.playerId)
        .toSet();

    if (exitedPlayerIds.length != this.exitEvents.length) {
      throw ArgumentError('A player can have only one exit event');
    }

    if (!playerIds.containsAll(exitedPlayerIds)) {
      throw ArgumentError('Exit events contain unknown players');
    }

    for (final event in this.exitEvents) {
      if (event.teamId != null && !teamIds.contains(event.teamId)) {
        throw ArgumentError('Exit event contains an unknown team');
      }
    }

    if (startedAt == null && this.exitEvents.isNotEmpty) {
      throw ArgumentError('Exit events require a started game');
    }

    if (startedAt != null &&
        this.exitEvents.any((event) => event.occurredAt.isBefore(startedAt!))) {
      throw ArgumentError('Exit events cannot precede the game start');
    }

    if (finishedAt != null &&
        this.exitEvents.any((event) => event.occurredAt.isAfter(finishedAt!))) {
      throw ArgumentError('Exit events cannot occur after game completion');
    }

    if (status == GameStatus.preparing &&
        (startedAt != null || finishedAt != null)) {
      throw ArgumentError('Preparing game cannot have start or finish dates');
    }

    if (status == GameStatus.inProgress &&
        (startedAt == null || finishedAt != null)) {
      throw ArgumentError('Invalid in-progress dates');
    }

    if (status == GameStatus.completed) {
      if (startedAt == null ||
          finishedAt == null ||
          this.placements.length != players.length ||
          this.placements.isEmpty) {
        throw ArgumentError(
          'Completed game requires dates and full placements',
        );
      }

      if (configuration.teamMode &&
          this.teamPlacements.length != teams.length) {
        throw ArgumentError(
          'Completed team game requires full team placements',
        );
      }
    }

    if ((status == GameStatus.cancelled || status == GameStatus.abandoned) &&
        finishedAt == null) {
      throw ArgumentError('Cancelled or abandoned game needs a finish date');
    }

    final commanderOwners = <String, String>{};

    for (final player in players) {
      for (final commanderId in player.commanderIds) {
        final previousOwner = commanderOwners.putIfAbsent(
          commanderId,
          () => player.id,
        );

        if (previousOwner != player.id) {
          throw ArgumentError(
            'Commander ID "$commanderId" is assigned to '
            'multiple players',
          );
        }
      }
    }

    for (final player in players) {
      for (final commanderId in player.commanderDamageReceived.keys) {
        final ownerId = commanderOwners[commanderId];

        if (ownerId == null) {
          throw ArgumentError(
            'Commander damage references an unknown commander: '
            '"$commanderId"',
          );
        }

        if (ownerId == player.id) {
          throw ArgumentError(
            'A player cannot receive damage from their own commander',
          );
        }
      }
    }
  }

  factory Game.create({
    required String id,
    required GameFormat format,
    required DateTime createdAt,
  }) {
    return Game(
      id: id,
      format: format,
      configuration: GameConfiguration.defaultsFor(format),
      players: const [],
      createdAt: createdAt,
    );
  }

  bool get usesSharedTeamLife =>
      configuration.teamMode && configuration.sharedTeamLife;

  bool get usesSharedTeamPoison => format.isTwoHeadedGiant;

  /// Commander damage is active in Commander variants and can be enabled
  /// explicitly for Casual/Custom. Duel Commander excludes this rule.
  bool get usesCommanderDamage =>
      format.usesCommanderDamage ||
      ((format == GameFormat.casual || format == GameFormat.custom) &&
          configuration.commanderEnabled);

  /// Somma i danni ricevuti dalla squadra, mantenendo separata
  /// la provenienza da ciascun Commander.
  Map<String, int> commanderDamageForTeam(String teamId) {
    final team = _teamById(teamId);
    final totals = <String, int>{};

    for (final player in players) {
      if (!team.containsPlayer(player.id)) continue;

      for (final entry in player.commanderDamageReceived.entries) {
        totals[entry.key] = (totals[entry.key] ?? 0) + entry.value;
      }
    }

    return Map.unmodifiable(totals);
  }


  Set<String> get winnerIds => Set.unmodifiable(
    placements.entries
        .where((entry) => entry.value == 1)
        .map((entry) => entry.key),
  );

  Set<String> get winningTeamIds => Set.unmodifiable(
    teamPlacements.entries
        .where((entry) => entry.value == 1)
        .map((entry) => entry.key),
  );

  List<GameExit> get eliminationHistory => exitEvents;

  bool get isPreparing => status == GameStatus.preparing;
  bool get isInProgress => status == GameStatus.inProgress;
  bool get isCompleted => status == GameStatus.completed;

  /// Restituisce i giocatori avversari del giocatore indicato.
  /// In una partita a squadre, i membri della stessa squadra non sono avversari.
  List<GamePlayer> opponentsOf(String playerId) {
    final player = players.where((candidate) => candidate.id == playerId);

    if (player.isEmpty) {
      throw ArgumentError('Player not found: $playerId');
    }

    return List.unmodifiable(
      players.where(
            (candidate) =>
        candidate.id != playerId &&
            _areOpponents(player.single, candidate),
      ),
    );
  }

  bool _areOpponents(GamePlayer first, GamePlayer second) {
    if (first.id == second.id) return false;

    if (!configuration.teamMode) return true;

    // In una partita a squadre, senza assegnazione valida
    // non consideriamo i giocatori avversari.
    if (first.teamId == null || second.teamId == null) return false;

    return first.teamId != second.teamId;
  }

  bool _isOpponentCommander({
    required String targetPlayerId,
    required String commanderId,
  }) {
    final target = players.where(
          (player) => player.id == targetPlayerId,
    );

    if (target.isEmpty) return false;

    return players.any(
          (owner) =>
      owner.commanderIds.contains(commanderId) &&
          _areOpponents(target.single, owner),
    );
  }

  Game updateConfiguration(GameConfiguration newConfiguration) {
    _requireStatus(GameStatus.preparing);
    const configurableFormats = {
      GameFormat.casual,
      GameFormat.custom,
    };

    if (!configurableFormats.contains(format)) {
      throw StateError(
        'The configuration for format $format is locked.',
      );
    }
    if (players.length > newConfiguration.maxPlayers) {
      throw ArgumentError(
        'Current player count exceeds the new maximum',
      );
    }

    if (format.isTwoHeadedGiant &&
        (!newConfiguration.teamMode ||
            !newConfiguration.sharedTeamLife ||
            newConfiguration.minPlayers != 4 ||
            newConfiguration.maxPlayers != 4)) {
      throw ArgumentError(
        'Two-Headed Giant requires four players, '
            'team mode and shared team life',
      );
    }

    final updatedPlayers = players.map((player) {
      final commanderIds = newConfiguration.commanderEnabled
          ? (player.commanderIds.isNotEmpty
          ? player.commanderIds
          : ['commander-${player.id}'])
          : const <String>[];

      return player.copyWith(
        startingLife: newConfiguration.startingLife,
        life: newConfiguration.startingLife,
        commanderIds: commanderIds,
        commanderDamageReceived: const {},
        usesSharedTeamPoison:
        format.isTwoHeadedGiant &&
            newConfiguration.teamMode,
        usesSharedTeamCommanderDamage: false,
      );
    }).toList();

    final updatedTeams = newConfiguration.teamMode
        ? teams.map((team) {
      return team.copyWith(
        startingLife: newConfiguration.startingLife,
        life: newConfiguration.startingLife,
      );
    }).toList()
        : <GameTeam>[];

    final playersWithValidTeams = newConfiguration.teamMode
        ? updatedPlayers
        : updatedPlayers.map((player) {
      return player.copyWith(
        clearTeamId: true,
        usesSharedTeamPoison: false,
      );
    }).toList();

    return _copyWith(
      configuration: newConfiguration,
      players: playersWithValidTeams,
      teams: updatedTeams,
    );
  }
  GamePlayer createPlayer({
    required String id,
    required String displayName,
    String? playerId,
    List<String> commanderIds = const [],
    String? teamId,
  }) {
    _requireStatus(GameStatus.preparing);

    return GamePlayer(
      id: id,
      playerId: playerId,
      displayName: displayName,
      startingLife: configuration.startingLife,
      commanderIds: commanderIds,
      teamId: teamId,
      usesSharedTeamPoison:
          format.isTwoHeadedGiant && teamId != null,
      usesSharedTeamCommanderDamage:
          format == GameFormat.twoHeadedGiantCommander && teamId != null,
    );
  }

  Game addPlayer(GamePlayer player) {
    _requireStatus(GameStatus.preparing);

    if (players.length >= configuration.maxPlayers) {
      throw StateError('Maximum player count reached');
    }

    if (players.any((p) => p.id == player.id)) {
      throw ArgumentError('Player already exists in this game');
    }

    final configuredPlayer = player.copyWith(
      startingLife: configuration.startingLife,
      life: configuration.startingLife,
      usesSharedTeamPoison:
          format.isTwoHeadedGiant && player.teamId != null,
      usesSharedTeamCommanderDamage:
          format == GameFormat.twoHeadedGiantCommander &&
          player.teamId != null,
    );

    return _copyWith(players: [...players, configuredPlayer]);
  }

  Game setPlayerCommanderCount({
    required String playerId,
    required int count,
  }) {
    _requireStatus(GameStatus.preparing);
    if (!configuration.commanderEnabled) {
      throw StateError('Il formato non prevede i Commander.');
    }
    if (count < 1 || count > 2) {
      throw ArgumentError.value(count, 'count', 'Sono supportati uno o due Commander.');
    }
    final index = players.indexWhere((player) => player.id == playerId);
    if (index < 0) throw ArgumentError('Player not found: $playerId');
    final player = players[index];
    final ids = List<String>.of(player.commanderIds);
    if (ids.isEmpty) ids.add('commander-slot:$playerId:0');
    if (count == 2 && ids.length == 1) {
      ids.add('commander-slot:$playerId:1');
    } else if (count == 1 && ids.length > 1) {
      ids.removeRange(1, ids.length);
    }
    final updatedPlayers = [...players];
    updatedPlayers[index] = player.copyWith(commanderIds: ids);
    return _copyWith(players: updatedPlayers);
  }

  Game setPlayerCommanderId({
    required String playerId,
    required int slot,
    required String oracleId,
  }) {
    _requireStatus(GameStatus.preparing);
    if (!configuration.commanderEnabled) {
      throw StateError('Il formato non prevede i Commander.');
    }
    final index = players.indexWhere((player) => player.id == playerId);
    if (index < 0) throw ArgumentError('Player not found: $playerId');
    final ids = List<String>.of(players[index].commanderIds);
    if (slot < 0 || slot >= ids.length) {
      throw RangeError.index(slot, ids, 'slot');
    }
    if (ids.asMap().entries.any(
      (entry) => entry.key != slot && entry.value == oracleId,
    )) {
      throw ArgumentError('The same Commander card cannot occupy both slots.');
    }
    ids[slot] = oracleId;
    final updatedPlayers = [...players];
    updatedPlayers[index] = players[index].copyWith(commanderIds: ids);
    return _copyWith(players: updatedPlayers);
  }

  Game updatePlayerProfile({
    required String gamePlayerId,
    required String? profileId,
    String? profileName,
  }) {
    if (!isPreparing && !isInProgress) {
      throw StateError('Player profiles can only be edited during preparation or an ongoing game.');
    }

    final playerIndex = players.indexWhere(
      (player) => player.id == gamePlayerId,
    );

    if (playerIndex == -1) {
      throw ArgumentError('Player not found: $gamePlayerId');
    }

    if (profileId != null) {
      if (profileId.trim().isEmpty) {
        throw ArgumentError.value(profileId, 'profileId');
      }

      final alreadyAssigned = players.any(
        (player) => player.id != gamePlayerId && player.playerId == profileId,
      );

      if (alreadyAssigned) {
        throw StateError('This profile is already assigned to another player');
      }
    }

    final updatedPlayers = players.map((player) {
      if (player.id != gamePlayerId) return player;

      return player.copyWith(
        playerId: profileId,
        // Quando si scollega un profilo si ripristina il nome del posto.
        // Il nome del profilo non deve rimanere associato a un giocatore ospite.
        displayName: profileId == null
            ? 'Giocatore ${playerIndex + 1}'
            : (profileName?.trim().isNotEmpty == true
                ? profileName!.trim()
                : player.displayName),
        clearPlayerId: profileId == null,
      );
    }).toList();

    return _copyWith(players: updatedPlayers);
  }

  Game removePlayer(String playerId) {
    _requireStatus(GameStatus.preparing);

    if (!players.any((p) => p.id == playerId)) {
      throw ArgumentError('Player not found');
    }

    if (teams.any((team) => team.containsPlayer(playerId))) {
      throw StateError(
        'Remove the player from the team before removing them from the game',
      );
    }

    return _copyWith(players: players.where((p) => p.id != playerId).toList());
  }

  Game addTeam(GameTeam team) {
    _requireStatus(GameStatus.preparing);

    if (!configuration.teamMode) {
      throw StateError('Team mode is not enabled');
    }

    if (teams.any((existing) => existing.id == team.id)) {
      throw ArgumentError('Team already exists');
    }

    if (team.playerIds.any(
      (playerId) => !players.any((player) => player.id == playerId),
    )) {
      throw ArgumentError('Team contains an unknown player');
    }

    if (teams.any(
      (existing) => existing.playerIds.any(team.playerIds.contains),
    )) {
      throw ArgumentError('A player cannot belong to multiple teams');
    }

    if (team.startingLife != configuration.startingLife) {
      throw ArgumentError('Team starting life must match game configuration');
    }

    final updatedPlayers = players.map((player) {
      if (team.containsPlayer(player.id)) {
        return player.copyWith(
          teamId: team.id,
          usesSharedTeamPoison: format.isTwoHeadedGiant,
          usesSharedTeamCommanderDamage:
              format == GameFormat.twoHeadedGiantCommander,
        );
      }
      return player;
    }).toList();

    return _copyWith(players: updatedPlayers, teams: [...teams, team]);
  }

  Game removeTeam(String teamId) {
    _requireStatus(GameStatus.preparing);

    final team = teams.where((team) => team.id == teamId);

    if (team.isEmpty) {
      throw ArgumentError('Team not found');
    }

    final updatedPlayers = players.map((player) {
      if (player.teamId == teamId) {
        return player.copyWith(
          clearTeamId: true,
          usesSharedTeamPoison: false,
          usesSharedTeamCommanderDamage: false,
        );
      }
      return player;
    }).toList();

    return _copyWith(
      players: updatedPlayers,
      teams: teams.where((team) => team.id != teamId).toList(),
    );
  }

  Game start({required DateTime startedAt}) {
    _requireStatus(GameStatus.preparing);

    if (!configuration.supportsPlayerCount(players.length)) {
      throw StateError('Player count is not supported by this configuration');
    }

    if (startedAt.isBefore(createdAt)) {
      throw ArgumentError('Start date cannot precede creation date');
    }

    if (configuration.teamMode) {
      if (teams.isEmpty ||
          players.any(
            (player) => !teams.any((team) => team.containsPlayer(player.id)),
          )) {
        throw StateError(
          'Every player must be assigned to a team before starting',
        );
      }
    }

    if (format.isTwoHeadedGiant) {
      if (!usesSharedTeamLife ||
          players.length != 4 ||
          teams.length != 2 ||
          teams.any((team) => team.playerCount != 2)) {
        throw StateError(
          'Two-Headed Giant requires four players in two teams of two '
          'with shared team life',
        );
      }
    }

    return _copyWith(status: GameStatus.inProgress, startedAt: startedAt);
  }

  Game adjustPlayerLife(String playerId, int amount, {DateTime? occurredAt}) {
    _requireStatus(GameStatus.inProgress);
    final player = players.firstWhere(
      (candidate) => candidate.id == playerId,
      orElse: () => throw ArgumentError('Player not found'),
    );

    if (usesSharedTeamLife) {
      final team = _teamForPlayer(player);

      return adjustTeamLife(team.id, amount, occurredAt: occurredAt);
    }

    return _updatePlayer(
      player.copyWith(life: player.life + amount),
      occurredAt: occurredAt,
    );
  }

  Game adjustTeamLife(String teamId, int amount, {DateTime? occurredAt}) {
    _requireStatus(GameStatus.inProgress);

    if (!usesSharedTeamLife) {
      throw StateError('Shared team life is not enabled');
    }

    final team = _teamById(teamId);

    final actionTime = occurredAt ?? DateTime.now();
    _validateActionTime(actionTime);

    final updatedTeam = team.adjustLife(amount);

    final updatedTeams = teams.map((candidate) {
      return candidate.id == teamId ? updatedTeam : candidate;
    }).toList();

    var updatedGame = _copyWith(teams: updatedTeams);

    if (!updatedTeam.isEliminated && team.isEliminated) {
      final restoredPlayerIds = team.playerIds.toSet();
      updatedGame = updatedGame._copyWith(
        players: updatedGame.players.map((player) {
          if (!restoredPlayerIds.contains(player.id)) return player;
          return player.copyWith(clearEliminationReason: true);
        }).toList(),
        exitEvents: updatedGame.exitEvents.where(
          (event) => !restoredPlayerIds.contains(event.playerId),
        ).toList(),
      );
    }

    if (updatedTeam.isEliminated) {
      updatedGame = updatedGame._eliminateTeam(
        updatedTeam,
        reason: EliminationReason.life,
        occurredAt: actionTime,
      );
    }

    return updatedGame._autoComplete(completedAt: actionTime);
  }

  Game addPoisonCounters(String playerId, int amount, {DateTime? occurredAt}) {
    final player = _requireActivePlayer(playerId);

    if (amount < 0) {
      throw ArgumentError.value(amount, 'amount');
    }

    final updatedPlayer = player.addPoisonCounters(amount);
    final actionTime = occurredAt ?? DateTime.now();

    _validateActionTime(actionTime);

    if (usesSharedTeamPoison) {
      final team = _teamForPlayer(player);

      final updatedPlayers = players.map((candidate) {
        return candidate.id == playerId ? updatedPlayer : candidate;
      }).toList();

      var updatedGame = _copyWith(players: updatedPlayers);

      final updatedTeam = updatedGame._teamById(team.id);

      if (updatedTeam.poisonCountersFor(updatedPlayers) >=
          twoHeadedGiantPoisonThreshold) {
        updatedGame = updatedGame._eliminateTeam(
          updatedTeam,
          reason: EliminationReason.poison,
          occurredAt: actionTime,
        );
      }

      return updatedGame._autoComplete(completedAt: actionTime);
    }

    return _updatePlayer(updatedPlayer, occurredAt: actionTime);
  }


  Game addCommanderDamage({
    required String playerId,
    required String commanderId,
    required int amount,
    DateTime? occurredAt,
  }) {
    if (!usesCommanderDamage) {
      throw StateError(
        'I danni Commander non sono previsti in questo formato.',
      );
    }

    final player = _requireActivePlayer(playerId);

    if (amount < 0) {
      throw ArgumentError.value(amount, 'amount');
    }

    if (!_isOpponentCommander(
      targetPlayerId: playerId,
      commanderId: commanderId,
    )) {
      throw ArgumentError.value(
        commanderId,
        'commanderId',
        'Commander must belong to an opponent in this game',
      );
    }

    final actionTime = occurredAt ?? DateTime.now();
    _validateActionTime(actionTime);

    final updatedPlayer = player.addCommanderDamage(
      commanderId: commanderId,
      amount: amount,
    );

    // In Commander il danno da comandante riduce anche i punti vita.
    // Le due modifiche restano nella stessa azione, quindi Undo le annulla
    // entrambe insieme.
    if (!format.isTwoHeadedGiant) {
      return _updatePlayer(
        updatedPlayer.adjustLife(-amount),
        occurredAt: actionTime,
      );
    }

    // Nel 2HG vita e danni da comandante sono condivisi a livello di squadra.
    final updatedPlayers = players.map((candidate) {
      return candidate.id == playerId ? updatedPlayer : candidate;
    }).toList();

    final team = _teamForPlayer(updatedPlayer);
    final updatedTeam = team.adjustLife(-amount);
    final updatedTeams = teams.map((candidate) {
      return candidate.id == team.id ? updatedTeam : candidate;
    }).toList();

    var updatedGame = _copyWith(
      players: updatedPlayers,
      teams: updatedTeams,
    );

    final teamDamage =
        updatedGame.commanderDamageForTeam(team.id)[commanderId] ?? 0;

    if (updatedTeam.isEliminated) {
      updatedGame = updatedGame._eliminateTeam(
        updatedTeam,
        reason: EliminationReason.life,
        occurredAt: actionTime,
      );
    } else if (teamDamage >=
        GamePlayer.commanderDamageEliminationThreshold) {
      updatedGame = updatedGame._eliminateTeam(
        updatedTeam,
        reason: EliminationReason.commanderDamage,
        occurredAt: actionTime,
      );
    }

    return updatedGame._autoComplete(completedAt: actionTime);
  }


  GamePlayer _requireActivePlayer(String playerId) {
    _requireStatus(GameStatus.inProgress);

    final index = players.indexWhere((player) => player.id == playerId);

    if (index == -1) {
      throw ArgumentError('Player not found');
    }

    final player = players[index];

    if (player.isWithdrawn || _isPlayerEliminated(player)) {
      throw StateError('Player is no longer active');
    }

    return player;
  }

  bool _isPlayerEliminated(GamePlayer player) {
    if (player.isWithdrawn) return false;

    if (usesSharedTeamLife) {
      if (player.eliminationReason != null) return true;

      final team = _teamForPlayer(player);

      return team.isEliminated ||
          (usesSharedTeamPoison &&
              team.poisonCountersFor(players) >= twoHeadedGiantPoisonThreshold);
    }

    return player.isEliminated;
  }

  bool _isPlayerOut(GamePlayer player) {
    return player.isWithdrawn || _isPlayerEliminated(player);
  }

  Game _updatePlayer(GamePlayer updatedPlayer, {DateTime? occurredAt}) {
    final previousPlayer = players.firstWhere(
      (player) => player.id == updatedPlayer.id,
    );

    final actionTime = occurredAt ?? DateTime.now();
    _validateActionTime(actionTime);

    final updatedPlayers = players.map((player) {
      return player.id == updatedPlayer.id ? updatedPlayer : player;
    }).toList();

    var updatedEvents = exitEvents;

    final wasOut = _isPlayerOut(previousPlayer);
    final isOut = _isPlayerOut(updatedPlayer);

    if (!wasOut && isOut) {
      final reason = updatedPlayer.resolvedEliminationReason;

      if (reason == null) {
        throw StateError('Elimination reason is missing');
      }

      updatedEvents = [
        ...exitEvents,
        GameExit(
          playerId: updatedPlayer.id,
          occurredAt: actionTime,
          type: GameExitType.eliminated,
          reason: reason,
        ),
      ];
    }

    if (wasOut && !isOut) {
      updatedEvents = updatedEvents.where(
        (event) => event.playerId != updatedPlayer.id,
      ).toList();
    }

    final updatedGame = _copyWith(
      players: updatedPlayers,
      exitEvents: updatedEvents,
    );

    return updatedGame._autoComplete(completedAt: actionTime);
  }

  Game _eliminateTeam(
    GameTeam team, {
    required EliminationReason reason,
    required DateTime occurredAt,
    String? withdrawingPlayerId,
  }) {
    final updatedPlayers = [...players];
    final updatedEvents = [...exitEvents];

    for (var i = 0; i < updatedPlayers.length; i++) {
      final player = updatedPlayers[i];

      final alreadyExited = updatedEvents.any(
        (event) => event.playerId == player.id,
      );
      if (!team.containsPlayer(player.id) || alreadyExited) {
        continue;
      }

      if (player.id == withdrawingPlayerId) {
        updatedPlayers[i] = player.copyWith(
          isWithdrawn: true,
          withdrawnAt: occurredAt,
        );

        updatedEvents.add(
          GameExit(
            playerId: player.id,
            teamId: team.id,
            occurredAt: occurredAt,
            type: GameExitType.withdrawn,
          ),
        );
      } else {
        updatedPlayers[i] = player.copyWith(
          eliminationReason: reason == EliminationReason.teamLoss
              ? EliminationReason.teamLoss
              : reason,
        );

        updatedEvents.add(
          GameExit(
            playerId: player.id,
            teamId: team.id,
            occurredAt: occurredAt,
            type: GameExitType.teamEliminated,
            reason: reason,
          ),
        );
      }
    }

    return _copyWith(players: updatedPlayers, exitEvents: updatedEvents);
  }

  Game _autoComplete({required DateTime completedAt}) {
    if (!isInProgress) return this;

    if (configuration.teamMode) {
      final activeTeams = teams.where((team) {
        return team.playerIds.any((playerId) {
          final player = players.firstWhere(
            (candidate) => candidate.id == playerId,
          );

          return !_isPlayerOut(player);
        });
      }).toList();

      if (activeTeams.length != 1) return this;

      return _completeTeamGame(
        winner: activeTeams.single,
        completedAt: completedAt,
      );
    }

    final activePlayers = players
        .where((player) => !_isPlayerOut(player))
        .toList();

    if (activePlayers.length != 1) return this;

    return complete(
      placements: _buildIndividualPlacements(activePlayers.single.id),
      finishedAt: completedAt,
    );
  }

  Game _completeTeamGame({
    required GameTeam winner,
    required DateTime completedAt,
  }) {
    final finalTeamPlacements = _buildTeamPlacements(winner.id);

    final finalPlacements = <String, int>{};

    for (final team in teams) {
      final position = finalTeamPlacements[team.id]!;

      for (final playerId in team.playerIds) {
        finalPlacements[playerId] = position;
      }
    }

    return complete(
      placements: finalPlacements,
      teamPlacements: finalTeamPlacements,
      finishedAt: completedAt,
    );
  }

  Map<String, int> _buildIndividualPlacements(String winnerId) {
    final result = <String, int>{winnerId: 1};

    final eventsByTime = <DateTime, List<GameExit>>{};

    for (final event in exitEvents) {
      eventsByTime.putIfAbsent(event.occurredAt, () => []).add(event);
    }

    final timestamps = eventsByTime.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    var position = 2;

    for (final timestamp in timestamps) {
      final events = eventsByTime[timestamp]!;

      // Tutti gli eventi simultanei condividono il piazzamento.
      for (final event in events) {
        result[event.playerId] = position;
      }

      // La posizione successiva salta tutti i posti occupati.
      position += events.length;
    }

    if (result.length != players.length) {
      throw StateError(
        'Cannot calculate final placements: missing exit events',
      );
    }

    return result;
  }

  Map<String, int> _buildTeamPlacements(String winnerTeamId) {
    final result = <String, int>{winnerTeamId: 1};

    final eventsByTime = <DateTime, Set<String>>{};

    for (final event in exitEvents) {
      final teamId =
          event.teamId ??
          _teamForPlayer(
            players.firstWhere((player) => player.id == event.playerId),
          ).id;

      eventsByTime.putIfAbsent(event.occurredAt, () => {}).add(teamId);
    }

    final timestamps = eventsByTime.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    var position = 2;

    for (final timestamp in timestamps) {
      final exitedTeams = eventsByTime[timestamp]!;

      // Le squadre eliminate nello stesso istante sono a pari merito.
      for (final teamId in exitedTeams) {
        result[teamId] = position;
      }

      position += exitedTeams.length;
    }

    if (result.length != teams.length) {
      throw StateError(
        'Cannot calculate team placements: missing team exit events',
      );
    }

    return result;
  }

  Game withdrawPlayer(String playerId, {required DateTime withdrawnAt}) {
    _requireStatus(GameStatus.inProgress);

    final player = players.firstWhere(
      (player) => player.id == playerId,
      orElse: () => throw ArgumentError('Player not found'),
    );

    if (player.isWithdrawn) {
      throw StateError('Player has already withdrawn');
    }

    if (_isPlayerEliminated(player)) {
      throw StateError('Eliminated player cannot withdraw');
    }

    _validateActionTime(withdrawnAt);

    if (usesSharedTeamLife) {
      final team = _teamForPlayer(player);

      final updatedGame = _eliminateTeam(
        team,
        reason: EliminationReason.teamLoss,
        occurredAt: withdrawnAt,
        withdrawingPlayerId: playerId,
      );

      return updatedGame._autoComplete(completedAt: withdrawnAt);
    }

    final updatedPlayers = players.map((candidate) {
      if (candidate.id != playerId) return candidate;

      return candidate.copyWith(isWithdrawn: true, withdrawnAt: withdrawnAt);
    }).toList();

    final updatedEvents = [
      ...exitEvents,
      GameExit(
        playerId: playerId,
        occurredAt: withdrawnAt,
        type: GameExitType.withdrawn,
      ),
    ];

    return _copyWith(
      players: updatedPlayers,
      exitEvents: updatedEvents,
    )._autoComplete(completedAt: withdrawnAt);
  }

  Game complete({
    required Map<String, int> placements,
    required DateTime finishedAt,
    Map<String, int> teamPlacements = const {},
  }) {
    _requireStatus(GameStatus.inProgress);

    if (placements.length != players.length ||
        !placements.keys.toSet().containsAll(
          players.map((player) => player.id),
        )) {
      throw ArgumentError('Every player must have a final placement');
    }

    if (placements.values.any((position) => position < 1)) {
      throw ArgumentError('Placements must be positive');
    }

    if (configuration.teamMode) {
      if (teamPlacements.length != teams.length ||
          !teamPlacements.keys.toSet().containsAll(
            teams.map((team) => team.id),
          )) {
        throw ArgumentError('Every team must have a final placement');
      }

      for (final team in teams) {
        final teamPosition = teamPlacements[team.id];

        for (final playerId in team.playerIds) {
          if (placements[playerId] != teamPosition) {
            throw ArgumentError('Team members must share the team placement');
          }
        }
      }
    }

    if (finishedAt.isBefore(startedAt!)) {
      throw ArgumentError('Finish date cannot precede start date');
    }

    if (exitEvents.any((event) => event.occurredAt.isAfter(finishedAt))) {
      throw ArgumentError('Finish date cannot precede an exit event');
    }

    return _copyWith(
      status: GameStatus.completed,
      finishedAt: finishedAt,
      placements: placements,
      teamPlacements: teamPlacements,
    );
  }

  Game cancel({required DateTime cancelledAt}) {
    _requireStatus(GameStatus.preparing);

    if (cancelledAt.isBefore(createdAt)) {
      throw ArgumentError('Cancellation date cannot precede creation date');
    }

    return _copyWith(status: GameStatus.cancelled, finishedAt: cancelledAt);
  }

  Game abandon({required DateTime abandonedAt}) {
    _requireStatus(GameStatus.inProgress);

    if (abandonedAt.isBefore(startedAt!)) {
      throw ArgumentError('Abandonment date cannot precede start date');
    }

    return _copyWith(status: GameStatus.abandoned, finishedAt: abandonedAt);
  }

  GameTeam _teamForPlayer(GamePlayer player) {
    final teamId = player.teamId;

    if (teamId == null) {
      throw StateError('Player is not assigned to a team');
    }

    return _teamById(teamId);
  }

  GameTeam _teamById(String teamId) {
    return teams.firstWhere(
      (team) => team.id == teamId,
      orElse: () => throw ArgumentError('Team not found'),
    );
  }

  void _validateActionTime(DateTime actionTime) {
    if (startedAt == null || actionTime.isBefore(startedAt!)) {
      throw ArgumentError('Action time cannot precede game start');
    }
  }

  void _requireStatus(GameStatus expected) {
    if (status != expected) {
      throw StateError(
        'Operation requires status $expected, '
        'current status is $status',
      );
    }
  }

  Game _copyWith({
    GameConfiguration? configuration,
    List<GamePlayer>? players,
    List<GameTeam>? teams,
    List<GameExit>? exitEvents,
    DateTime? startedAt,
    DateTime? finishedAt,
    GameStatus? status,
    Map<String, int>? placements,
    Map<String, int>? teamPlacements,
  }) {
    return Game(
      id: id,
      format: format,
      configuration: configuration ?? this.configuration,
      players: players ?? this.players,
      teams: teams ?? this.teams,
      exitEvents: exitEvents ?? this.exitEvents,
      createdAt: createdAt,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      status: status ?? this.status,
      placements: placements ?? this.placements,
      teamPlacements: teamPlacements ?? this.teamPlacements,
    );
  }
}
