import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/players/domain/player.dart';

void main() {
  group('Player', () {
    final createdAt = DateTime(2026, 12, 14);

    test('creates a player with valid data', () {
      final player = Player(
        id: 'player-1',
        name: 'Lorenzo',
        createdAt: createdAt,
      );

      expect(player.id, 'player-1');
      expect(player.name, 'Lorenzo');
      expect(player.createdAt, createdAt);
      expect(player.avatarId, isNull);
    });

    test('supports a local avatar identifier', () {
      final player = Player(
        id: 'player-1',
        name: 'Lorenzo',
        createdAt: createdAt,
        avatarId: 'avatar-01',
      );

      expect(player.avatarId, 'avatar-01');
    });

    test('rejects an empty ID', () {
      expect(
        () => Player(id: ' ', name: 'Lorenzo', createdAt: createdAt),
        throwsArgumentError,
      );
    });

    test('rejects an empty name', () {
      expect(
        () => Player(id: 'player-1', name: ' ', createdAt: createdAt),
        throwsArgumentError,
      );
    });

    test('copyWith updates the name without changing the ID', () {
      final player = Player(
        id: 'player-1',
        name: 'Lorenzo',
        createdAt: createdAt,
      );

      final updatedPlayer = player.copyWith(name: 'Lory');

      expect(updatedPlayer.id, player.id);
      expect(updatedPlayer.name, 'Lory');
      expect(updatedPlayer.createdAt, createdAt);
    });
  });
}
