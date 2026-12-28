import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/table_configuration.dart';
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
          commanderIds: game.configuration.commanderEnabled
              ? ['commander-$playerId']
              : const [],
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

  testWidgets('life controls are disabled for eliminated players', (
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
    expect(eliminatedPlusText.style?.color, const Color(0xFF617789));
    await tester.tap(eliminatedPlus);
    expect(changes, isEmpty);

    final activePanel = find.byKey(const ValueKey('player-2'));
    await tester.tap(
      find.descendant(of: activePanel, matching: find.text('+')),
    );
    expect(changes, ['player-2:1']);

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
