import 'package:flutter/foundation.dart';

import '../../../game/domain/game.dart';
import '../../../game/domain/game_action.dart';
import '../../../game/domain/game_counter_adjustments.dart';
import '../../../game/domain/game_format.dart';
import '../../../game/domain/game_player.dart';
import '../../../game/domain/game_team.dart';
import '../../../game/domain/table_configuration.dart';

class GameSessionController extends ChangeNotifier {
  Game? _game;
  TableConfiguration? _tableConfiguration;

  final List<GameAction> _actions = [];
  final List<_UndoEntry> _undoEntries = [];

  Game get game => _game!;
  TableConfiguration get tableConfiguration => _tableConfiguration!;

  List<GameAction> get actions => List.unmodifiable(_actions);
  bool get canUndo => _undoEntries.isNotEmpty;

  GameAction? get lastAction => _actions.isEmpty ? null : _actions.last;

  GameSessionController() {
    startNewGame(format: GameFormat.commander, playerCount: 4);
  }

  void startNewGame({required GameFormat format, required int playerCount}) {
    var next = Game.create(
      id: 'game-${DateTime.now().microsecondsSinceEpoch}',
      format: format,
      createdAt: DateTime.now(),
    );

    for (var i = 0; i < playerCount; i++) {
      final id = 'seat-${i + 1}';

      next = next.addPlayer(
        next.createPlayer(
          id: id,
          displayName: 'Giocatore ${i + 1}',
          teamId: format == GameFormat.twoHeadedGiant
              ? (i < 2 ? 'team-1' : 'team-2')
              : null,
          commanderIds: next.configuration.commanderEnabled
              ? ['commander-$id']
              : const [],
        ),
      );
    }

    if (format == GameFormat.twoHeadedGiant) {
      next = next.addTeam(
        GameTeam(
          id: 'team-1',
          name: 'Squadra 1',
          playerIds: const ['seat-1', 'seat-2'],
          startingLife: next.configuration.startingLife,
        ),
      );

      next = next.addTeam(
        GameTeam(
          id: 'team-2',
          name: 'Squadra 2',
          playerIds: const ['seat-3', 'seat-4'],
          startingLife: next.configuration.startingLife,
        ),
      );
    }

    _game = next.start(startedAt: DateTime.now());

    _tableConfiguration = TableConfiguration(
      playerCount: playerCount,
      layout: TableLayoutPreset.twoColumns,
    );

    _actions.clear();
    _undoEntries.clear();

    notifyListeners();
  }

  void setTableLayout(TableLayoutPreset layout) {
    _tableConfiguration = tableConfiguration.copyWith(layout: layout);
    notifyListeners();
  }

  void togglePlayerRotation(int playerIndex) {
    _tableConfiguration = tableConfiguration.togglePlayerRotation(playerIndex);
    notifyListeners();
  }

  void adjustLife(String playerId, int amount) {
    final player = _playerById(playerId);
    final updated = game.adjustPlayerLife(playerId, amount);

    _commit(
      updated,
      type: GameActionType.life,
      playerId: playerId,
      playerName: player.displayName,
      amount: amount,
    );
  }

  void adjustPoison(String playerId, int amount) {
    final player = _playerById(playerId);
    final updated = game.adjustPoisonCounters(playerId, amount);

    _commit(
      updated,
      type: GameActionType.poison,
      playerId: playerId,
      playerName: player.displayName,
      amount: amount,
    );
  }

  void addPoison(String playerId, int amount) {
    adjustPoison(playerId, amount);
  }

  void adjustCommanderDamage({
    required String playerId,
    required String commanderId,
    required int amount,
  }) {
    final player = _playerById(playerId);

    final updated = game.adjustCommanderDamage(
      playerId: playerId,
      commanderId: commanderId,
      amount: amount,
    );

    _commit(
      updated,
      type: GameActionType.commanderDamage,
      playerId: playerId,
      playerName: player.displayName,
      sourceId: commanderId,
      amount: amount,
    );
  }

  void addCommanderDamage({
    required String playerId,
    required String commanderId,
    required int amount,
  }) {
    adjustCommanderDamage(
      playerId: playerId,
      commanderId: commanderId,
      amount: amount,
    );
  }

  void withdraw(String playerId) {
    final player = _playerById(playerId);

    final updated = game.withdrawPlayer(playerId, withdrawnAt: DateTime.now());

    _commit(
      updated,
      type: GameActionType.withdrawal,
      playerId: playerId,
      playerName: player.displayName,
      amount: 0,
    );
  }

  bool undo() {
    if (_undoEntries.isEmpty) return false;

    final entry = _undoEntries.removeLast();

    _game = entry.gameBefore;
    _actions[entry.actionIndex] = _actions[entry.actionIndex].markUndone(
      DateTime.now(),
    );

    notifyListeners();
    return true;
  }

  GamePlayer _playerById(String playerId) {
    return game.players.firstWhere(
      (player) => player.id == playerId,
      orElse: () => throw ArgumentError('Player not found: $playerId'),
    );
  }

  void _commit(
    Game updatedGame, {
    required GameActionType type,
    required String playerId,
    required String playerName,
    required int amount,
    String? sourceId,
  }) {
    final previousGame = game;

    if (identical(previousGame, updatedGame)) return;

    final now = DateTime.now();

    final action = GameAction(
      id: 'action-${now.microsecondsSinceEpoch}-${_actions.length}',
      type: type,
      playerId: playerId,
      playerName: playerName,
      sourceId: sourceId,
      amount: amount,
      occurredAt: now,
    );

    _undoEntries.add(
      _UndoEntry(actionIndex: _actions.length, gameBefore: previousGame),
    );

    _actions.add(action);
    _game = updatedGame;

    notifyListeners();
  }
}

class _UndoEntry {
  final int actionIndex;
  final Game gameBefore;

  const _UndoEntry({required this.actionIndex, required this.gameBefore});
}
