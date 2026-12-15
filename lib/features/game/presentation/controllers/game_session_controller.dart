import 'package:flutter/foundation.dart';

import '../../../game/domain/game.dart';
import '../../../game/domain/game_counter_adjustments.dart';
import '../../../game/domain/game_format.dart';
import '../../../game/domain/game_team.dart';
import '../../../game/domain/table_configuration.dart';

class GameSessionController extends ChangeNotifier {
  Game? _game;
  TableConfiguration? _tableConfiguration;

  Game get game => _game!;
  TableConfiguration get tableConfiguration => _tableConfiguration!;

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
    _game = game.adjustPlayerLife(playerId, amount);
    notifyListeners();
  }

  void adjustPoison(String playerId, int amount) {
    _game = game.adjustPoisonCounters(playerId, amount);
    notifyListeners();
  }

  void adjustCommanderDamage({
    required String playerId,
    required String commanderId,
    required int amount,
  }) {
    _game = game.adjustCommanderDamage(
      playerId: playerId,
      commanderId: commanderId,
      amount: amount,
    );

    notifyListeners();
  }

  void withdraw(String playerId) {
    _game = game.withdrawPlayer(playerId, withdrawnAt: DateTime.now());

    notifyListeners();
  }

  void addPoison(String playerId, int amount) {
    adjustPoison(playerId, amount);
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
}
