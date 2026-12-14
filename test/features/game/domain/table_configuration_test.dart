import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/table_configuration.dart';

void main() {
  group('TableConfiguration', () {
    test('calculates grid dimensions', () {
      final config = TableConfiguration(
        playerCount: 5,
        layout: TableLayoutPreset.threeColumns,
      );

      expect(config.columns, 3);
      expect(config.rows, 2);
    });

    test('supports two players in two columns', () {
      final config = TableConfiguration(
        playerCount: 2,
        layout: TableLayoutPreset.twoColumns,
      );

      expect(config.columns, 2);
      expect(config.rows, 1);
    });

    test('toggles individual player rotation', () {
      final config = TableConfiguration(playerCount: 4);

      final rotated = config.togglePlayerRotation(1);

      expect(rotated.isPlayerRotated(1), isTrue);
      expect(rotated.isPlayerRotated(0), isFalse);

      final restored = rotated.togglePlayerRotation(1);

      expect(restored.isPlayerRotated(1), isFalse);
    });

    test('rejects invalid player counts', () {
      expect(() => TableConfiguration(playerCount: 1), throwsArgumentError);

      expect(() => TableConfiguration(playerCount: 7), throwsArgumentError);
    });

    test('rejects rotation for nonexistent players', () {
      expect(
        () => TableConfiguration(playerCount: 2, rotatedPlayers: {2}),
        throwsArgumentError,
      );
    });
  });
}
