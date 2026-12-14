class GamePlayer {
  final String id;
  final String? playerId;
  final String displayName;
  final int life;
  final int startingLife;
  final String? commanderId;
  final String? teamId;
  final bool isWithdrawn;
  final DateTime? withdrawnAt;

  GamePlayer({
    required this.id,
    this.playerId,
    required this.displayName,
    required this.startingLife,
    int? life,
    this.commanderId,
    this.teamId,
    this.isWithdrawn = false,
    this.withdrawnAt,
  }) : life = life ?? startingLife {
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
      throw ArgumentError.value(
        startingLife,
        'startingLife',
        'Starting life cannot be negative',
      );
    }

    if (playerId != null && playerId!.trim().isEmpty) {
      throw ArgumentError.value(playerId, 'playerId');
    }

    if (commanderId != null && commanderId!.trim().isEmpty) {
      throw ArgumentError.value(commanderId, 'commanderId');
    }

    if (teamId != null && teamId!.trim().isEmpty) {
      throw ArgumentError.value(teamId, 'teamId');
    }
  }

  bool get isGuest => playerId == null;

  GamePlayer adjustLife(int amount) {
    return copyWith(life: life + amount);
  }

  GamePlayer resetLife() {
    return copyWith(life: startingLife);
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
    String? commanderId,
    bool clearCommanderId = false,
    String? teamId,
    bool clearTeamId = false,
    bool? isWithdrawn,
    DateTime? withdrawnAt,
    bool clearWithdrawnAt = false,
  }) {
    return GamePlayer(
      id: id,
      playerId: clearPlayerId ? null : playerId ?? this.playerId,
      displayName: displayName ?? this.displayName,
      life: life ?? this.life,
      startingLife: startingLife ?? this.startingLife,
      commanderId: clearCommanderId ? null : commanderId ?? this.commanderId,
      teamId: clearTeamId ? null : teamId ?? this.teamId,
      isWithdrawn: isWithdrawn ?? this.isWithdrawn,
      withdrawnAt: clearWithdrawnAt ? null : withdrawnAt ?? this.withdrawnAt,
    );
  }
}
