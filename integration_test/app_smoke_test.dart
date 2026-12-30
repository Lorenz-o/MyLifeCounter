import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:my_life_counter/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app starts and can launch a Commander game', (tester) async {
    await app.main();
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // The initial screen must finish database initialization and show the
    // preparation action rather than an initialization error or spinner.
    final startGame = find.byIcon(Icons.play_arrow_rounded);
    expect(startGame, findsOneWidget);

    await tester.tap(startGame);
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // Starting the prepared game replaces the preparation panel with the
    // active life-counter table.
    expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
    expect(find.text('40'), findsWidgets);
  });
}
