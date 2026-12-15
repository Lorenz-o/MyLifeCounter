import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/presentation/controllers/game_session_controller.dart';

void main() {
  group('GameSessionController undo', () {
    late GameSessionController controller;

    setUp(() {
      controller = GameSessionController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('registra le modifiche ai punti vita', () {
      final initialLife = controller.game.players.first.life;

      controller.adjustLife('seat-1', -1);

      expect(controller.game.players.first.life, initialLife - 1);
      expect(controller.actions, hasLength(1));
      expect(controller.canUndo, isTrue);
    });

    test('annulla l’ultima modifica ai punti vita', () {
      final initialLife = controller.game.players.first.life;

      controller.adjustLife('seat-1', -1);
      controller.adjustLife('seat-1', -10);

      expect(controller.game.players.first.life, initialLife - 11);

      expect(controller.undo(), isTrue);
      expect(controller.game.players.first.life, initialLife - 1);
      expect(controller.actions.last.isUndone, isTrue);
    });

    test('annulla il veleno', () {
      controller.adjustPoison('seat-1', 3);

      expect(controller.game.players.first.poisonCounters, 3);

      controller.undo();

      expect(controller.game.players.first.poisonCounters, 0);
    });

    test('annulla i danni Commander', () {
      controller.adjustCommanderDamage(
        playerId: 'seat-1',
        commanderId: 'commander-seat-2',
        amount: 5,
      );

      expect(
        controller
            .game
            .players
            .first
            .commanderDamageReceived['commander-seat-2'],
        5,
      );

      controller.undo();

      expect(
        controller
            .game
            .players
            .first
            .commanderDamageReceived['commander-seat-2'],
        isNull,
      );
    });

    test('annulla un ritiro', () {
      controller.withdraw('seat-1');

      expect(controller.game.players.first.isWithdrawn, isTrue);

      controller.undo();

      expect(controller.game.players.first.isWithdrawn, isFalse);
      expect(controller.game.exitEvents, isEmpty);
    });

    test('annulla anche una eliminazione che ha terminato la partita', () {
      controller.startNewGame(format: GameFormat.commander, playerCount: 2);

      controller.adjustLife('seat-1', -40);

      expect(controller.game.isCompleted, isTrue);

      controller.undo();

      expect(controller.game.isInProgress, isTrue);
      expect(controller.game.players.first.life, 40);
      expect(controller.game.exitEvents, isEmpty);
    });

    test('non consente Undo quando non ci sono azioni', () {
      expect(controller.canUndo, isFalse);
      expect(controller.undo(), isFalse);
    });

    test('una nuova partita azzera lo storico', () {
      controller.adjustLife('seat-1', -1);

      controller.startNewGame(format: GameFormat.standard, playerCount: 2);

      expect(controller.actions, isEmpty);
      expect(controller.canUndo, isFalse);
    });
  });
}
