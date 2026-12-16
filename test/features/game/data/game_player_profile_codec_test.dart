
import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/data/game_json_codec.dart';
import 'package:my_life_counter/features/game/data/game_session_state_codec.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/table_configuration.dart';

void main() {
  group('Game player profile persistence codecs', () {
    const gameCodec = GameJsonCodec();
    const stateCodec = GameSessionStateCodec();

    late Game associatedGame;

    setUp(() {
      var game = Game.create(
        id: 'profile-persistence-test',
        format: GameFormat.commander,
        createdAt: DateTime(2026, 12, 16),
      );

      game = game.addPlayer(
        game.createPlayer(
          id: 'seat-1',
          displayName: 'Giocatore 1',
        ),
      );

      game = game.addPlayer(
        game.createPlayer(
          id: 'seat-2',
          displayName: 'Giocatore 2',
        ),
      );

      game = game.start(
        startedAt: DateTime(2026, 12, 16, 10),
      );

      associatedGame = game.updatePlayerProfile(
        gamePlayerId: 'seat-1',
        profileId: 'profile-1',
      );
    });

    test('conserva il profilo nel salvataggio della partita', () {
      final restored = gameCodec.decodeGame(
        gameCodec.encodeGame(associatedGame),
      );

      expect(restored.players[0].playerId, 'profile-1');
      expect(restored.players[0].displayName, 'Giocatore 1');
    });

    test('conserva il profilo negli snapshot di Undo', () {
      final state = GameSessionState(
        tableConfiguration: TableConfiguration(playerCount: 2),
        undoEntries: [
          GameUndoEntry(
            actionIndex: 0,
            gameBefore: associatedGame,
          ),
        ],
      );

      final restored = stateCodec.decode(
        stateCodec.encode(state),
      );

      expect(restored.undoEntries, hasLength(1));
      expect(
        restored.undoEntries.first.gameBefore.players[0].playerId,
        'profile-1',
      );
    });
  });
}

