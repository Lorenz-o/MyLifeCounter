
import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/data/game_json_codec.dart';
import 'package:my_life_counter/features/game/data/game_session_state_codec.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/table_configuration.dart';

void main() {
  group('GameSessionStateCodec', () {
    const codec = GameSessionStateCodec();

    test('preserves table layout and player rotations', () {
      final state = GameSessionState(
        tableConfiguration: TableConfiguration(
          playerCount: 4,
          layout: TableLayoutPreset.threeColumns,
          rotatedPlayers: {1, 3},
        ),
        undoEntries: const [],
      );

      final restored = codec.decode(codec.encode(state));

      expect(
        restored.tableConfiguration.layout,
        TableLayoutPreset.threeColumns,
      );
      expect(
        restored.tableConfiguration.rotatedPlayers,
        {1, 3},
      );
    });

    test('preserves undo game snapshots', () {
      final game = Game.create(
        id: 'undo-test',
        format: GameFormat.commander,
        createdAt: DateTime(2026, 12, 15),
      );

      final state = GameSessionState(
        tableConfiguration: TableConfiguration(
          playerCount: 2,
        ),
        undoEntries: [
          GameUndoEntry(
            actionIndex: 0,
            gameBefore: game,
          ),
        ],
      );

      final restored = codec.decode(codec.encode(state));

      expect(restored.undoEntries, hasLength(1));
      expect(restored.undoEntries.first.actionIndex, 0);
      expect(restored.undoEntries.first.gameBefore.id, 'undo-test');
    });
  });
}

