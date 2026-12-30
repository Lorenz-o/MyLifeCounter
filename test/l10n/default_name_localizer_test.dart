import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/generated/l10n/app_localizations.dart';
import 'package:my_life_counter/l10n/default_name_localizer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generated player and team names follow the active locale', () async {
    final italian = await AppLocalizations.delegate.load(const Locale('it'));
    final german = await AppLocalizations.delegate.load(const Locale('de'));
    final english = await AppLocalizations.delegate.load(const Locale('en'));

    expect(localizedPlayerName('Giocatore 2', italian), 'Giocatore 2');
    expect(localizedPlayerName('Giocatore 2', german), 'Spieler 2');
    expect(localizedPlayerName('Giocatore 2', english), 'Player 2');
    expect(localizedTeamName('Squadra 1', german), 'Team 1');
    expect(localizedTeamName('Squadra 1', english), 'Team 1');
  });

  test('user-defined names are not changed', () async {
    final italian = await AppLocalizations.delegate.load(const Locale('it'));

    expect(localizedPlayerName('Lorenz', italian), 'Lorenz');
    expect(localizedTeamName('Team Rocket', italian), 'Team Rocket');
  });
}
