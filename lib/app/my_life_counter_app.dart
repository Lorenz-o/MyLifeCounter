import 'package:material_ui/material_ui.dart';

import 'language_settings_dialog.dart';
import 'locale_controller.dart';
import '../core/database/app_database.dart';
import '../generated/l10n/app_localizations.dart';
import '../features/game/presentation/screens/game_screen.dart';

class MyLifeCounterApp extends StatelessWidget {
  final AppLocaleController localeController;

  const MyLifeCounterApp({super.key, required this.localeController});

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF63D8F5);

    return AnimatedBuilder(
      animation: localeController,
      builder: (context, _) => MaterialApp(
        locale: localeController.locale,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accent,
          brightness: Brightness.dark,
          surface: const Color(0xFF122235),
        ),
        scaffoldBackgroundColor: const Color(0xFF080F18),
      ),
      home: GameScreen(
        onOpenSettings: (settingsContext, database) => showDialog<void>(
          context: settingsContext,
          builder: (_) => LanguageSettingsDialog(
            localeController: localeController,
            database: database,
          ),
        ),
      ),
    ));
  }
}
