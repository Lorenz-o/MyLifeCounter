import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/app/my_life_counter_app.dart';

void main() {
  testWidgets('MyLifeCounter starts successfully', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyLifeCounterApp());

    expect(find.text('MY LIFE COUNTER'), findsOneWidget);
  });
}
