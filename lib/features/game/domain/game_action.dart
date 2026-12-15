enum GameActionType { life, poison, commanderDamage, withdrawal }

class GameAction {
  final String id;
  final GameActionType type;
  final String playerId;
  final String playerName;
  final String? sourceId;
  final int amount;
  final DateTime occurredAt;
  final DateTime? undoneAt;

  const GameAction({
    required this.id,
    required this.type,
    required this.playerId,
    required this.playerName,
    required this.amount,
    required this.occurredAt,
    this.sourceId,
    this.undoneAt,
  });

  bool get isUndone => undoneAt != null;

  String get description {
    switch (type) {
      case GameActionType.life:
        return '$playerName: ${_signedAmount(amount)} punti vita';

      case GameActionType.poison:
        return '$playerName: ${_signedAmount(amount)} veleno';

      case GameActionType.commanderDamage:
        return '$playerName: ${_signedAmount(amount)} danni Commander';

      case GameActionType.withdrawal:
        return '$playerName si è ritirato';
    }
  }

  String _signedAmount(int value) {
    return value > 0 ? '+$value' : '$value';
  }

  GameAction markUndone(DateTime date) {
    return GameAction(
      id: id,
      type: type,
      playerId: playerId,
      playerName: playerName,
      sourceId: sourceId,
      amount: amount,
      occurredAt: occurredAt,
      undoneAt: date,
    );
  }
}
