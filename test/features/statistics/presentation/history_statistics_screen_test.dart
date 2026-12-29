import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/generated/l10n/app_localizations.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:my_life_counter/features/game/data/game_session_repository.dart';
import 'package:my_life_counter/features/game/domain/game.dart';
import 'package:my_life_counter/features/game/domain/game_format.dart';
import 'package:my_life_counter/features/game/domain/table_configuration.dart';
import 'package:my_life_counter/features/statistics/presentation/screens/history_statistics_screen.dart';

void main() {
  late Directory tempDirectory;
  late AppDatabase database;
  late GameSessionRepository repository;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'history_statistics_screen_test_',
    );
    final path = '${tempDirectory.path}${Platform.pathSeparator}test.db';
    database = await AppDatabase.openForTesting(path);
    repository = GameSessionRepository(appDatabase: database);
  });

  tearDown(() async {
    await database.close();
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  Future<Game> createCompletedGame() async {
    final createdAt = DateTime(2026, 12, 1, 10);
    var game = Game.create(
      id: 'history-screen-game',
      format: GameFormat.commander,
      createdAt: createdAt,
    );
    game = game.addPlayer(
      game.createPlayer(
        id: 'seat-1',
        displayName: 'Alice',
        playerId: 'profile-alice',
      ),
    );
    game = game.addPlayer(
      game.createPlayer(
        id: 'seat-2',
        displayName: 'Bob',
        playerId: 'profile-bob',
      ),
    );
    game = game.start(
      startedAt: createdAt.add(const Duration(minutes: 1)),
    );
    return game.complete(
      placements: const {'seat-1': 1, 'seat-2': 2},
      finishedAt: createdAt.add(const Duration(minutes: 30)),
    );
  }

  Future<void> saveGame(Game game) {
    return repository.save(
      game: game,
      actions: const [],
      tableConfiguration: TableConfiguration(
        playerCount: game.players.length,
      ),
      undoEntries: const [],
    );
  }

  testWidgets('shows an empty state when no games are archived', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HistoryStatisticsScreen(repository: repository),
      ),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    expect(find.text('Storico e statistiche'), findsOneWidget);
    expect(find.text('Nessuna partita trovata'), findsOneWidget);

    await tester.tap(find.text('Statistiche'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('PANORAMICA'), findsOneWidget);
    expect(find.text('Statistiche non ancora disponibili'), findsOneWidget);
  });

  testWidgets('shows completed games and player statistics', (tester) async {
    await tester.runAsync(() async {
      await saveGame(await createCompletedGame());
    });

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HistoryStatisticsScreen(repository: repository),
      ),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    expect(find.text('Commander'), findsOneWidget);
    expect(find.textContaining('Vincitore: Alice'), findsOneWidget);

    await tester.tap(find.text('Commander'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('RISULTATO'), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);

    await tester.tap(find.text('Chiudi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Statistiche'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('CLASSIFICA GIOCATORI'), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('1 V'), findsOneWidget);
  });
}
