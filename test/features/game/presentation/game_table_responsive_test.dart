import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/generated/l10n/app_localizations.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/table_configuration.dart';
import 'package:my_life_counter/features/game/domain/game_team.dart';
import 'package:my_life_counter/features/game/presentation/screens/game_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Game createGame({
    required GameFormat format,
    required int playerCount,
    bool eliminateFirstPlayer = false,
  }) {
    var game = Game.create(
      id: 'responsive-game',
      format: format,
      createdAt: DateTime(2026, 12, 28, 10),
    );

    for (var index = 1; index <= playerCount; index++) {
      final playerId = 'player-$index';
      game = game.addPlayer(
        game.createPlayer(
          id: playerId,
          displayName: 'Player $index',
          teamId: format.isTwoHeadedGiant
              ? (index <= 2 ? 'team-1' : 'team-2')
              : null,
          commanderIds: game.configuration.commanderEnabled
              ? ['commander-$playerId']
              : const [],
        ),
      );
    }

    if (format.isTwoHeadedGiant) {
      game = game.addTeam(
        GameTeam(
          id: 'team-1',
          name: 'Team 1',
          playerIds: const ['player-1', 'player-2'],
          startingLife: game.configuration.startingLife,
        ),
      );
      game = game.addTeam(
        GameTeam(
          id: 'team-2',
          name: 'Team 2',
          playerIds: const ['player-3', 'player-4'],
          startingLife: game.configuration.startingLife,
        ),
      );
    }

    game = game.start(startedAt: DateTime(2026, 12, 28, 10, 1));

    if (eliminateFirstPlayer) {
      game = game.adjustPlayerLife('player-1', -game.configuration.startingLife);
    }

    return game;
  }

  Future<void> pumpTable(
    WidgetTester tester, {
    required Size size,
    required Game game,
    required void Function(String playerId, int amount) onLifeChanged,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: GamePlayerGrid(
            game: game,
            tableConfiguration: TableConfiguration(
              playerCount: game.players.length,
              layout: TableLayoutPreset.twoColumns,
            ),
            onLifeChanged: onLifeChanged,
            onOpenMenu: (_) {},
            onToggleRotation: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('active game table adapts to portrait and landscape', (
    tester,
  ) async {
    final game = createGame(
      format: GameFormat.commander,
      playerCount: 4,
    );

    for (final size in [
      const Size(320, 480),
      const Size(480, 320),
      const Size(600, 900),
    ]) {
      await pumpTable(
        tester,
        size: size,
        game: game,
        onLifeChanged: (_, _) {},
      );
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('life controls remain available for eliminated players', (
    tester,
  ) async {
    final game = createGame(
      format: GameFormat.commander,
      playerCount: 4,
      eliminateFirstPlayer: true,
    );
    final changes = <String>[];

    await pumpTable(
      tester,
      size: const Size(480, 800),
      game: game,
      onLifeChanged: (playerId, amount) {
        changes.add('$playerId:$amount');
      },
    );

    final eliminatedPanel = find.byKey(const ValueKey('player-1'));
    final eliminatedPlus = find.descendant(
      of: eliminatedPanel,
      matching: find.text('+'),
    );
    final eliminatedPlusText = tester.widget<Text>(eliminatedPlus);
    expect(eliminatedPlusText.style?.color, const Color(0xFF63D8F5));
    await tester.tap(eliminatedPlus);
    expect(changes, ['player-1:1']);

    final activePanel = find.byKey(const ValueKey('player-2'));
    await tester.tap(
      find.descendant(of: activePanel, matching: find.text('+')),
    );
    expect(changes, ['player-1:1', 'player-2:1']);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });


  testWidgets('Two-Headed Giant Commander shares life on both table sides', (
    tester,
  ) async {
    final game = createGame(
      format: GameFormat.twoHeadedGiantCommander,
      playerCount: 4,
    );

    for (final size in [
      const Size(320, 480),
      const Size(480, 320),
    ]) {
      await pumpTable(
        tester,
        size: size,
        game: game,
        onLifeChanged: (_, _) {},
      );
      expect(find.text('60'), findsNWidgets(4));
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });


  testWidgets('selected column preset changes the player grid', (tester) async {
    final game = createGame(format: GameFormat.commander, playerCount: 6);

    Future<void> pumpWithLayout(TableLayoutPreset layout) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(900, 900);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('it'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: GamePlayerGrid(
              game: game,
              tableConfiguration: TableConfiguration(
                playerCount: 6,
                layout: layout,
              ),
              onLifeChanged: (_, _) {},
              onOpenMenu: (_) {},
              onToggleRotation: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    await pumpWithLayout(TableLayoutPreset.oneColumn);
    final oneColumnFirst = tester.getTopLeft(
      find.byKey(const ValueKey('player-1')),
    );
    final oneColumnSecond = tester.getTopLeft(
      find.byKey(const ValueKey('player-2')),
    );
    expect(oneColumnSecond.dy, greaterThan(oneColumnFirst.dy));

    await pumpWithLayout(TableLayoutPreset.threeColumns);
    final threeColumnFirst = tester.getTopLeft(
      find.byKey(const ValueKey('player-1')),
    );
    final threeColumnThird = tester.getTopLeft(
      find.byKey(const ValueKey('player-3')),
    );
    expect(threeColumnThird.dx, greaterThan(threeColumnFirst.dx));
    expect(threeColumnThird.dy, closeTo(threeColumnFirst.dy, 1));

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('six-player table remains usable in landscape', (tester) async {
    final game = createGame(
      format: GameFormat.casual,
      playerCount: 6,
    );

    await pumpTable(
      tester,
      size: const Size(480, 320),
      game: game,
      onLifeChanged: (_, _) {},
    );

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
