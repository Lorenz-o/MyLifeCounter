import '../generated/l10n/app_localizations.dart';

/// Localizes the app-generated fallback names while preserving user-defined names.
String localizedPlayerName(String name, AppLocalizations strings) {
  final match = RegExp(r'^(?:Giocatore|Player) (\\d+)$').firstMatch(name);
  if (match == null) return name;
  return strings.playerNumber(int.parse(match.group(1)!));
}

String localizedTeamName(String name, AppLocalizations strings) {
  final match = RegExp(r'^(?:Squadra|Team) (\\d+)$').firstMatch(name);
  if (match == null) return name;
  return strings.teamNumber(int.parse(match.group(1)!));
}
