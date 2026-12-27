
import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';

void main() {
  group('Game player profile association', () {
    late Game game;

    setUp(() {
      game = Game.create(
        id: 'game-profile-test',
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
    });

    test('associa un profilo senza modificare il nome storico', () {
      final updated = game.updatePlayerProfile(
        gamePlayerId: 'seat-1',
        profileId: 'profile-1',
      );

      expect(updated.players[0].playerId, 'profile-1');
      expect(updated.players[0].displayName, 'Giocatore 1');
      expect(game.players[0].playerId, isNull);
    });

    test('impedisce di assegnare lo stesso profilo a due giocatori', () {
      final updated = game.updatePlayerProfile(
        gamePlayerId: 'seat-1',
        profileId: 'profile-1',
      );

      expect(
            () => updated.updatePlayerProfile(
          gamePlayerId: 'seat-2',
          profileId: 'profile-1',
        ),
        throwsStateError,
      );
    });

    test('consente di scollegare un profilo', () {
      final associated = game.updatePlayerProfile(
        gamePlayerId: 'seat-1',
        profileId: 'profile-1',
      );

      final updated = associated.updatePlayerProfile(
        gamePlayerId: 'seat-1',
        profileId: null,
      );

      expect(updated.players[0].playerId, isNull);
    });

    test('rifiuta un identificativo profilo vuoto', () {
      expect(
            () => game.updatePlayerProfile(
          gamePlayerId: 'seat-1',
          profileId: '   ',
        ),
        throwsArgumentError,
      );
    });

    test('rifiuta un giocatore inesistente', () {
      expect(
            () => game.updatePlayerProfile(
          gamePlayerId: 'inesistente',
          profileId: 'profile-1',
        ),
        throwsArgumentError,
      );
    });

    test('consente associazioni durante la preparazione', () {
      final preparingGame = Game.create(
        id: 'preparing-game',
        format: GameFormat.commander,
        createdAt: DateTime(2026, 12, 16),
      ).addPlayer(
        Game.create(
          id: 'preparing-game-player-factory',
          format: GameFormat.commander,
          createdAt: DateTime(2026, 12, 16),
        ).createPlayer(
          id: 'seat-1',
          displayName: 'Giocatore 1',
        ),
      );

      final updated = preparingGame.updatePlayerProfile(
        gamePlayerId: 'seat-1',
        profileId: 'profile-1',
      );

      expect(updated.players.single.playerId, 'profile-1');
      expect(updated.isPreparing, isTrue);
    });
  });
}

