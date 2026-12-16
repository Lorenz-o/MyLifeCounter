
import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/presentation/controllers/game_session_controller.dart';

void main() {
  group('GameSessionController profile association', () {
    late GameSessionController controller;

    setUp(() {
      controller = GameSessionController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('associa un profilo senza registrare un’azione di gioco', () {
      controller.updatePlayerProfile(
        gamePlayerId: 'seat-1',
        profileId: 'profile-1',
      );

      expect(controller.game.players[0].playerId, 'profile-1');
      expect(controller.actions, isEmpty);
      expect(controller.canUndo, isFalse);
    });

    test('impedisce di associare lo stesso profilo a due giocatori', () {
      controller.updatePlayerProfile(
        gamePlayerId: 'seat-1',
        profileId: 'profile-1',
      );

      expect(
            () => controller.updatePlayerProfile(
          gamePlayerId: 'seat-2',
          profileId: 'profile-1',
        ),
        throwsStateError,
      );

      expect(controller.game.players[1].playerId, isNull);
    });

    test('consente di scollegare un profilo', () {
      controller.updatePlayerProfile(
        gamePlayerId: 'seat-1',
        profileId: 'profile-1',
      );

      controller.updatePlayerProfile(
        gamePlayerId: 'seat-1',
        profileId: null,
      );

      expect(controller.game.players[0].playerId, isNull);
    });

    test('mantiene il profilo associato dopo Undo', () {
      controller.adjustLife('seat-1', -1);

      controller.updatePlayerProfile(
        gamePlayerId: 'seat-1',
        profileId: 'profile-1',
      );

      expect(controller.game.players[0].playerId, 'profile-1');

      controller.undo();

      expect(controller.game.players[0].life, 40);
      expect(controller.game.players[0].playerId, 'profile-1');
    });
  });
}

