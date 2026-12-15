import 'game_player.dart';

class GameTeam {
  final String id;
  final String name;
  final List<String> playerIds;
  final int startingLife;
  final int life;

  GameTeam({
    required this.id,
    required this.name,
    required List<String> playerIds,
    required this.startingLife,
    int? life,
  }) : playerIds = List.unmodifiable(playerIds),
       life = life ?? startingLife {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Team ID cannot be empty');
    }

    if (name.trim().isEmpty) {
      throw ArgumentError.value(name, 'name', 'Team name cannot be empty');
    }

    if (this.playerIds.isEmpty) {
      throw ArgumentError('A team must have at least one player');
    }

    if (this.playerIds.any((playerId) => playerId.trim().isEmpty)) {
      throw ArgumentError('Player IDs cannot be empty');
    }

    if (this.playerIds.toSet().length != this.playerIds.length) {
      throw ArgumentError('A player cannot appear twice in the same team');
    }

    if (startingLife <= 0) {
      throw ArgumentError.value(startingLife, 'startingLife');
    }
  }

  bool get isEliminated => life <= 0;

  bool get isActive => !isEliminated;

  int get playerCount => playerIds.length;

  bool containsPlayer(String playerId) => playerIds.contains(playerId);

  /// Somma i segnalini veleno dei componenti della squadra.
  int poisonCountersFor(Iterable<GamePlayer> players) {
    final members = players.where((player) => playerIds.contains(player.id));

    return members.fold<int>(
      0,
      (total, player) => total + player.poisonCounters,
    );
  }

  GameTeam adjustLife(int amount) {
    if (isEliminated) {
      throw StateError('An eliminated team cannot be modified');
    }

    return copyWith(life: life + amount);
  }

  GameTeam resetLife() {
    return copyWith(life: startingLife);
  }

  GameTeam copyWith({
    String? name,
    List<String>? playerIds,
    int? startingLife,
    int? life,
  }) {
    return GameTeam(
      id: id,
      name: name ?? this.name,
      playerIds: playerIds ?? this.playerIds,
      startingLife: startingLife ?? this.startingLife,
      life: life ?? this.life,
    );
  }
}
