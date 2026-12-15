import 'game_player.dart';

enum GameExitType { eliminated, withdrawn, teamEliminated }

class GameExit {
  final String playerId;
  final String? teamId;
  final DateTime occurredAt;
  final GameExitType type;
  final EliminationReason? reason;

  GameExit({
    required this.playerId,
    required this.occurredAt,
    required this.type,
    this.teamId,
    this.reason,
  }) {
    if (playerId.trim().isEmpty) {
      throw ArgumentError.value(playerId, 'playerId');
    }

    if (teamId != null && teamId!.trim().isEmpty) {
      throw ArgumentError.value(teamId, 'teamId');
    }

    if (type == GameExitType.eliminated && reason == null) {
      throw ArgumentError('An elimination must have a reason');
    }

    if (type == GameExitType.withdrawn && reason != null) {
      throw ArgumentError('A withdrawal cannot have an elimination reason');
    }

    if (type == GameExitType.teamEliminated && teamId == null) {
      throw ArgumentError('A team elimination must identify the team');
    }
  }

  bool get isElimination =>
      type == GameExitType.eliminated || type == GameExitType.teamEliminated;

  bool get isWithdrawal => type == GameExitType.withdrawn;
}
