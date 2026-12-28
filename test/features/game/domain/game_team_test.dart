import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/game_team.dart';

void main() {
  group('GameTeam', () {
    late GameTeam team;

    setUp(() {
      team = GameTeam(
        id: 'team-1',
        name: 'Team 1',
        playerIds: ['gp-1', 'gp-2'],
        startingLife: 30,
      );
    });

    test('creates a team with starting life', () {
      expect(team.id, 'team-1');
      expect(team.name, 'Team 1');
      expect(team.playerIds, ['gp-1', 'gp-2']);
      expect(team.startingLife, 30);
      expect(team.life, 30);
      expect(team.isEliminated, isFalse);
      expect(team.isActive, isTrue);
    });

    test('supports a custom current life total', () {
      final customTeam = GameTeam(
        id: 'team-2',
        name: 'Team 2',
        playerIds: ['gp-3', 'gp-4'],
        startingLife: 30,
        life: 18,
      );

      expect(customTeam.life, 18);
    });

    test('adjusts shared life', () {
      final updated = team.adjustLife(-5);

      expect(updated.life, 25);
      expect(team.life, 30);
    });

    test('eliminates team when life reaches zero', () {
      final updated = team.adjustLife(-30);

      expect(updated.life, 0);
      expect(updated.isEliminated, isTrue);
      expect(updated.isActive, isFalse);
    });

    test('allows life to become negative', () {
      final updated = team.adjustLife(-35);

      expect(updated.life, -5);
      expect(updated.isEliminated, isTrue);
    });

    test('allows restoring life after accidental elimination', () {
      final eliminated = team.adjustLife(-30);
      final restored = eliminated.adjustLife(5);

      expect(restored.life, 5);
      expect(restored.isEliminated, isFalse);
    });

    test('resets shared life to starting life', () {
      final updated = team.adjustLife(-12).resetLife();

      expect(updated.life, 30);
      expect(updated.isEliminated, isFalse);
    });

    test('identifies team members', () {
      expect(team.containsPlayer('gp-1'), isTrue);
      expect(team.containsPlayer('gp-2'), isTrue);
      expect(team.containsPlayer('gp-3'), isFalse);
      expect(team.playerCount, 2);
    });

    test('keeps player IDs immutable', () {
      final originalIds = ['gp-1', 'gp-2'];

      final immutableTeam = GameTeam(
        id: 'team-2',
        name: 'Team 2',
        playerIds: originalIds,
        startingLife: 30,
      );

      originalIds.add('gp-3');

      expect(immutableTeam.playerIds, ['gp-1', 'gp-2']);
    });

    test('rejects empty team ID', () {
      expect(
        () => GameTeam(
          id: ' ',
          name: 'Team',
          playerIds: ['gp-1'],
          startingLife: 30,
        ),
        throwsArgumentError,
      );
    });

    test('rejects empty team name', () {
      expect(
        () => GameTeam(
          id: 'team-1',
          name: ' ',
          playerIds: ['gp-1'],
          startingLife: 30,
        ),
        throwsArgumentError,
      );
    });

    test('rejects a team without players', () {
      expect(
        () => GameTeam(
          id: 'team-1',
          name: 'Team',
          playerIds: [],
          startingLife: 30,
        ),
        throwsArgumentError,
      );
    });

    test('rejects duplicate player IDs', () {
      expect(
        () => GameTeam(
          id: 'team-1',
          name: 'Team',
          playerIds: ['gp-1', 'gp-1'],
          startingLife: 30,
        ),
        throwsArgumentError,
      );
    });

    test('rejects empty player IDs', () {
      expect(
        () => GameTeam(
          id: 'team-1',
          name: 'Team',
          playerIds: ['gp-1', ' '],
          startingLife: 30,
        ),
        throwsArgumentError,
      );
    });

    test('rejects non-positive starting life', () {
      expect(
        () => GameTeam(
          id: 'team-1',
          name: 'Team',
          playerIds: ['gp-1', 'gp-2'],
          startingLife: 0,
        ),
        throwsArgumentError,
      );
    });

    test('copyWith preserves unchanged properties', () {
      final updated = team.copyWith(name: 'Blue Team');

      expect(updated.id, team.id);
      expect(updated.name, 'Blue Team');
      expect(updated.playerIds, team.playerIds);
      expect(updated.startingLife, team.startingLife);
      expect(updated.life, team.life);
    });
  });
}
