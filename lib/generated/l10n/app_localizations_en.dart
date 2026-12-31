// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MyLifeCounter';

  @override
  String get undoLastAction => 'Undo last action';

  @override
  String get tableLayout => 'Table layout';

  @override
  String get historyAndStatistics => 'History and statistics';

  @override
  String get playerProfiles => 'Player profiles';

  @override
  String get newGame => 'New game';

  @override
  String get settings => 'Settings';

  @override
  String get appLanguage => 'App language';

  @override
  String get systemDefault => 'Use device language';

  @override
  String get cardCatalog => 'Card catalog';

  @override
  String get catalogImportDescription =>
      'Download all printings and languages from Scryfall for offline search.';

  @override
  String catalogImporting(int count) {
    return 'Importing: $count printings...';
  }

  @override
  String catalogImportCompleted(int count) {
    return 'Import complete: $count printings processed.';
  }

  @override
  String get catalogImportFailed => 'Import failed';

  @override
  String get importCatalogButton => 'Import / update catalog';

  @override
  String catalogLocalCount(int count) {
    return 'Local catalog: $count printings.';
  }

  @override
  String get catalogImageNote =>
      'Card data is provided by Scryfall. Images remain linked to their original URLs.';

  @override
  String get cardImages => 'Card images';

  @override
  String get searchCard => 'Search for a card…';

  @override
  String get setCodeHint => 'Set code (e.g. mkm)';

  @override
  String get language => 'Language';

  @override
  String get allLanguages => 'All';

  @override
  String get applyFilters => 'Apply filters';

  @override
  String get noImagesFound => 'No card images found';

  @override
  String get loadMoreImages => 'Load more images';

  @override
  String get gamePreparation => 'Game preparation';

  @override
  String get preparationDescription =>
      'Check the format and players. The game will start only after you confirm.';

  @override
  String get formatLabel => 'Format';

  @override
  String get playersLabel => 'Players';

  @override
  String get startingLifeLabel => 'Starting life';

  @override
  String get customizeCasual => 'Customize Casual';

  @override
  String get customizeCustom => 'Customize Custom';

  @override
  String get advancedConfiguration => 'Advanced settings';

  @override
  String get playerRange => 'Player range';

  @override
  String get teamsLabel => 'Teams';

  @override
  String get enabled => 'Enabled';

  @override
  String get disabled => 'Disabled';

  @override
  String get sharedLife => 'Shared life';

  @override
  String commanderNumber(String player, int number) {
    return '$player — Commander $number';
  }

  @override
  String get commanderLabel => 'Commander';

  @override
  String get additionalRules => 'Additional rules';

  @override
  String get playerCount => 'Number of players';

  @override
  String get preparationEditHint =>
      'You can change the number of players within the configured limits and customize settings before starting.';

  @override
  String get teamMode => 'Team mode';

  @override
  String chooseCommanderImage(int count) {
    return 'Choose Commander image $count';
  }

  @override
  String changeCommanderImage(int count) {
    return 'Change Commander image $count';
  }

  @override
  String get startGame => 'Start game';

  @override
  String get cancelPreparation => 'Cancel preparation';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get linkProfile => 'Link profile';

  @override
  String get newPlayerProfile => 'New profile';

  @override
  String get editPlayerProfile => 'Edit profile';

  @override
  String get playerName => 'Player name';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get deleteProfileQuestion => 'Delete profile?';

  @override
  String deleteProfileConfirmation(String name) {
    return 'Do you want to delete the profile “$name”?';
  }

  @override
  String get delete => 'Delete';

  @override
  String saveProfileError(String error) {
    return 'Unable to save profile: $error';
  }

  @override
  String deleteProfileError(String error) {
    return 'Unable to delete profile: $error';
  }

  @override
  String get retry => 'Retry';

  @override
  String get noSavedProfiles => 'No profiles saved yet.';

  @override
  String get createProfileToStart => 'Create a profile to get started.';

  @override
  String get createdOn => 'Created on';

  @override
  String get rename => 'Rename';

  @override
  String get active => 'Active';

  @override
  String teamNumber(int number) {
    return 'Team $number';
  }

  @override
  String get historyTab => 'History';

  @override
  String get statisticsTab => 'Statistics';

  @override
  String get refresh => 'Refresh';

  @override
  String get yourGames => 'YOUR GAMES';

  @override
  String archivedGames(int count) {
    return '$count archived games';
  }

  @override
  String get allFormats => 'All formats';

  @override
  String get statusLabel => 'Status';

  @override
  String get allStatuses => 'All statuses';

  @override
  String get completed => 'Completed';

  @override
  String get abandoned => 'Abandoned';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get noGamesFound => 'No games found';

  @override
  String get changeFilters => 'Try changing the filters or finish a new game.';

  @override
  String get overview => 'OVERVIEW';

  @override
  String get filterStats => 'Filter statistics by format';

  @override
  String get gamesPlayed => 'Games played';

  @override
  String get rankedProfiles => 'Ranked profiles';

  @override
  String get playerRanking => 'PLAYER RANKING';

  @override
  String get statsUnavailable => 'Statistics not available yet';

  @override
  String get associateProfiles =>
      'Link player profiles and finish a few games.';

  @override
  String get teams2hg => '2HG TEAMS';

  @override
  String get statsNote =>
      'Personal statistics include only games where the player was linked to a profile. 2HG games count as team results.';

  @override
  String get noStats => 'No statistics available.';

  @override
  String get close => 'Close';

  @override
  String get result => 'RESULT';

  @override
  String get participants => 'Participants';

  @override
  String get exits => 'ELIMINATIONS AND WITHDRAWS';

  @override
  String get actionHistory => 'ACTION HISTORY';

  @override
  String get teams => 'TEAMS';

  @override
  String get loadHistoryError => 'Unable to load history';

  @override
  String get resumePreparation => 'Continue setup';

  @override
  String get resumeGame => 'Resume game';

  @override
  String get dbInitError => 'Unable to initialize the database';

  @override
  String get saveGameError =>
      'Unable to save the game. Data may be out of date.';

  @override
  String get selectCommanderImages =>
      'Select an image for every Commander before starting.';

  @override
  String profileFor(String name) {
    return 'Profile for $name';
  }

  @override
  String get profileLabel => 'Profile';

  @override
  String get guest => 'Guest / No profile';

  @override
  String get confirm => 'Confirm';

  @override
  String get startingLife => 'Starting life';

  @override
  String get minPlayers => 'Minimum players';

  @override
  String get maxPlayers => 'Maximum players';

  @override
  String get commanderPoisonRules => 'Commander and poison rules';

  @override
  String get customRules => 'Custom rules (one per line)';

  @override
  String get saveConfig => 'Save configuration';

  @override
  String get cancelGameQuestion => 'Cancel the game?';

  @override
  String get cancelGameHelp =>
      'The game will be recorded as abandoned. You can then choose a format for a new game.';

  @override
  String get continuePlaying => 'Continue playing';

  @override
  String get cancelGame => 'Cancel game';

  @override
  String get cancelGameTooltip => 'Cancel game';

  @override
  String get noPlayer => 'No player';

  @override
  String get rotatePlayer => 'Rotate player';

  @override
  String get restoreOrientation => 'Restore orientation';

  @override
  String get playerMenu => 'Player menu';

  @override
  String get eliminated => 'ELIMINATED';

  @override
  String get playerOut => 'Player is out of the game.';

  @override
  String get poisonCounters => 'Poison counters';

  @override
  String teamTotal(String value) {
    return 'Team total: $value';
  }

  @override
  String total(String value) {
    return 'Total: $value';
  }

  @override
  String get teamPoison => 'Team poison';

  @override
  String get poison => 'Poison';

  @override
  String get commanderDamage => 'COMMANDER DAMAGE RECEIVED';

  @override
  String get noOpponentCommander => 'No opposing Commander configured.';

  @override
  String get withdrawPlayer => 'Withdraw player';

  @override
  String get withdrawConfirm => 'Confirm withdrawal?';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get newGameHeading => 'NEW GAME';

  @override
  String get continuePreparation => 'CONTINUE TO SETUP';

  @override
  String get tableLayoutHeading => 'TABLE LAYOUT';

  @override
  String get oneColumn => 'One column';

  @override
  String get twoColumns => 'Two columns';

  @override
  String get threeColumns => 'Three columns';

  @override
  String get gameFinished => 'GAME OVER';

  @override
  String gameLoadProfilesError(String error) {
    return 'Unable to load profiles: $error';
  }

  @override
  String get loadProfilesError => 'Unable to load profiles';

  @override
  String get recoveryPreparationTitle => 'Preparation interrupted';

  @override
  String get recoveryGameTitle => 'Game interrupted';

  @override
  String get recoveryPreparationMessage =>
      'An unfinished game setup was found. Would you like to continue where you left off?';

  @override
  String get recoveryGameMessage =>
      'An unfinished game was found. Would you like to resume it?';

  @override
  String get profileAssociationHelp =>
      'Link a saved profile to this seat. The game\'s historical player name will remain unchanged.';

  @override
  String get noProfilesYet =>
      'You haven\'t created any profiles yet. You can do this from the Player Profiles screen.';

  @override
  String profileUpdateError(String error) {
    return 'Unable to update profile: $error';
  }

  @override
  String get casualConfiguration => 'Casual configuration';

  @override
  String get customConfiguration => 'Custom configuration';

  @override
  String get invalidConfigValues =>
      'Invalid values: check life, player range and current player count.';

  @override
  String invalidConfiguration(String error) {
    return 'Invalid configuration: $error';
  }

  @override
  String get teamPoisonCounters => 'Team poison counters';

  @override
  String get teamCommanderDamageTooltip =>
      'Highest damage from a single Commander to the team';

  @override
  String get commanderDamageTooltip => 'Highest damage from a single Commander';

  @override
  String withdrawPlayerMessage(String name) {
    return '$name will leave the game.';
  }

  @override
  String get twoHeadedGiantCommanderDescription =>
      'Two-Headed Giant Commander: 4 players, 2 teams.';

  @override
  String get twoHeadedGiantDescription =>
      'Two-Headed Giant: 4 players, 2 teams.';

  @override
  String get casualFormat => 'Casual';

  @override
  String get customFormat => 'Custom';

  @override
  String get preparing => 'Preparing';

  @override
  String get inProgress => 'In progress';

  @override
  String get winnerLabel => 'Winner';

  @override
  String playerRecord(int matches, int wins, int draws, int losses) {
    return '$matches games · $wins W · $draws D · $losses L';
  }

  @override
  String lifePoints(int points) {
    return '$points life';
  }

  @override
  String teamPlacement(int position) {
    return '$position place';
  }

  @override
  String playerCountLabel(int count) {
    return '$count players';
  }

  @override
  String winsShort(int count) {
    return '$count W';
  }

  @override
  String matchesCount(int count) {
    return '$count games';
  }

  @override
  String rankingRecord(int draws, int losses, String percent) {
    return '$draws draws · $losses losses · $percent% wins';
  }

  @override
  String teamRecord(int matches, int draws, int losses) {
    return '$matches games · $draws draws · $losses losses';
  }

  @override
  String commanderCount(int count) {
    return '$count Commander';
  }

  @override
  String actionLifeDescription(String player, String amount) {
    return '$player: $amount life';
  }

  @override
  String actionPoisonDescription(String player, String amount) {
    return '$player: $amount poison';
  }

  @override
  String actionCommanderDamageDescription(String player, String amount) {
    return '$player: $amount Commander damage';
  }

  @override
  String actionWithdrawalDescription(String player) {
    return '$player withdrew';
  }

  @override
  String get playerEliminated => 'Eliminated';

  @override
  String get playerWithdrawn => 'Withdrew';

  @override
  String get teamEliminated => 'Team eliminated';

  @override
  String get eliminationByLife => 'Life total';

  @override
  String get eliminationByPoison => 'Poison counters';

  @override
  String get eliminationByCommanderDamage => 'Commander damage';

  @override
  String get eliminationByTeamLoss => 'Team loss';

  @override
  String get unexpectedError => 'Something went wrong. Please try again.';

  @override
  String get commanderNotEnabledError =>
      'Commander is not enabled for this game format.';

  @override
  String get duplicateCommanderError =>
      'The same Commander card cannot be assigned to both slots.';

  @override
  String get profileAlreadyAssignedError =>
      'This profile is already assigned to another player.';

  @override
  String get profileEditUnavailableError =>
      'Player profiles can only be edited during preparation or an ongoing game.';

  @override
  String get playerNotActiveError => 'This player is no longer active.';

  @override
  String get playerAlreadyWithdrawnError =>
      'This player has already withdrawn.';

  @override
  String get gameNotPreparingError => 'The game is not in preparation.';

  @override
  String get gameNotInProgressError =>
      'There is no game in progress to abandon.';

  @override
  String get cancelPreparationOnlyError =>
      'Only a game preparation can be cancelled.';

  @override
  String get teamsRequireTwoError => 'Team mode requires exactly two teams.';

  @override
  String get cannotRemoveLastTeamPlayerError =>
      'A team cannot be left empty. Reassign players before removing this one.';

  @override
  String get teamAssignmentUnavailableError =>
      'Team assignment is available only in Casual or Custom games with two active teams.';

  @override
  String get playerNotInTeamError => 'This player is not assigned to a team.';

  @override
  String get eachTeamNeedsPlayerError =>
      'Each team must have at least one player.';

  @override
  String get gameCanOnlyConfigureBeforeStartError =>
      'The game can only be configured before it starts.';

  @override
  String get customizationOnlyCasualCustomError =>
      'This customization is available only for Casual and Custom games.';

  @override
  String get recoveredSessionNotRestorableError =>
      'The recovered session cannot be restored.';

  @override
  String get advancedConfigurationOnlyError =>
      'Advanced configuration is available only for Casual and Custom games.';

  @override
  String maxPlayersReachedError(int max) {
    return 'The maximum number of players has been reached ($max).';
  }

  @override
  String minPlayersRequiredError(int min) {
    return 'The game must have at least $min players.';
  }

  @override
  String playerCountRangeError(int min, int max) {
    return 'The number of players must be between $min and $max.';
  }

  @override
  String get formatConfigurationLockedError =>
      'The configuration for this format is locked.';

  @override
  String get currentPlayersExceedMaximumError =>
      'The current number of players exceeds the new maximum.';

  @override
  String get twoHeadedGiantConfigurationError =>
      'Two-Headed Giant requires four players in two teams of two with shared team life.';

  @override
  String get allPlayersNeedTeamError =>
      'Every player must be assigned to a team before starting.';

  @override
  String get commanderDamageUnavailableError =>
      'Commander damage is not available in this game format.';

  @override
  String get duplicateProfileNameError =>
      'A profile with this name already exists.';

  @override
  String get playerNameRequired => 'Enter a player name.';

  @override
  String playerNumber(int number) {
    return 'Player $number';
  }

  @override
  String get languageEnglish => 'English';

  @override
  String get languageItalian => 'Italian';

  @override
  String get languageSpanish => 'Spanish';

  @override
  String get languageFrench => 'French';

  @override
  String get languageGerman => 'German';

  @override
  String get languagePortuguese => 'Portuguese';

  @override
  String get addPlayer => 'Add player';

  @override
  String get removePlayer => 'Remove player';

  @override
  String get dataTransfer => 'Data transfer';

  @override
  String get dataTransferDescription =>
      'Export your players and game history to a JSON file, or import a previous export.';

  @override
  String get exportData => 'Export data';

  @override
  String get importData => 'Import data';

  @override
  String get replaceDataQuestion => 'Replace current data?';

  @override
  String get replaceDataConfirmation =>
      'Importing this file will replace all current player profiles and game sessions. This cannot be undone.';

  @override
  String get dataImportCompleted => 'Data imported successfully.';

  @override
  String get invalidBackupFile =>
      'This file is not a valid MyLifeCounter export.';

  @override
  String get unsupportedBackupFile => 'This backup version is not supported.';

  @override
  String get dataTransferFailed => 'Unable to complete data transfer.';
}
