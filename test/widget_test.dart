import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_life_counter/app/my_life_counter_app.dart';

void main() {
  group('MyLifeCounter UI', () {
    testWidgets('starts with four Commander players', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MyLifeCounterApp());

      expect(find.text('MY LIFE COUNTER'), findsOneWidget);
      expect(find.text('GIOCATORE 1'), findsOneWidget);
      expect(find.text('GIOCATORE 2'), findsOneWidget);
      expect(find.text('GIOCATORE 3'), findsOneWidget);
      expect(find.text('GIOCATORE 4'), findsOneWidget);
      expect(find.text('40'), findsNWidgets(4));
    });

    testWidgets('tap increases life by one', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MyLifeCounterApp());

      await tester.tap(find.text('+').first);
      await tester.pump();

      expect(find.text('41'), findsOneWidget);
    });

    testWidgets('long press decreases life by ten', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MyLifeCounterApp());

      await tester.longPress(find.text('−').first);
      await tester.pump();

      expect(find.text('30'), findsOneWidget);
    });

    testWidgets('renders on a compact phone viewport', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MyLifeCounterApp());
      await tester.pumpAndSettle();

      expect(find.text('MY LIFE COUNTER'), findsOneWidget);
      expect(find.text('GIOCATORE 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
