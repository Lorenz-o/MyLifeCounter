import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/data/game_json_codec.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';

void main() {
  group('GameJsonCodec', () {
    const codec = GameJsonCodec();

    test('serializes and restores an active Commander game', () {
      var game = Game.create(
        id: 'game-test',
        format: GameFormat.commander,
        createdAt: DateTime(2026, 12, 15, 10),
      );

      game = game.addPlayer(
        game.createPlayer(
          id: 'player-1',
          displayName: 'Player One',
          commanderIds: const ['commander-1'],
        ),
      );

      game = game.addPlayer(
        game.createPlayer(
          id: 'player-2',
          displayName: 'Player Two',
          commanderIds: const ['commander-2'],
        ),
      );

      game = game.start(startedAt: DateTime(2026, 12, 15, 10, 5));

      game = game.adjustPlayerLife('player-1', -3);

      final restored = codec.decodeGame(codec.encodeGame(game));

      expect(restored.id, game.id);
      expect(restored.format, game.format);
      expect(restored.status, game.status);
      expect(restored.players.first.life, 37);
      expect(restored.players.length, 2);
      expect(restored.startedAt, game.startedAt);
    });

    test('preserves Commander damage and poison counters', () {
      var game = Game.create(
        id: 'game-counters',
        format: GameFormat.commander,
        createdAt: DateTime(2026, 12, 15),
      );

      game = game.addPlayer(
        game.createPlayer(
          id: 'player-1',
          displayName: 'Player One',
          commanderIds: const ['commander-1'],
        ),
      );

      game = game.addPlayer(
        game.createPlayer(
          id: 'player-2',
          displayName: 'Player Two',
          commanderIds: const ['commander-2'],
        ),
      );

      game = game.start(startedAt: DateTime(2026, 12, 15, 10));

      game = game.addPoisonCounters('player-1', 4);
      game = game.addCommanderDamage(
        playerId: 'player-1',
        commanderId: 'commander-2',
        amount: 7,
      );

      final restored = codec.decodeGame(codec.encodeGame(game));

      final player = restored.players.first;

      expect(player.poisonCounters, 4);
      expect(player.commanderDamageReceived['commander-2'], 7);
    });
  });
}
