import 'package:my_life_counter/features/game/domain/game_configuration.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/game_player.dart';
import 'package:my_life_counter/features/game/domain/game_status.dart';

import 'game_exit.dart';

class Game {
  final String id;
  final GameFormat format;
  final GameConfiguration configuration;
  final List<GamePlayer> players;
  final List<GameExit> exitEvents;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final GameStatus status;
  final Map<String, int> placements;

  Game({
    required this.id,
    required this.format,
    required this.configuration,
    required List<GamePlayer> players,
    required this.createdAt,
    List<GameExit> exitEvents = const [],
    this.startedAt,
    this.finishedAt,
    this.status = GameStatus.preparing,
    Map<String, int> placements = const {},
  }) : players = List.unmodifiable(players),
       exitEvents = List.unmodifiable(exitEvents),
       placements = Map.unmodifiable(placements) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Game ID cannot be empty');
    }

    if (players.map((p) => p.id).toSet().length != players.length) {
      throw ArgumentError('Player IDs must be unique');
    }

    if (players.length > configuration.maxPlayers) {
      throw ArgumentError('Too many players for this configuration');
    }

    if (players.any(
      (player) => player.startingLife != configuration.startingLife,
    )) {
      throw ArgumentError('Player starting life must match game configuration');
    }

    if (this.placements.values.any((position) => position < 1)) {
      throw ArgumentError('Placements must be positive');
    }

    final playerIds = players.map((p) => p.id).toSet();

    if (!playerIds.containsAll(this.placements.keys)) {
      throw ArgumentError('Placements contain unknown players');
    }

    // Validazione degli eventi di uscita.
    final exitedPlayerIds = this.exitEvents
        .map((event) => event.playerId)
        .toSet();

    if (exitedPlayerIds.length != this.exitEvents.length) {
      throw ArgumentError('A player can have only one exit event');
    }

    if (!playerIds.containsAll(exitedPlayerIds)) {
      throw ArgumentError('Exit events contain unknown players');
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

    if (status == GameStatus.completed &&
        (startedAt == null ||
            finishedAt == null ||
            this.placements.length != players.length ||
            this.placements.isEmpty)) {
      throw ArgumentError('Completed game requires dates and full placements');
    }

    if ((status == GameStatus.cancelled || status == GameStatus.abandoned) &&
        finishedAt == null) {
      throw ArgumentError('Cancelled or abandoned game needs a finish date');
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

  Set<String> get winnerIds => Set.unmodifiable(
    placements.entries
        .where((entry) => entry.value == 1)
        .map((entry) => entry.key),
  );

  List<GameExit> get eliminationHistory => exitEvents;

  bool get isPreparing => status == GameStatus.preparing;
  bool get isInProgress => status == GameStatus.inProgress;
  bool get isCompleted => status == GameStatus.completed;

  Game updateConfiguration(GameConfiguration newConfiguration) {
    _requireStatus(GameStatus.preparing);

    if (players.length > newConfiguration.maxPlayers) {
      throw ArgumentError('Current player count exceeds the new maximum');
    }

    final updatedPlayers = players.map((player) {
      return player.copyWith(
        startingLife: newConfiguration.startingLife,
        life: newConfiguration.startingLife,
      );
    }).toList();

    return _copyWith(configuration: newConfiguration, players: updatedPlayers);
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
    );

    return _copyWith(players: [...players, configuredPlayer]);
  }

  Game removePlayer(String playerId) {
    _requireStatus(GameStatus.preparing);

    if (!players.any((p) => p.id == playerId)) {
      throw ArgumentError('Player not found');
    }

    return _copyWith(players: players.where((p) => p.id != playerId).toList());
  }

  Game start({required DateTime startedAt}) {
    _requireStatus(GameStatus.preparing);

    if (!configuration.supportsPlayerCount(players.length)) {
      throw StateError('Player count is not supported by this configuration');
    }

    if (startedAt.isBefore(createdAt)) {
      throw ArgumentError('Start date cannot precede creation date');
    }

    return _copyWith(status: GameStatus.inProgress, startedAt: startedAt);
  }

  Game adjustPlayerLife(String playerId, int amount, {DateTime? occurredAt}) {
    final player = _requireActivePlayer(playerId);

    return _updatePlayer(
      player.copyWith(life: player.life + amount),
      occurredAt: occurredAt,
    );
  }

  Game addPoisonCounters(String playerId, int amount, {DateTime? occurredAt}) {
    final player = _requireActivePlayer(playerId);

    if (amount < 0) {
      throw ArgumentError.value(amount, 'amount');
    }

    return _updatePlayer(
      player.addPoisonCounters(amount),
      occurredAt: occurredAt,
    );
  }

  Game addCommanderDamage({
    required String playerId,
    required String commanderId,
    required int amount,
    DateTime? occurredAt,
  }) {
    final player = _requireActivePlayer(playerId);

    if (amount < 0) {
      throw ArgumentError.value(amount, 'amount');
    }

    return _updatePlayer(
      player.addCommanderDamage(commanderId: commanderId, amount: amount),
      occurredAt: occurredAt,
    );
  }

  GamePlayer _requireActivePlayer(String playerId) {
    _requireStatus(GameStatus.inProgress);

    final index = players.indexWhere((player) => player.id == playerId);

    if (index == -1) {
      throw ArgumentError('Player not found');
    }

    final player = players[index];

    if (player.isWithdrawn) {
      throw StateError('Withdrawn player cannot be modified');
    }

    if (player.isEliminated) {
      throw StateError('Eliminated player cannot be modified');
    }

    return player;
  }

  Game _updatePlayer(GamePlayer updatedPlayer, {DateTime? occurredAt}) {
    final previousPlayer = players.firstWhere(
      (player) => player.id == updatedPlayer.id,
    );

    final actionTime = occurredAt ?? DateTime.now();

    final updatedPlayers = players.map((player) {
      return player.id == updatedPlayer.id ? updatedPlayer : player;
    }).toList();

    var updatedEvents = exitEvents;

    // Registra un evento solo quando il giocatore passa
    // da attivo a fuori gioco.
    if (!previousPlayer.isOutOfGame && updatedPlayer.isOutOfGame) {
      if (actionTime.isBefore(startedAt!)) {
        throw ArgumentError('Exit time cannot precede game start');
      }

      updatedEvents = [
        ...exitEvents,
        GameExit(
          playerId: updatedPlayer.id,
          occurredAt: actionTime,
          type: GameExitType.eliminated,
          reason: updatedPlayer.resolvedEliminationReason!,
        ),
      ];
    }

    final updatedGame = _copyWith(
      players: updatedPlayers,
      exitEvents: updatedEvents,
    );

    return updatedGame._autoCompleteIfSinglePlayer(completedAt: actionTime);
  }

  Game _autoCompleteIfSinglePlayer({required DateTime completedAt}) {
    if (!isInProgress) return this;

    final activePlayers = players
        .where((player) => !player.isOutOfGame)
        .toList();

    // Nessun vincitore automatico se tutti sono fuori partita.
    if (activePlayers.length != 1) return this;

    final winner = activePlayers.single;
    final finalPlacements = _buildFinalPlacements(winner.id);

    return complete(placements: finalPlacements, finishedAt: completedAt);
  }

  Map<String, int> _buildFinalPlacements(String winnerId) {
    final finalPlacements = <String, int>{winnerId: 1};

    // Raggruppa gli eventi con lo stesso timestamp:
    // i giocatori usciti nello stesso momento sono a pari merito.
    final eventsByTime = <DateTime, List<GameExit>>{};

    for (final event in exitEvents) {
      eventsByTime.putIfAbsent(event.occurredAt, () => []).add(event);
    }

    // Gli ultimi a uscire ottengono le posizioni migliori.
    final timestamps = eventsByTime.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    var position = 2;

    for (final timestamp in timestamps) {
      final events = eventsByTime[timestamp]!;

      for (final event in events) {
        finalPlacements[event.playerId] = position;
      }

      // Ranking competitivo: dopo un pareggio si salta
      // il numero di posizioni occupate.
      position += events.length;
    }

    if (finalPlacements.length != players.length) {
      throw StateError(
        'Cannot calculate final placements: missing exit events',
      );
    }

    return finalPlacements;
  }

  Game withdrawPlayer(String playerId, {required DateTime withdrawnAt}) {
    _requireStatus(GameStatus.inProgress);

    final index = players.indexWhere((player) => player.id == playerId);

    if (index == -1) {
      throw ArgumentError('Player not found');
    }

    final player = players[index];

    if (player.isWithdrawn) {
      throw StateError('Player has already withdrawn');
    }

    if (player.isEliminated) {
      throw StateError('Eliminated player cannot withdraw');
    }

    if (withdrawnAt.isBefore(startedAt!)) {
      throw ArgumentError('Withdrawal time cannot precede game start');
    }

    final updatedPlayers = [...players];

    updatedPlayers[index] = player.copyWith(
      isWithdrawn: true,
      withdrawnAt: withdrawnAt,
    );

    final updatedEvents = [
      ...exitEvents,
      GameExit(
        playerId: playerId,
        occurredAt: withdrawnAt,
        type: GameExitType.withdrawn,
      ),
    ];

    final updatedGame = _copyWith(
      players: updatedPlayers,
      exitEvents: updatedEvents,
    );

    return updatedGame._autoCompleteIfSinglePlayer(completedAt: withdrawnAt);
  }

  Game complete({
    required Map<String, int> placements,
    required DateTime finishedAt,
  }) {
    _requireStatus(GameStatus.inProgress);

    if (placements.length != players.length ||
        !placements.keys.toSet().containsAll(players.map((p) => p.id))) {
      throw ArgumentError('Every player must have a final placement');
    }

    if (placements.values.any((position) => position < 1)) {
      throw ArgumentError('Placements must be positive');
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
    List<GameExit>? exitEvents,
    DateTime? startedAt,
    DateTime? finishedAt,
    GameStatus? status,
    Map<String, int>? placements,
  }) {
    return Game(
      id: id,
      format: format,
      configuration: configuration ?? this.configuration,
      players: players ?? this.players,
      exitEvents: exitEvents ?? this.exitEvents,
      createdAt: createdAt,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      status: status ?? this.status,
      placements: placements ?? this.placements,
    );
  }
}
