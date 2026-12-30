import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/presentation/controllers/game_session_controller.dart';
import 'package:my_life_counter/features/game/presentation/screens/game_preparation_panel.dart';
import 'package:my_life_counter/generated/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('preparation panel adapts to narrow portrait and landscape', (
    tester,
  ) async {
    final controller = GameSessionController();
    addTearDown(controller.dispose);

    controller.prepareNewGame(
      format: GameFormat.custom,
      playerCount: 6,
    );
    controller.updatePreparedConfiguration(
      startingLife: 25,
      minPlayers: 2,
      maxPlayers: 6,
      teamMode: true,
      sharedTeamLife: false,
    );

    final strings = await AppLocalizations.delegate.load(const Locale('it'));

    Future<void> pumpAt(Size size) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('it'),
          home: Scaffold(
            backgroundColor: const Color(0xFF080F18),
            body: GamePreparationPanel(
              game: controller.game,
              onStart: () {},
              onCancel: () {},
              onTeamChanged: (_, _) {},
              onManageProfile: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byTooltip(strings.decrease), findsOneWidget);
      expect(find.byTooltip(strings.increase), findsOneWidget);
      expect(find.byTooltip(strings.removePlayer), findsOneWidget);
      expect(find.byTooltip(strings.addPlayer), findsOneWidget);
      expect(find.text(strings.chooseCommanderImage(1)), findsNothing);
      expect(find.text(strings.changeCommanderImage(1)), findsNothing);
    }

    await pumpAt(const Size(320, 480));
    await pumpAt(const Size(480, 320));

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
