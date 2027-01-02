import 'package:material_ui/material_ui.dart';

import 'language_settings_dialog.dart';
import 'locale_controller.dart';
import '../generated/l10n/app_localizations.dart';
import '../features/game/presentation/screens/game_screen.dart';

class MyLifeCounterApp extends StatelessWidget {
  final AppLocaleController localeController;

  const MyLifeCounterApp({super.key, required this.localeController});

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF75D9F3);
    const deepInk = Color(0xFF080D17);
    const panel = Color(0xFF142235);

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
            surface: panel,
          ).copyWith(
            primary: accent,
            secondary: const Color(0xFFD8B16A),
            tertiary: const Color(0xFF75B98A),
            surface: panel,
          ),
          scaffoldBackgroundColor: deepInk,
          cardColor: panel,
          dividerColor: const Color(0xFF34465D),
          appBarTheme: const AppBarTheme(
            backgroundColor: deepInk,
            foregroundColor: Color(0xFFE8EEF7),
            surfaceTintColor: Colors.transparent,
          ),
          dialogTheme: const DialogThemeData(
            backgroundColor: Color(0xFF17283C),
            surfaceTintColor: Colors.transparent,
          ),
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
      ),
    );
  }
}
