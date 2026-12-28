import 'package:material_ui/material_ui.dart';

import 'app/my_life_counter_app.dart';
import 'app/locale_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localeController = await AppLocaleController.load();
  runApp(MyLifeCounterApp(localeController: localeController));
}
