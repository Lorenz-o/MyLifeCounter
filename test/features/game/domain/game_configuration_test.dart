import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_configuration.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';

void main() {
  group('GameConfiguration', () {
    test('Commander defaults to 40 life and 2-6 players', () {
      final config = GameConfiguration.defaultsFor(GameFormat.commander);

      expect(config.startingLife, 40);
      expect(config.minPlayers, 2);
      expect(config.maxPlayers, 6);
      expect(config.commanderEnabled, isTrue);
      expect(config.teamMode, isFalse);
    });

    test('Standard defaults to 20 life and 2 players', () {
      final config = GameConfiguration.defaultsFor(GameFormat.standard);

      expect(config.startingLife, 20);
      expect(config.minPlayers, 2);
      expect(config.maxPlayers, 2);
    });

    test('Brawl defaults to 25 life and exactly 2 players', () {
      final config = GameConfiguration.defaultsFor(GameFormat.brawl);

      expect(config.startingLife, 25);
      expect(config.minPlayers, 2);
      expect(config.maxPlayers, 2);
      expect(config.commanderEnabled, isTrue);
    });

    test('Duel Commander defaults to 20 life and exactly 2 players', () {
      final config = GameConfiguration.defaultsFor(GameFormat.duelCommander);

      expect(config.startingLife, 20);
      expect(config.minPlayers, 2);
      expect(config.maxPlayers, 2);
      expect(config.commanderEnabled, isTrue);
    });

    test('Two-Headed Giant Commander uses 60 shared team life', () {
      final config = GameConfiguration.defaultsFor(
        GameFormat.twoHeadedGiantCommander,
      );

      expect(config.startingLife, 60);
      expect(config.minPlayers, 4);
      expect(config.maxPlayers, 4);
      expect(config.teamMode, isTrue);
      expect(config.sharedTeamLife, isTrue);
      expect(config.commanderEnabled, isTrue);
    });

    test('Two-Headed Giant uses shared team life', () {
      final config = GameConfiguration.defaultsFor(GameFormat.twoHeadedGiant);

      expect(config.startingLife, 30);
      expect(config.minPlayers, 4);
      expect(config.maxPlayers, 4);
      expect(config.teamMode, isTrue);
      expect(config.sharedTeamLife, isTrue);
    });

    test('Casual allows custom life and 2-6 players', () {
      final config = GameConfiguration.defaultsFor(GameFormat.casual);

      expect(config.startingLife, 20);
      expect(config.minPlayers, 2);
      expect(config.maxPlayers, 6);
    });

    test('Game rejects custom configuration for an official format', () {
      final altered = GameConfiguration.defaultsFor(
        GameFormat.commander,
      ).copyWith(startingLife: 30);

      expect(
        () => Game(
          id: 'official-format-lock',
          format: GameFormat.commander,
          configuration: altered,
          players: const [],
          createdAt: DateTime(2026, 12, 16),
        ),
        throwsArgumentError,
      );
    });

    test('supports valid player counts', () {
      final config = GameConfiguration.defaultsFor(GameFormat.commander);

      expect(config.supportsPlayerCount(2), isTrue);
      expect(config.supportsPlayerCount(4), isTrue);
      expect(config.supportsPlayerCount(6), isTrue);
      expect(config.supportsPlayerCount(1), isFalse);
      expect(config.supportsPlayerCount(7), isFalse);
    });

    test('copyWith updates selected properties', () {
      final original = GameConfiguration.defaultsFor(GameFormat.commander);

      final updated = original.copyWith(startingLife: 30, maxPlayers: 4);

      expect(updated.startingLife, 30);
      expect(updated.maxPlayers, 4);
      expect(updated.minPlayers, 2);
      expect(original.startingLife, 40);
      expect(original.maxPlayers, 6);
    });

    test('stores custom rules', () {
      final config = GameConfiguration(
        startingLife: 30,
        minPlayers: 2,
        maxPlayers: 6,
        customRules: ['No extra turns', 'Starting hand: 8 cards'],
      );

      expect(config.customRules.length, 2);
      expect(config.customRules.first, 'No extra turns');
    });

    test('rejects non-positive starting life', () {
      expect(
        () => GameConfiguration(startingLife: 0, minPlayers: 2, maxPlayers: 4),
        throwsArgumentError,
      );
    });

    test('rejects unsupported minimum player count', () {
      expect(
        () => GameConfiguration(startingLife: 20, minPlayers: 1, maxPlayers: 4),
        throwsArgumentError,
      );
    });

    test('rejects maximum players below minimum', () {
      expect(
        () => GameConfiguration(startingLife: 20, minPlayers: 4, maxPlayers: 2),
        throwsArgumentError,
      );
    });

    test('rejects shared team life without team mode', () {
      expect(
        () => GameConfiguration(
          startingLife: 30,
          minPlayers: 4,
          maxPlayers: 4,
          sharedTeamLife: true,
        ),
        throwsArgumentError,
      );
    });

    test('rejects empty custom rules', () {
      expect(
        () => GameConfiguration(
          startingLife: 20,
          minPlayers: 2,
          maxPlayers: 4,
          customRules: ['Valid rule', ' '],
        ),
        throwsArgumentError,
      );
    });
  });
}
