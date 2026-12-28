import 'package:material_ui/material_ui.dart';
import '../generated/l10n/app_localizations.dart';
import '../features/game/presentation/screens/game_screen.dart';

class MyLifeCounterApp extends StatelessWidget {
  const MyLifeCounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF63D8F5);

    return MaterialApp(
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
      home: const GameScreen(),
    );
  }
}
