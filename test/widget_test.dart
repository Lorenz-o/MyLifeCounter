import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('MyLifeCounter starts with four players at 40 life', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyLifeCounterApp());

    expect(find.text('MY LIFE COUNTER'), findsOneWidget);
    expect(find.text('GIOCATORE 1'), findsOneWidget);
    expect(find.text('GIOCATORE 2'), findsOneWidget);
    expect(find.text('GIOCATORE 3'), findsOneWidget);
    expect(find.text('GIOCATORE 4'), findsOneWidget);
    expect(find.text('40'), findsNWidgets(4));

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });
}
