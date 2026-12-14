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
    });

    test('resets life to starting life', () {
      final updated = guest.adjustLife(-15).resetLife();

      expect(updated.life, 40);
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

    test('can clear commander and team', () {
      final player = GamePlayer(
        id: 'game-player-3',
        displayName: 'Giocatore 3',
        startingLife: 40,
        commanderId: 'card-1',
        teamId: 'team-1',
      );

      final updated = player.copyWith(
        clearCommanderId: true,
        clearTeamId: true,
      );

      expect(updated.commanderId, isNull);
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
