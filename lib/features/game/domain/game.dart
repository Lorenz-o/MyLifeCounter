import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/game_player.dart';
import 'package:my_life_counter/features/game/domain/game_status.dart';

class Game {
  final String id;
  final GameFormat format;
  final List<GamePlayer> players;
  final DateTime createdAt;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final GameStatus status;

  // Chiave: ID del partecipante. Valore: posizione finale.
  // Più partecipanti possono condividere la stessa posizione.
  final Map<String, int> placements;

  Game({
    required this.id,
    required this.format,
    required List<GamePlayer> players,
    required this.createdAt,
    this.startedAt,
    this.finishedAt,
    this.status = GameStatus.preparing,
    Map<String, int> placements = const {},
  }) : players = List.unmodifiable(players),
       placements = Map.unmodifiable(placements) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Game ID cannot be empty');
    }

    if (players.map((p) => p.id).toSet().length != players.length) {
      throw ArgumentError('Player IDs must be unique');
    }

    if (this.placements.values.any((position) => position < 1)) {
      throw ArgumentError('Placements must be positive');
    }

    final playerIds = players.map((p) => p.id).toSet();

    if (!playerIds.containsAll(this.placements.keys)) {
      throw ArgumentError('Placements contain unknown players');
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

  Set<String> get winnerIds => Set.unmodifiable(
    placements.entries
        .where((entry) => entry.value == 1)
        .map((entry) => entry.key),
  );

  bool get isPreparing => status == GameStatus.preparing;
  bool get isInProgress => status == GameStatus.inProgress;
  bool get isCompleted => status == GameStatus.completed;

  Game addPlayer(GamePlayer player) {
    _requireStatus(GameStatus.preparing);

    if (players.any((p) => p.id == player.id)) {
      throw ArgumentError('Player already exists in this game');
    }

    return _copyWith(players: [...players, player]);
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

    if (players.length < 2) {
      throw StateError('At least two players are required');
    }

    return _copyWith(status: GameStatus.inProgress, startedAt: startedAt);
  }

  Game withdrawPlayer(String playerId, {required DateTime withdrawnAt}) {
    _requireStatus(GameStatus.inProgress);

    final index = players.indexWhere((p) => p.id == playerId);

    if (index == -1) {
      throw ArgumentError('Player not found');
    }

    if (players[index].isWithdrawn) {
      throw StateError('Player has already withdrawn');
    }

    final updatedPlayers = [...players];
    updatedPlayers[index] = players[index].copyWith(
      isWithdrawn: true,
      withdrawnAt: withdrawnAt,
    );

    return _copyWith(players: updatedPlayers);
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

    if (!placements.values.any((position) => position == 1)) {
      throw ArgumentError('At least one winner is required');
    }

    if (finishedAt.isBefore(startedAt!)) {
      throw ArgumentError('Finish date cannot precede start date');
    }

    return _copyWith(
      status: GameStatus.completed,
      finishedAt: finishedAt,
      placements: placements,
    );
  }

  Game cancel({required DateTime cancelledAt}) {
    _requireStatus(GameStatus.preparing);

    return _copyWith(status: GameStatus.cancelled, finishedAt: cancelledAt);
  }

  Game abandon({required DateTime abandonedAt}) {
    _requireStatus(GameStatus.inProgress);

    return _copyWith(status: GameStatus.abandoned, finishedAt: abandonedAt);
  }

  void _requireStatus(GameStatus expected) {
    if (status != expected) {
      throw StateError(
        'Operation requires status $expected, current status is $status',
      );
    }
  }

  Game _copyWith({
    List<GamePlayer>? players,
    DateTime? startedAt,
    DateTime? finishedAt,
    GameStatus? status,
    Map<String, int>? placements,
  }) {
    return Game(
      id: id,
      format: format,
      players: players ?? this.players,
      createdAt: createdAt,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      status: status ?? this.status,
      placements: placements ?? this.placements,
    );
  }
}
