import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/game_player.dart';

void main() {
  group('GamePlayer', () {
    late GamePlayer guest;

    setUp(() {
      guest = GamePlayer(
        id: 'game-player-1',
        displayName: 'Giocatore 1',
        startingLife: 40,
      );
    });

    test('creates a guest with starting life', () {
      expect(guest.id, 'game-player-1');
      expect(guest.displayName, 'Giocatore 1');
      expect(guest.life, 40);
      expect(guest.startingLife, 40);
      expect(guest.isGuest, isTrue);
      expect(guest.playerId, isNull);
      expect(guest.isEliminated, isFalse);
    });

    test('creates a player with custom current life', () {
      final player = GamePlayer(
        id: 'game-player-2',
        displayName: 'Giocatore 2',
        startingLife: 40,
        life: 25,
      );

      expect(player.life, 25);
      expect(player.startingLife, 40);
    });

    test('adjusts life without modifying the original', () {
      final updated = guest.adjustLife(-10);

      expect(updated.life, 30);
      expect(guest.life, 40);
      expect(updated.id, guest.id);
    });

    test('allows negative current life', () {
      final updated = guest.adjustLife(-50);

      expect(updated.life, -10);
      expect(updated.isEliminated, isTrue);
      expect(updated.resolvedEliminationReason, EliminationReason.life);
    });

    test('eliminates player at zero life', () {
      final updated = guest.adjustLife(-40);

      expect(updated.life, 0);
      expect(updated.isEliminated, isTrue);
      expect(updated.resolvedEliminationReason, EliminationReason.life);
    });

    test('resets life and counters', () {
      final updated = guest
          .adjustLife(-15)
          .addPoisonCounters(5)
          .addCommanderDamage(commanderId: 'commander-1', amount: 10)
          .resetLife();

      expect(updated.life, 40);
      expect(updated.poisonCounters, 0);
      expect(updated.commanderDamageReceived, isEmpty);
      expect(updated.isEliminated, isFalse);
      expect(guest.life, 40);
    });

    test('associates a registered profile', () {
      final updated = guest.associateProfile('player-1');

      expect(updated.playerId, 'player-1');
      expect(updated.isGuest, isFalse);
      expect(updated.displayName, guest.displayName);
    });

    test('removes an associated profile', () {
      final registered = guest.associateProfile('player-1');
      final updated = registered.removeProfile();

      expect(updated.playerId, isNull);
      expect(updated.isGuest, isTrue);
      expect(updated.displayName, guest.displayName);
    });

    test('updates display name without changing profile', () {
      final registered = guest.associateProfile('player-1');
      final updated = registered.copyWith(displayName: 'Lorenzo');

      expect(updated.displayName, 'Lorenzo');
      expect(updated.playerId, 'player-1');
    });

    test('supports two commanders', () {
      final player = GamePlayer(
        id: 'game-player-2',
        displayName: 'Giocatore 2',
        startingLife: 40,
        commanderIds: ['commander-1', 'commander-2'],
      );

      expect(player.commanderIds, ['commander-1', 'commander-2']);
    });

    test('rejects duplicate commander IDs', () {
      expect(
        () => GamePlayer(
          id: 'game-player-2',
          displayName: 'Giocatore 2',
          startingLife: 40,
          commanderIds: ['commander-1', 'commander-1'],
        ),
        throwsArgumentError,
      );
    });

    test('tracks commander damage separately', () {
      final updated = guest
          .addCommanderDamage(commanderId: 'commander-1', amount: 12)
          .addCommanderDamage(commanderId: 'commander-2', amount: 12);

      expect(updated.commanderDamageReceived['commander-1'], 12);
      expect(updated.commanderDamageReceived['commander-2'], 12);
      expect(updated.isEliminated, isFalse);
    });

    test('eliminates at 21 damage from a single commander', () {
      final updated = guest.addCommanderDamage(
        commanderId: 'commander-1',
        amount: 21,
      );

      expect(updated.isEliminated, isTrue);
      expect(
        updated.resolvedEliminationReason,
        EliminationReason.commanderDamage,
      );
    });

    test('does not combine damage from different commanders', () {
      final updated = guest
          .addCommanderDamage(commanderId: 'commander-1', amount: 15)
          .addCommanderDamage(commanderId: 'commander-2', amount: 15);

      expect(updated.isEliminated, isFalse);
    });

    test('does not eliminate at 20 commander damage', () {
      final updated = guest.addCommanderDamage(
        commanderId: 'commander-1',
        amount: 20,
      );

      expect(updated.isEliminated, isFalse);
    });

    test('eliminates at 10 poison counters', () {
      final updated = guest.addPoisonCounters(10);

      expect(updated.poisonCounters, 10);
      expect(updated.isEliminated, isTrue);
      expect(updated.resolvedEliminationReason, EliminationReason.poison);
    });

    test('does not eliminate at 9 poison counters', () {
      final updated = guest.addPoisonCounters(9);

      expect(updated.isEliminated, isFalse);
    });

    test('accumulates poison counters', () {
      final updated = guest.addPoisonCounters(4).addPoisonCounters(5);

      expect(updated.poisonCounters, 9);
      expect(updated.isEliminated, isFalse);
    });

    test('does not allow negative poison counters', () {
      expect(() => guest.addPoisonCounters(-1), throwsArgumentError);
    });

    test('does not allow negative commander damage', () {
      expect(
        () => guest.addCommanderDamage(commanderId: 'commander-1', amount: -1),
        throwsArgumentError,
      );
    });

    test('can clear team', () {
      final player = GamePlayer(
        id: 'game-player-3',
        displayName: 'Giocatore 3',
        startingLife: 40,
        teamId: 'team-1',
      );

      final updated = player.copyWith(clearTeamId: true);

      expect(updated.teamId, isNull);
    });

    test('rejects empty ID', () {
      expect(
        () => GamePlayer(id: ' ', displayName: 'Giocatore', startingLife: 40),
        throwsArgumentError,
      );
    });

    test('rejects empty display name', () {
      expect(
        () =>
            GamePlayer(id: 'game-player-1', displayName: ' ', startingLife: 40),
        throwsArgumentError,
      );
    });

    test('rejects negative starting life', () {
      expect(
        () => GamePlayer(
          id: 'game-player-1',
          displayName: 'Giocatore',
          startingLife: -1,
        ),
        throwsArgumentError,
      );
    });

    test('rejects empty profile ID', () {
      expect(() => guest.associateProfile(' '), throwsArgumentError);
    });
  });
}
