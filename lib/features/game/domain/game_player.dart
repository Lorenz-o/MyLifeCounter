enum EliminationReason { life, poison, commanderDamage, teamLoss }

class GamePlayer {
  final String id;
  final String? playerId;
  final String displayName;
  final int life;
  final int startingLife;

  /// Identificativi dei comandanti controllati da questo giocatore.
  final List<String> commanderIds;

  /// Danni da combattimento ricevuti da ciascun comandante avversario.
  final Map<String, int> commanderDamageReceived;

  final int poisonCounters;
  final String? teamId;
  final bool usesSharedTeamPoison;
  final bool usesSharedTeamCommanderDamage;
  final bool isWithdrawn;
  final DateTime? withdrawnAt;
  final EliminationReason? eliminationReason;

  GamePlayer({
    required this.id,
    this.playerId,
    required this.displayName,
    required this.startingLife,
    int? life,
    List<String> commanderIds = const [],
    Map<String, int> commanderDamageReceived = const {},
    this.poisonCounters = 0,
    this.teamId,
    this.usesSharedTeamPoison = false,
    this.usesSharedTeamCommanderDamage = false,
    this.isWithdrawn = false,
    this.withdrawnAt,
    this.eliminationReason,
  }) : life = life ?? startingLife,
       commanderIds = List.unmodifiable(commanderIds),
       commanderDamageReceived = Map.unmodifiable(commanderDamageReceived) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'ID cannot be empty');
    }

    if (displayName.trim().isEmpty) {
      throw ArgumentError.value(
        displayName,
        'displayName',
        'Display name cannot be empty',
      );
    }

    if (startingLife < 0) {
      throw ArgumentError.value(startingLife, 'startingLife');
    }

    if (playerId != null && playerId!.trim().isEmpty) {
      throw ArgumentError.value(playerId, 'playerId');
    }

    if (teamId != null && teamId!.trim().isEmpty) {
      throw ArgumentError.value(teamId, 'teamId');
    }

    if (poisonCounters < 0) {
      throw ArgumentError.value(poisonCounters, 'poisonCounters');
    }

    if (this.commanderIds.any((id) => id.trim().isEmpty || id != id.trim())) {
      throw ArgumentError.value(
        commanderIds,
        'commanderIds',
        'Commander IDs must be non-empty and trimmed',
      );
    }

    if (this.commanderIds.toSet().length != this.commanderIds.length) {
      throw ArgumentError.value(
        commanderIds,
        'commanderIds',
        'Commander IDs must be unique',
      );
    }

    for (final entry in this.commanderDamageReceived.entries) {
      if (entry.key.trim().isEmpty ||
          entry.key != entry.key.trim() ||
          entry.value < 0) {
        throw ArgumentError.value(
          commanderDamageReceived,
          'commanderDamageReceived',
          'Commander IDs must be valid and damage cannot be negative',
        );
      }
    }

    if (usesSharedTeamPoison && teamId == null) {
      throw ArgumentError('Shared team poison requires a team assignment');
    }

    if (usesSharedTeamCommanderDamage && teamId == null) {
      throw ArgumentError(
        'Shared team Commander damage requires a team assignment',
      );
    }
  }

  static const int poisonEliminationThreshold = 10;
  static const int commanderDamageEliminationThreshold = 21;

  bool get isGuest => playerId == null;

  bool get isEliminated {
    if (eliminationReason != null) return true;

    return life <= 0 ||
        (!usesSharedTeamPoison &&
            poisonCounters >= poisonEliminationThreshold) ||
        (!usesSharedTeamCommanderDamage &&
            commanderDamageReceived.values.any(
              (damage) => damage >= commanderDamageEliminationThreshold,
            ));
  }

  bool get isOutOfGame => isWithdrawn || isEliminated;

  EliminationReason? get resolvedEliminationReason {
    if (eliminationReason != null) return eliminationReason;
    if (life <= 0) return EliminationReason.life;

    if (!usesSharedTeamPoison && poisonCounters >= poisonEliminationThreshold) {
      return EliminationReason.poison;
    }

    if (!usesSharedTeamCommanderDamage &&
        commanderDamageReceived.values.any(
          (damage) => damage >= commanderDamageEliminationThreshold,
        )) {
      return EliminationReason.commanderDamage;
    }

    return null;
  }

  GamePlayer adjustLife(int amount) {
    return copyWith(life: life + amount);
  }

  GamePlayer addPoisonCounters(int amount) {
    if (amount < 0) {
      throw ArgumentError.value(amount, 'amount');
    }

    return copyWith(poisonCounters: poisonCounters + amount);
  }

  GamePlayer addCommanderDamage({
    required String commanderId,
    required int amount,
  }) {
    if (commanderId.trim().isEmpty) {
      throw ArgumentError.value(commanderId, 'commanderId');
    }

    if (amount < 0) {
      throw ArgumentError.value(amount, 'amount');
    }

    final updatedDamage = Map<String, int>.from(commanderDamageReceived);

    updatedDamage[commanderId] = (updatedDamage[commanderId] ?? 0) + amount;

    return copyWith(commanderDamageReceived: updatedDamage);
  }

  GamePlayer resetLife() {
    return copyWith(
      life: startingLife,
      poisonCounters: 0,
      commanderDamageReceived: {},
      clearEliminationReason: true,
    );
  }

  GamePlayer associateProfile(String profileId) {
    if (profileId.trim().isEmpty) {
      throw ArgumentError.value(profileId, 'profileId');
    }

    return copyWith(playerId: profileId);
  }

  GamePlayer removeProfile() {
    return copyWith(clearPlayerId: true);
  }

  GamePlayer copyWith({
    String? displayName,
    int? life,
    int? startingLife,
    String? playerId,
    bool clearPlayerId = false,
    List<String>? commanderIds,
    Map<String, int>? commanderDamageReceived,
    int? poisonCounters,
    String? teamId,
    bool clearTeamId = false,
    bool? usesSharedTeamPoison,
    bool? usesSharedTeamCommanderDamage,
    bool? isWithdrawn,
    DateTime? withdrawnAt,
    bool clearWithdrawnAt = false,
    EliminationReason? eliminationReason,
    bool clearEliminationReason = false,
  }) {
    return GamePlayer(
      id: id,
      playerId: clearPlayerId ? null : playerId ?? this.playerId,
      displayName: displayName ?? this.displayName,
      life: life ?? this.life,
      startingLife: startingLife ?? this.startingLife,
      commanderIds: commanderIds ?? this.commanderIds,
      commanderDamageReceived:
          commanderDamageReceived ?? this.commanderDamageReceived,
      poisonCounters: poisonCounters ?? this.poisonCounters,
      teamId: clearTeamId ? null : teamId ?? this.teamId,
      usesSharedTeamPoison: usesSharedTeamPoison ?? this.usesSharedTeamPoison,
      usesSharedTeamCommanderDamage:
          usesSharedTeamCommanderDamage ?? this.usesSharedTeamCommanderDamage,
      isWithdrawn: isWithdrawn ?? this.isWithdrawn,
      withdrawnAt: clearWithdrawnAt ? null : withdrawnAt ?? this.withdrawnAt,
      eliminationReason: clearEliminationReason
          ? null
          : eliminationReason ?? this.eliminationReason,
    );
  }
}
