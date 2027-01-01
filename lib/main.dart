import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'app/my_life_counter_app.dart';
import 'app/locale_controller.dart';
import 'core/logging/app_logger.dart';

Future<void> main() async {
  runZonedGuarded(() async {
    // Binding, async initialization and runApp must share this exact zone.
    WidgetsFlutterBinding.ensureInitialized();

    try {
      await AppLogger.initialize();
    } catch (error, stack) {
      debugPrint('Could not initialize app logger: $error\\n$stack');
    }

    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      unawaited(
        AppLogger.error(
          'Flutter framework error: ${details.exceptionAsString()}',
          details.exception,
          details.stack ?? StackTrace.current,
        ),
      );
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(AppLogger.error('Uncaught platform error', error, stack));
      return true;
    };

    final localeController = await AppLocaleController.load();
    runApp(MyLifeCounterApp(localeController: localeController));
  }, (error, stack) {
    unawaited(AppLogger.error('Uncaught application zone error', error, stack));
  });
}
