// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'MyLifeCounter';

  @override
  String get undoLastAction => 'Letzte Aktion rückgängig';

  @override
  String get tableLayout => 'Tischanordnung';

  @override
  String get historyAndStatistics => 'Verlauf und Statistiken';

  @override
  String get playerProfiles => 'Spielerprofile';

  @override
  String get newGame => 'Neues Spiel';

  @override
  String get settings => 'Einstellungen';

  @override
  String get appLanguage => 'App-Sprache';

  @override
  String get systemDefault => 'Gerätesprache verwenden';

  @override
  String get cardCatalog => 'Kartenkatalog';

  @override
  String get catalogImportDescription =>
      'Lade alle Drucke und Sprachen von Scryfall für die Offline-Suche herunter.';

  @override
  String catalogImporting(int count) {
    return 'Importiere: $count Drucke...';
  }

  @override
  String catalogImportCompleted(int count) {
    return 'Import abgeschlossen: $count Drucke verarbeitet.';
  }

  @override
  String get catalogImportFailed => 'Import fehlgeschlagen';

  @override
  String get importCatalogButton => 'Katalog importieren / aktualisieren';

  @override
  String catalogLocalCount(int count) {
    return 'Lokaler Katalog: $count Drucke.';
  }

  @override
  String get catalogImageNote =>
      'Kartendaten von Scryfall. Bilder bleiben mit ihren ursprünglichen URLs verknüpft.';

  @override
  String get cardImages => 'Kartenbilder';

  @override
  String get searchCard => 'Karte suchen…';

  @override
  String get setCodeHint => 'Set-Code (z. B. mkm)';

  @override
  String get language => 'Sprache';

  @override
  String get allLanguages => 'Alle';

  @override
  String get applyFilters => 'Filter anwenden';

  @override
  String get noImagesFound => 'Keine Kartenbilder gefunden';

  @override
  String get loadMoreImages => 'Weitere Bilder laden';

  @override
  String get gamePreparation => 'Spielvorbereitung';

  @override
  String get preparationDescription =>
      'Überprüfe Format und Spieler. Das Spiel beginnt erst nach deiner Bestätigung.';

  @override
  String get formatLabel => 'Format';

  @override
  String get playersLabel => 'Spieler';

  @override
  String get startingLifeLabel => 'Startlebenspunkte';

  @override
  String get customizeCasual => 'Casual anpassen';

  @override
  String get customizeCustom => 'Custom anpassen';

  @override
  String get advancedConfiguration => 'Erweiterte Einstellungen';

  @override
  String get playerRange => 'Spieleranzahl';

  @override
  String get teamsLabel => 'Teams';

  @override
  String get enabled => 'Aktiviert';

  @override
  String get disabled => 'Deaktiviert';

  @override
  String get sharedLife => 'Geteilte Lebenspunkte';

  @override
  String commanderNumber(String player, int number) {
    return '$player — Commander $number';
  }

  @override
  String get commanderLabel => 'Commander';

  @override
  String get additionalRules => 'Zusätzliche Regeln';

  @override
  String get playerCount => 'Anzahl der Spieler';

  @override
  String get preparationEditHint =>
      'Du kannst die Spieleranzahl innerhalb der festgelegten Grenzen ändern und die Einstellungen vor dem Start anpassen.';

  @override
  String get teamMode => 'Teammodus';

  @override
  String chooseCommanderImage(int count) {
    return 'Commander-Bild $count auswählen';
  }

  @override
  String changeCommanderImage(int count) {
    return 'Commander-Bild $count ändern';
  }

  @override
  String get startGame => 'Spiel starten';

  @override
  String get cancelPreparation => 'Vorbereitung abbrechen';

  @override
  String get editProfile => 'Profil bearbeiten';

  @override
  String get linkProfile => 'Profil verknüpfen';

  @override
  String get newPlayerProfile => 'Neues Profil';

  @override
  String get editPlayerProfile => 'Profil bearbeiten';

  @override
  String get playerName => 'Spielername';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get deleteProfileQuestion => 'Profil löschen?';

  @override
  String deleteProfileConfirmation(String name) {
    return 'Möchtest du das Profil „$name“ löschen?';
  }

  @override
  String get delete => 'Löschen';

  @override
  String saveProfileError(String error) {
    return 'Profil konnte nicht gespeichert werden: $error';
  }

  @override
  String deleteProfileError(String error) {
    return 'Profil konnte nicht gelöscht werden: $error';
  }

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get noSavedProfiles => 'Noch keine Profile gespeichert.';

  @override
  String get createProfileToStart => 'Erstelle ein Profil, um loszulegen.';

  @override
  String get createdOn => 'Erstellt am';

  @override
  String get rename => 'Umbenennen';

  @override
  String get active => 'Aktiv';

  @override
  String teamNumber(int number) {
    return 'Team $number';
  }

  @override
  String get historyTab => 'Verlauf';

  @override
  String get statisticsTab => 'Statistiken';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get yourGames => 'DEINE SPIELE';

  @override
  String archivedGames(int count) {
    return '$count archivierte Spiele';
  }

  @override
  String get allFormats => 'Alle Formate';

  @override
  String get statusLabel => 'Status';

  @override
  String get allStatuses => 'Alle Status';

  @override
  String get completed => 'Abgeschlossen';

  @override
  String get abandoned => 'Abgebrochen';

  @override
  String get cancelled => 'Abgesagt';

  @override
  String get noGamesFound => 'Keine Spiele gefunden';

  @override
  String get changeFilters => 'Ändere die Filter oder beende ein neues Spiel.';

  @override
  String get overview => 'ÜBERSICHT';

  @override
  String get filterStats => 'Statistiken nach Format filtern';

  @override
  String get gamesPlayed => 'Gespielte Spiele';

  @override
  String get rankedProfiles => 'Profile in Rangliste';

  @override
  String get playerRanking => 'SPIELERRANGLISTE';

  @override
  String get statsUnavailable => 'Noch keine Statistiken verfügbar';

  @override
  String get associateProfiles =>
      'Verknüpfe Spielerprofile und beende einige Spiele.';

  @override
  String get teams2hg => '2HG-TEAMS';

  @override
  String get statsNote =>
      'Persönliche Statistiken umfassen nur Spiele, in denen der Spieler einem Profil zugeordnet war. 2HG-Spiele zählen als Teamergebnisse.';

  @override
  String get noStats => 'Keine Statistiken verfügbar.';

  @override
  String get close => 'Schließen';

  @override
  String get result => 'ERGEBNIS';

  @override
  String get participants => 'Teilnehmer';

  @override
  String get exits => 'ELIMINIERUNGEN UND RÜCKZÜGE';

  @override
  String get actionHistory => 'AKTIONSVERLAUF';

  @override
  String get teams => 'TEAMS';

  @override
  String get loadHistoryError => 'Verlauf konnte nicht geladen werden';

  @override
  String get resumePreparation => 'Vorbereitung fortsetzen';

  @override
  String get resumeGame => 'Spiel fortsetzen';

  @override
  String get dbInitError => 'Datenbank konnte nicht initialisiert werden';

  @override
  String get saveGameError =>
      'Spiel konnte nicht gespeichert werden. Die Daten sind möglicherweise nicht aktuell.';

  @override
  String get selectCommanderImages =>
      'Wähle vor dem Start für jeden Commander ein Bild aus.';

  @override
  String profileFor(String name) {
    return 'Profil von $name';
  }

  @override
  String get profileLabel => 'Profil';

  @override
  String get guest => 'Gast / Kein Profil';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get startingLife => 'Startlebenspunkte';

  @override
  String get minPlayers => 'Mindestanzahl Spieler';

  @override
  String get maxPlayers => 'Maximale Spieleranzahl';

  @override
  String get commanderPoisonRules => 'Commander- und Giftregeln';

  @override
  String get customRules => 'Eigene Regeln (eine pro Zeile)';

  @override
  String get saveConfig => 'Konfiguration speichern';

  @override
  String get cancelGameQuestion => 'Spiel abbrechen?';

  @override
  String get cancelGameHelp =>
      'Das Spiel wird als abgebrochen gespeichert. Danach kannst du ein Format für ein neues Spiel wählen.';

  @override
  String get continuePlaying => 'Weiterspielen';

  @override
  String get cancelGame => 'Spiel abbrechen';

  @override
  String get cancelGameTooltip => 'Spiel abbrechen';

  @override
  String get noPlayer => 'Kein Spieler';

  @override
  String get rotatePlayer => 'Spieler drehen';

  @override
  String get restoreOrientation => 'Ausrichtung zurücksetzen';

  @override
  String get playerMenu => 'Spielermenü';

  @override
  String get eliminated => 'ELIMINIERT';

  @override
  String get playerOut => 'Spieler ist aus dem Spiel ausgeschieden.';

  @override
  String get poisonCounters => 'Giftzähler';

  @override
  String teamTotal(String value) {
    return 'Teamgesamt: $value';
  }

  @override
  String total(String value) {
    return 'Gesamt: $value';
  }

  @override
  String get teamPoison => 'Teamgift';

  @override
  String get poison => 'Gift';

  @override
  String get commanderDamage => 'ERHALTENER COMMANDER-SCHADEN';

  @override
  String get noOpponentCommander => 'Kein gegnerischer Commander konfiguriert.';

  @override
  String get withdrawPlayer => 'Spieler zurückziehen';

  @override
  String get withdrawConfirm => 'Rückzug bestätigen?';

  @override
  String get decrease => 'Verringern';

  @override
  String get increase => 'Erhöhen';

  @override
  String get newGameHeading => 'NEUES SPIEL';

  @override
  String get continuePreparation => 'MIT VORBEREITUNG FORTFAHREN';

  @override
  String get tableLayoutHeading => 'TISCHANORDNUNG';

  @override
  String get oneColumn => 'Eine Spalte';

  @override
  String get twoColumns => 'Zwei Spalten';

  @override
  String get threeColumns => 'Drei Spalten';

  @override
  String get gameFinished => 'SPIEL BEENDET';

  @override
  String gameLoadProfilesError(String error) {
    return 'Profile konnten nicht geladen werden: $error';
  }

  @override
  String get loadProfilesError => 'Profile konnten nicht geladen werden';

  @override
  String get recoveryPreparationTitle => 'Vorbereitung unterbrochen';

  @override
  String get recoveryGameTitle => 'Spiel unterbrochen';

  @override
  String get recoveryPreparationMessage =>
      'Eine noch nicht abgeschlossene Spielvorbereitung wurde gefunden. Möchtest du dort weitermachen, wo du aufgehört hast?';

  @override
  String get recoveryGameMessage =>
      'Ein nicht beendetes Spiel wurde gefunden. Möchtest du es fortsetzen?';

  @override
  String get profileAssociationHelp =>
      'Verknüpfe ein gespeichertes Profil mit diesem Platz. Der historische Spielername bleibt unverändert.';

  @override
  String get noProfilesYet =>
      'Du hast noch keine Profile erstellt. Das kannst du auf der Seite Spielerprofile tun.';

  @override
  String profileUpdateError(String error) {
    return 'Profil konnte nicht aktualisiert werden: $error';
  }

  @override
  String get casualConfiguration => 'Casual-Konfiguration';

  @override
  String get customConfiguration => 'Benutzerdefinierte Konfiguration';

  @override
  String get invalidConfigValues =>
      'Ungültige Werte: Überprüfe Lebenspunkte, Spielerbereich und aktuelle Spieleranzahl.';

  @override
  String invalidConfiguration(String error) {
    return 'Ungültige Konfiguration: $error';
  }

  @override
  String get teamPoisonCounters => 'Giftzähler des Teams';

  @override
  String get teamCommanderDamageTooltip =>
      'Höchster Schaden eines einzelnen Commanders am Team';

  @override
  String get commanderDamageTooltip =>
      'Höchster Schaden durch einen einzelnen Commander';

  @override
  String withdrawPlayerMessage(String name) {
    return '$name scheidet aus dem Spiel aus.';
  }

  @override
  String get twoHeadedGiantCommanderDescription =>
      'Two-Headed Giant Commander: 4 Spieler, 2 Teams.';

  @override
  String get twoHeadedGiantDescription =>
      'Two-Headed Giant: 4 Spieler, 2 Teams.';

  @override
  String get casualFormat => 'Casual';

  @override
  String get customFormat => 'Benutzerdefiniert';

  @override
  String get preparing => 'In Vorbereitung';

  @override
  String get inProgress => 'Läuft';

  @override
  String get winnerLabel => 'Sieger';

  @override
  String playerRecord(int matches, int wins, int draws, int losses) {
    return '$matches Spiele · $wins S · $draws U · $losses N';
  }

  @override
  String lifePoints(int points) {
    return '$points Leben';
  }

  @override
  String teamPlacement(int position) {
    return 'Platz $position';
  }

  @override
  String playerCountLabel(int count) {
    return '$count Spieler';
  }

  @override
  String winsShort(int count) {
    return '$count S';
  }

  @override
  String matchesCount(int count) {
    return '$count Spiele';
  }

  @override
  String rankingRecord(int draws, int losses, String percent) {
    return '$draws Unentschieden · $losses Niederlagen · $percent% Siege';
  }

  @override
  String teamRecord(int matches, int draws, int losses) {
    return '$matches Spiele · $draws Unentschieden · $losses Niederlagen';
  }

  @override
  String commanderCount(int count) {
    return '$count Commander';
  }

  @override
  String actionLifeDescription(String player, String amount) {
    return '$player: $amount Leben';
  }

  @override
  String actionPoisonDescription(String player, String amount) {
    return '$player: $amount Gift';
  }

  @override
  String actionCommanderDamageDescription(String player, String amount) {
    return '$player: $amount Commander-Schaden';
  }

  @override
  String actionWithdrawalDescription(String player) {
    return '$player ist ausgeschieden';
  }

  @override
  String get playerEliminated => 'Ausgeschieden';

  @override
  String get playerWithdrawn => 'Zurückgetreten';

  @override
  String get teamEliminated => 'Team ausgeschieden';

  @override
  String get eliminationByLife => 'Lebenspunkte';

  @override
  String get eliminationByPoison => 'Giftmarken';

  @override
  String get eliminationByCommanderDamage => 'Commander-Schaden';

  @override
  String get eliminationByTeamLoss => 'Teamniederlage';

  @override
  String get unexpectedError =>
      'Ein Fehler ist aufgetreten. Bitte versuche es erneut.';

  @override
  String get commanderNotEnabledError =>
      'Commander ist für dieses Spielformat nicht aktiviert.';

  @override
  String get duplicateCommanderError =>
      'Dieselbe Commander-Karte kann nicht beiden Plätzen zugewiesen werden.';

  @override
  String get profileAlreadyAssignedError =>
      'Dieses Profil ist bereits einem anderen Spieler zugewiesen.';

  @override
  String get profileEditUnavailableError =>
      'Spielerprofile können nur während der Vorbereitung oder eines laufenden Spiels bearbeitet werden.';

  @override
  String get playerNotActiveError => 'Dieser Spieler ist nicht mehr aktiv.';

  @override
  String get playerAlreadyWithdrawnError =>
      'Dieser Spieler ist bereits ausgeschieden.';

  @override
  String get gameNotPreparingError =>
      'Das Spiel befindet sich nicht in der Vorbereitungsphase.';

  @override
  String get gameNotInProgressError =>
      'Es gibt kein laufendes Spiel, das abgebrochen werden kann.';

  @override
  String get cancelPreparationOnlyError =>
      'Nur eine Spielvorbereitung kann abgebrochen werden.';

  @override
  String get teamsRequireTwoError => 'Der Teammodus erfordert zwei Teams.';

  @override
  String get cannotRemoveLastTeamPlayerError =>
      'Ein Team darf nicht leer bleiben. Weise die Spieler neu zu, bevor du diesen entfernst.';

  @override
  String get teamAssignmentUnavailableError =>
      'Die Teamzuweisung ist nur in Casual- oder Custom-Spielen mit zwei aktiven Teams verfügbar.';

  @override
  String get playerNotInTeamError =>
      'Dieser Spieler ist keinem Team zugewiesen.';

  @override
  String get eachTeamNeedsPlayerError =>
      'Jedes Team muss mindestens einen Spieler haben.';

  @override
  String get gameCanOnlyConfigureBeforeStartError =>
      'Das Spiel kann nur vor dem Start konfiguriert werden.';

  @override
  String get customizationOnlyCasualCustomError =>
      'Diese Anpassung ist nur für Casual- und Custom-Spiele verfügbar.';

  @override
  String get recoveredSessionNotRestorableError =>
      'Die wiederhergestellte Sitzung kann nicht fortgesetzt werden.';

  @override
  String get advancedConfigurationOnlyError =>
      'Die erweiterte Konfiguration ist nur für Casual- und Custom-Spiele verfügbar.';

  @override
  String maxPlayersReachedError(int max) {
    return 'Die maximale Spielerzahl ($max) wurde erreicht.';
  }

  @override
  String minPlayersRequiredError(int min) {
    return 'Das Spiel muss mindestens $min Spieler haben.';
  }

  @override
  String playerCountRangeError(int min, int max) {
    return 'Die Spielerzahl muss zwischen $min und $max liegen.';
  }

  @override
  String get formatConfigurationLockedError =>
      'Die Konfiguration dieses Formats ist gesperrt.';

  @override
  String get currentPlayersExceedMaximumError =>
      'Die aktuelle Spielerzahl überschreitet das neue Maximum.';

  @override
  String get twoHeadedGiantConfigurationError =>
      'Two-Headed Giant erfordert vier Spieler in zwei Teams zu je zwei Spielern mit geteilten Lebenspunkten.';

  @override
  String get allPlayersNeedTeamError =>
      'Vor dem Start muss jeder Spieler einem Team zugewiesen sein.';

  @override
  String get commanderDamageUnavailableError =>
      'Commander-Schaden ist in diesem Spielformat nicht verfügbar.';

  @override
  String get duplicateProfileNameError =>
      'Ein Profil mit diesem Namen existiert bereits.';

  @override
  String get playerNameRequired => 'Gib einen Spielernamen ein.';

  @override
  String playerNumber(int number) {
    return 'Spieler $number';
  }

  @override
  String get languageEnglish => 'Englisch';

  @override
  String get languageItalian => 'Italienisch';

  @override
  String get languageSpanish => 'Spanisch';

  @override
  String get languageFrench => 'Französisch';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get languagePortuguese => 'Portugiesisch';

  @override
  String get addPlayer => 'Spieler hinzufügen';

  @override
  String get removePlayer => 'Spieler entfernen';

  @override
  String get dataTransfer => 'Datenübertragung';

  @override
  String get dataTransferDescription =>
      'Spieler und Spielverlauf als JSON-Datei exportieren oder einen früheren Export importieren.';

  @override
  String get exportData => 'Daten exportieren';

  @override
  String get importData => 'Daten importieren';

  @override
  String get replaceDataQuestion => 'Aktuelle Daten ersetzen?';

  @override
  String get replaceDataConfirmation =>
      'Beim Import werden alle aktuellen Spielerprofile und Spielsitzungen ersetzt. Dieser Vorgang kann nicht rückgängig gemacht werden.';

  @override
  String get dataImportCompleted => 'Daten erfolgreich importiert.';

  @override
  String get invalidBackupFile =>
      'Diese Datei ist kein gültiger MyLifeCounter-Export.';

  @override
  String get unsupportedBackupFile =>
      'Diese Exportversion wird nicht unterstützt.';

  @override
  String get dataTransferFailed =>
      'Die Datenübertragung konnte nicht abgeschlossen werden.';
}
