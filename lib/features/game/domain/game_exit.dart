import 'game_player.dart';

enum GameExitType { eliminated, withdrawn }

class GameExit {
  final String playerId;
  final DateTime occurredAt;
  final GameExitType type;
  final EliminationReason? reason;

  GameExit({
    required this.playerId,
    required this.occurredAt,
    required this.type,
    this.reason,
  }) {
    if (playerId.trim().isEmpty) {
      throw ArgumentError.value(playerId, 'playerId');
    }

    if (type == GameExitType.eliminated && reason == null) {
      throw ArgumentError('An elimination must have a reason');
    }

    if (type == GameExitType.withdrawn && reason != null) {
      throw ArgumentError('A withdrawal cannot have an elimination reason');
    }
  }

  bool get isElimination => type == GameExitType.eliminated;

  bool get isWithdrawal => type == GameExitType.withdrawn;
}
