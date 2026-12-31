import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'MyLifeCounter'**
  String get appTitle;

  /// No description provided for @undoLastAction.
  ///
  /// In en, this message translates to:
  /// **'Undo last action'**
  String get undoLastAction;

  /// No description provided for @tableLayout.
  ///
  /// In en, this message translates to:
  /// **'Table layout'**
  String get tableLayout;

  /// No description provided for @historyAndStatistics.
  ///
  /// In en, this message translates to:
  /// **'History and statistics'**
  String get historyAndStatistics;

  /// No description provided for @playerProfiles.
  ///
  /// In en, this message translates to:
  /// **'Player profiles'**
  String get playerProfiles;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGame;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'Use device language'**
  String get systemDefault;

  /// No description provided for @cardCatalog.
  ///
  /// In en, this message translates to:
  /// **'Card catalog'**
  String get cardCatalog;

  /// No description provided for @catalogImportDescription.
  ///
  /// In en, this message translates to:
  /// **'Download all printings and languages from Scryfall for offline search.'**
  String get catalogImportDescription;

  /// No description provided for @catalogImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing: {count} printings...'**
  String catalogImporting(int count);

  /// No description provided for @catalogImportCompleted.
  ///
  /// In en, this message translates to:
  /// **'Import complete: {count} printings processed.'**
  String catalogImportCompleted(int count);

  /// No description provided for @catalogImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get catalogImportFailed;

  /// No description provided for @importCatalogButton.
  ///
  /// In en, this message translates to:
  /// **'Import / update catalog'**
  String get importCatalogButton;

  /// No description provided for @catalogLocalCount.
  ///
  /// In en, this message translates to:
  /// **'Local catalog: {count} printings.'**
  String catalogLocalCount(int count);

  /// No description provided for @catalogImageNote.
  ///
  /// In en, this message translates to:
  /// **'Card data is provided by Scryfall. Images remain linked to their original URLs.'**
  String get catalogImageNote;

  /// No description provided for @cardImages.
  ///
  /// In en, this message translates to:
  /// **'Card images'**
  String get cardImages;

  /// No description provided for @searchCard.
  ///
  /// In en, this message translates to:
  /// **'Search for a card…'**
  String get searchCard;

  /// No description provided for @setCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Set code (e.g. mkm)'**
  String get setCodeHint;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @allLanguages.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allLanguages;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get applyFilters;

  /// No description provided for @noImagesFound.
  ///
  /// In en, this message translates to:
  /// **'No card images found'**
  String get noImagesFound;

  /// No description provided for @loadMoreImages.
  ///
  /// In en, this message translates to:
  /// **'Load more images'**
  String get loadMoreImages;

  /// No description provided for @gamePreparation.
  ///
  /// In en, this message translates to:
  /// **'Game preparation'**
  String get gamePreparation;

  /// No description provided for @preparationDescription.
  ///
  /// In en, this message translates to:
  /// **'Check the format and players. The game will start only after you confirm.'**
  String get preparationDescription;

  /// No description provided for @formatLabel.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get formatLabel;

  /// No description provided for @playersLabel.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get playersLabel;

  /// No description provided for @startingLifeLabel.
  ///
  /// In en, this message translates to:
  /// **'Starting life'**
  String get startingLifeLabel;

  /// No description provided for @customizeCasual.
  ///
  /// In en, this message translates to:
  /// **'Customize Casual'**
  String get customizeCasual;

  /// No description provided for @customizeCustom.
  ///
  /// In en, this message translates to:
  /// **'Customize Custom'**
  String get customizeCustom;

  /// No description provided for @advancedConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Advanced settings'**
  String get advancedConfiguration;

  /// No description provided for @playerRange.
  ///
  /// In en, this message translates to:
  /// **'Player range'**
  String get playerRange;

  /// No description provided for @teamsLabel.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get teamsLabel;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @sharedLife.
  ///
  /// In en, this message translates to:
  /// **'Shared life'**
  String get sharedLife;

  /// No description provided for @commanderNumber.
  ///
  /// In en, this message translates to:
  /// **'{player} — Commander {number}'**
  String commanderNumber(String player, int number);

  /// No description provided for @commanderLabel.
  ///
  /// In en, this message translates to:
  /// **'Commander'**
  String get commanderLabel;

  /// No description provided for @additionalRules.
  ///
  /// In en, this message translates to:
  /// **'Additional rules'**
  String get additionalRules;

  /// No description provided for @playerCount.
  ///
  /// In en, this message translates to:
  /// **'Number of players'**
  String get playerCount;

  /// No description provided for @preparationEditHint.
  ///
  /// In en, this message translates to:
  /// **'You can change the number of players within the configured limits and customize settings before starting.'**
  String get preparationEditHint;

  /// No description provided for @teamMode.
  ///
  /// In en, this message translates to:
  /// **'Team mode'**
  String get teamMode;

  /// No description provided for @chooseCommanderImage.
  ///
  /// In en, this message translates to:
  /// **'Choose Commander image {count}'**
  String chooseCommanderImage(int count);

  /// No description provided for @changeCommanderImage.
  ///
  /// In en, this message translates to:
  /// **'Change Commander image {count}'**
  String changeCommanderImage(int count);

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get startGame;

  /// No description provided for @cancelPreparation.
  ///
  /// In en, this message translates to:
  /// **'Cancel preparation'**
  String get cancelPreparation;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @linkProfile.
  ///
  /// In en, this message translates to:
  /// **'Link profile'**
  String get linkProfile;

  /// No description provided for @newPlayerProfile.
  ///
  /// In en, this message translates to:
  /// **'New profile'**
  String get newPlayerProfile;

  /// No description provided for @editPlayerProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editPlayerProfile;

  /// No description provided for @playerName.
  ///
  /// In en, this message translates to:
  /// **'Player name'**
  String get playerName;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @deleteProfileQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete profile?'**
  String get deleteProfileQuestion;

  /// No description provided for @deleteProfileConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Do you want to delete the profile “{name}”?'**
  String deleteProfileConfirmation(String name);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @saveProfileError.
  ///
  /// In en, this message translates to:
  /// **'Unable to save profile: {error}'**
  String saveProfileError(String error);

  /// No description provided for @deleteProfileError.
  ///
  /// In en, this message translates to:
  /// **'Unable to delete profile: {error}'**
  String deleteProfileError(String error);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noSavedProfiles.
  ///
  /// In en, this message translates to:
  /// **'No profiles saved yet.'**
  String get noSavedProfiles;

  /// No description provided for @createProfileToStart.
  ///
  /// In en, this message translates to:
  /// **'Create a profile to get started.'**
  String get createProfileToStart;

  /// No description provided for @createdOn.
  ///
  /// In en, this message translates to:
  /// **'Created on'**
  String get createdOn;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @teamNumber.
  ///
  /// In en, this message translates to:
  /// **'Team {number}'**
  String teamNumber(int number);

  /// No description provided for @historyTab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTab;

  /// No description provided for @statisticsTab.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statisticsTab;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @yourGames.
  ///
  /// In en, this message translates to:
  /// **'YOUR GAMES'**
  String get yourGames;

  /// No description provided for @archivedGames.
  ///
  /// In en, this message translates to:
  /// **'{count} archived games'**
  String archivedGames(int count);

  /// No description provided for @allFormats.
  ///
  /// In en, this message translates to:
  /// **'All formats'**
  String get allFormats;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @allStatuses.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get allStatuses;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @abandoned.
  ///
  /// In en, this message translates to:
  /// **'Abandoned'**
  String get abandoned;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @noGamesFound.
  ///
  /// In en, this message translates to:
  /// **'No games found'**
  String get noGamesFound;

  /// No description provided for @changeFilters.
  ///
  /// In en, this message translates to:
  /// **'Try changing the filters or finish a new game.'**
  String get changeFilters;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'OVERVIEW'**
  String get overview;

  /// No description provided for @filterStats.
  ///
  /// In en, this message translates to:
  /// **'Filter statistics by format'**
  String get filterStats;

  /// No description provided for @gamesPlayed.
  ///
  /// In en, this message translates to:
  /// **'Games played'**
  String get gamesPlayed;

  /// No description provided for @rankedProfiles.
  ///
  /// In en, this message translates to:
  /// **'Ranked profiles'**
  String get rankedProfiles;

  /// No description provided for @playerRanking.
  ///
  /// In en, this message translates to:
  /// **'PLAYER RANKING'**
  String get playerRanking;

  /// No description provided for @statsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Statistics not available yet'**
  String get statsUnavailable;

  /// No description provided for @associateProfiles.
  ///
  /// In en, this message translates to:
  /// **'Link player profiles and finish a few games.'**
  String get associateProfiles;

  /// No description provided for @teams2hg.
  ///
  /// In en, this message translates to:
  /// **'2HG TEAMS'**
  String get teams2hg;

  /// No description provided for @statsNote.
  ///
  /// In en, this message translates to:
  /// **'Personal statistics include only games where the player was linked to a profile. 2HG games count as team results.'**
  String get statsNote;

  /// No description provided for @noStats.
  ///
  /// In en, this message translates to:
  /// **'No statistics available.'**
  String get noStats;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @result.
  ///
  /// In en, this message translates to:
  /// **'RESULT'**
  String get result;

  /// No description provided for @participants.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get participants;

  /// No description provided for @exits.
  ///
  /// In en, this message translates to:
  /// **'ELIMINATIONS AND WITHDRAWS'**
  String get exits;

  /// No description provided for @actionHistory.
  ///
  /// In en, this message translates to:
  /// **'ACTION HISTORY'**
  String get actionHistory;

  /// No description provided for @teams.
  ///
  /// In en, this message translates to:
  /// **'TEAMS'**
  String get teams;

  /// No description provided for @loadHistoryError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load history'**
  String get loadHistoryError;

  /// No description provided for @resumePreparation.
  ///
  /// In en, this message translates to:
  /// **'Continue setup'**
  String get resumePreparation;

  /// No description provided for @resumeGame.
  ///
  /// In en, this message translates to:
  /// **'Resume game'**
  String get resumeGame;

  /// No description provided for @dbInitError.
  ///
  /// In en, this message translates to:
  /// **'Unable to initialize the database'**
  String get dbInitError;

  /// No description provided for @saveGameError.
  ///
  /// In en, this message translates to:
  /// **'Unable to save the game. Data may be out of date.'**
  String get saveGameError;

  /// No description provided for @selectCommanderImages.
  ///
  /// In en, this message translates to:
  /// **'Select an image for every Commander before starting.'**
  String get selectCommanderImages;

  /// No description provided for @profileFor.
  ///
  /// In en, this message translates to:
  /// **'Profile for {name}'**
  String profileFor(String name);

  /// No description provided for @profileLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileLabel;

  /// No description provided for @guest.
  ///
  /// In en, this message translates to:
  /// **'Guest / No profile'**
  String get guest;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @startingLife.
  ///
  /// In en, this message translates to:
  /// **'Starting life'**
  String get startingLife;

  /// No description provided for @minPlayers.
  ///
  /// In en, this message translates to:
  /// **'Minimum players'**
  String get minPlayers;

  /// No description provided for @maxPlayers.
  ///
  /// In en, this message translates to:
  /// **'Maximum players'**
  String get maxPlayers;

  /// No description provided for @commanderPoisonRules.
  ///
  /// In en, this message translates to:
  /// **'Commander and poison rules'**
  String get commanderPoisonRules;

  /// No description provided for @customRules.
  ///
  /// In en, this message translates to:
  /// **'Custom rules (one per line)'**
  String get customRules;

  /// No description provided for @saveConfig.
  ///
  /// In en, this message translates to:
  /// **'Save configuration'**
  String get saveConfig;

  /// No description provided for @cancelGameQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel the game?'**
  String get cancelGameQuestion;

  /// No description provided for @cancelGameHelp.
  ///
  /// In en, this message translates to:
  /// **'The game will be recorded as abandoned. You can then choose a format for a new game.'**
  String get cancelGameHelp;

  /// No description provided for @continuePlaying.
  ///
  /// In en, this message translates to:
  /// **'Continue playing'**
  String get continuePlaying;

  /// No description provided for @cancelGame.
  ///
  /// In en, this message translates to:
  /// **'Cancel game'**
  String get cancelGame;

  /// No description provided for @cancelGameTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cancel game'**
  String get cancelGameTooltip;

  /// No description provided for @noPlayer.
  ///
  /// In en, this message translates to:
  /// **'No player'**
  String get noPlayer;

  /// No description provided for @rotatePlayer.
  ///
  /// In en, this message translates to:
  /// **'Rotate player'**
  String get rotatePlayer;

  /// No description provided for @restoreOrientation.
  ///
  /// In en, this message translates to:
  /// **'Restore orientation'**
  String get restoreOrientation;

  /// No description provided for @playerMenu.
  ///
  /// In en, this message translates to:
  /// **'Player menu'**
  String get playerMenu;

  /// No description provided for @eliminated.
  ///
  /// In en, this message translates to:
  /// **'ELIMINATED'**
  String get eliminated;

  /// No description provided for @playerOut.
  ///
  /// In en, this message translates to:
  /// **'Player is out of the game.'**
  String get playerOut;

  /// No description provided for @poisonCounters.
  ///
  /// In en, this message translates to:
  /// **'Poison counters'**
  String get poisonCounters;

  /// No description provided for @teamTotal.
  ///
  /// In en, this message translates to:
  /// **'Team total: {value}'**
  String teamTotal(String value);

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total: {value}'**
  String total(String value);

  /// No description provided for @teamPoison.
  ///
  /// In en, this message translates to:
  /// **'Team poison'**
  String get teamPoison;

  /// No description provided for @poison.
  ///
  /// In en, this message translates to:
  /// **'Poison'**
  String get poison;

  /// No description provided for @commanderDamage.
  ///
  /// In en, this message translates to:
  /// **'COMMANDER DAMAGE RECEIVED'**
  String get commanderDamage;

  /// No description provided for @noOpponentCommander.
  ///
  /// In en, this message translates to:
  /// **'No opposing Commander configured.'**
  String get noOpponentCommander;

  /// No description provided for @withdrawPlayer.
  ///
  /// In en, this message translates to:
  /// **'Withdraw player'**
  String get withdrawPlayer;

  /// No description provided for @withdrawConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm withdrawal?'**
  String get withdrawConfirm;

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increase;

  /// No description provided for @newGameHeading.
  ///
  /// In en, this message translates to:
  /// **'NEW GAME'**
  String get newGameHeading;

  /// No description provided for @continuePreparation.
  ///
  /// In en, this message translates to:
  /// **'CONTINUE TO SETUP'**
  String get continuePreparation;

  /// No description provided for @tableLayoutHeading.
  ///
  /// In en, this message translates to:
  /// **'TABLE LAYOUT'**
  String get tableLayoutHeading;

  /// No description provided for @oneColumn.
  ///
  /// In en, this message translates to:
  /// **'One column'**
  String get oneColumn;

  /// No description provided for @twoColumns.
  ///
  /// In en, this message translates to:
  /// **'Two columns'**
  String get twoColumns;

  /// No description provided for @threeColumns.
  ///
  /// In en, this message translates to:
  /// **'Three columns'**
  String get threeColumns;

  /// No description provided for @gameFinished.
  ///
  /// In en, this message translates to:
  /// **'GAME OVER'**
  String get gameFinished;

  /// No description provided for @gameLoadProfilesError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load profiles: {error}'**
  String gameLoadProfilesError(String error);

  /// No description provided for @loadProfilesError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load profiles'**
  String get loadProfilesError;

  /// No description provided for @recoveryPreparationTitle.
  ///
  /// In en, this message translates to:
  /// **'Preparation interrupted'**
  String get recoveryPreparationTitle;

  /// No description provided for @recoveryGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Game interrupted'**
  String get recoveryGameTitle;

  /// No description provided for @recoveryPreparationMessage.
  ///
  /// In en, this message translates to:
  /// **'An unfinished game setup was found. Would you like to continue where you left off?'**
  String get recoveryPreparationMessage;

  /// No description provided for @recoveryGameMessage.
  ///
  /// In en, this message translates to:
  /// **'An unfinished game was found. Would you like to resume it?'**
  String get recoveryGameMessage;

  /// No description provided for @profileAssociationHelp.
  ///
  /// In en, this message translates to:
  /// **'Link a saved profile to this seat. The game\'s historical player name will remain unchanged.'**
  String get profileAssociationHelp;

  /// No description provided for @noProfilesYet.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t created any profiles yet. You can do this from the Player Profiles screen.'**
  String get noProfilesYet;

  /// No description provided for @profileUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Unable to update profile: {error}'**
  String profileUpdateError(String error);

  /// No description provided for @casualConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Casual configuration'**
  String get casualConfiguration;

  /// No description provided for @customConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Custom configuration'**
  String get customConfiguration;

  /// No description provided for @invalidConfigValues.
  ///
  /// In en, this message translates to:
  /// **'Invalid values: check life, player range and current player count.'**
  String get invalidConfigValues;

  /// No description provided for @invalidConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Invalid configuration: {error}'**
  String invalidConfiguration(String error);

  /// No description provided for @teamPoisonCounters.
  ///
  /// In en, this message translates to:
  /// **'Team poison counters'**
  String get teamPoisonCounters;

  /// No description provided for @teamCommanderDamageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Highest damage from a single Commander to the team'**
  String get teamCommanderDamageTooltip;

  /// No description provided for @commanderDamageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Highest damage from a single Commander'**
  String get commanderDamageTooltip;

  /// No description provided for @withdrawPlayerMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} will leave the game.'**
  String withdrawPlayerMessage(String name);

  /// No description provided for @twoHeadedGiantCommanderDescription.
  ///
  /// In en, this message translates to:
  /// **'Two-Headed Giant Commander: 4 players, 2 teams.'**
  String get twoHeadedGiantCommanderDescription;

  /// No description provided for @twoHeadedGiantDescription.
  ///
  /// In en, this message translates to:
  /// **'Two-Headed Giant: 4 players, 2 teams.'**
  String get twoHeadedGiantDescription;

  /// No description provided for @casualFormat.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get casualFormat;

  /// No description provided for @customFormat.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customFormat;

  /// No description provided for @preparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get preparing;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inProgress;

  /// No description provided for @winnerLabel.
  ///
  /// In en, this message translates to:
  /// **'Winner'**
  String get winnerLabel;

  /// No description provided for @playerRecord.
  ///
  /// In en, this message translates to:
  /// **'{matches} games · {wins} W · {draws} D · {losses} L'**
  String playerRecord(int matches, int wins, int draws, int losses);

  /// No description provided for @lifePoints.
  ///
  /// In en, this message translates to:
  /// **'{points} life'**
  String lifePoints(int points);

  /// No description provided for @teamPlacement.
  ///
  /// In en, this message translates to:
  /// **'{position} place'**
  String teamPlacement(int position);

  /// No description provided for @playerCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} players'**
  String playerCountLabel(int count);

  /// No description provided for @winsShort.
  ///
  /// In en, this message translates to:
  /// **'{count} W'**
  String winsShort(int count);

  /// No description provided for @matchesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} games'**
  String matchesCount(int count);

  /// No description provided for @rankingRecord.
  ///
  /// In en, this message translates to:
  /// **'{draws} draws · {losses} losses · {percent}% wins'**
  String rankingRecord(int draws, int losses, String percent);

  /// No description provided for @teamRecord.
  ///
  /// In en, this message translates to:
  /// **'{matches} games · {draws} draws · {losses} losses'**
  String teamRecord(int matches, int draws, int losses);

  /// No description provided for @commanderCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Commander'**
  String commanderCount(int count);

  /// No description provided for @actionLifeDescription.
  ///
  /// In en, this message translates to:
  /// **'{player}: {amount} life'**
  String actionLifeDescription(String player, String amount);

  /// No description provided for @actionPoisonDescription.
  ///
  /// In en, this message translates to:
  /// **'{player}: {amount} poison'**
  String actionPoisonDescription(String player, String amount);

  /// No description provided for @actionCommanderDamageDescription.
  ///
  /// In en, this message translates to:
  /// **'{player}: {amount} Commander damage'**
  String actionCommanderDamageDescription(String player, String amount);

  /// No description provided for @actionWithdrawalDescription.
  ///
  /// In en, this message translates to:
  /// **'{player} withdrew'**
  String actionWithdrawalDescription(String player);

  /// No description provided for @playerEliminated.
  ///
  /// In en, this message translates to:
  /// **'Eliminated'**
  String get playerEliminated;

  /// No description provided for @playerWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrew'**
  String get playerWithdrawn;

  /// No description provided for @teamEliminated.
  ///
  /// In en, this message translates to:
  /// **'Team eliminated'**
  String get teamEliminated;

  /// No description provided for @eliminationByLife.
  ///
  /// In en, this message translates to:
  /// **'Life total'**
  String get eliminationByLife;

  /// No description provided for @eliminationByPoison.
  ///
  /// In en, this message translates to:
  /// **'Poison counters'**
  String get eliminationByPoison;

  /// No description provided for @eliminationByCommanderDamage.
  ///
  /// In en, this message translates to:
  /// **'Commander damage'**
  String get eliminationByCommanderDamage;

  /// No description provided for @eliminationByTeamLoss.
  ///
  /// In en, this message translates to:
  /// **'Team loss'**
  String get eliminationByTeamLoss;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get unexpectedError;

  /// No description provided for @commanderNotEnabledError.
  ///
  /// In en, this message translates to:
  /// **'Commander is not enabled for this game format.'**
  String get commanderNotEnabledError;

  /// No description provided for @duplicateCommanderError.
  ///
  /// In en, this message translates to:
  /// **'The same Commander card cannot be assigned to both slots.'**
  String get duplicateCommanderError;

  /// No description provided for @profileAlreadyAssignedError.
  ///
  /// In en, this message translates to:
  /// **'This profile is already assigned to another player.'**
  String get profileAlreadyAssignedError;

  /// No description provided for @profileEditUnavailableError.
  ///
  /// In en, this message translates to:
  /// **'Player profiles can only be edited during preparation or an ongoing game.'**
  String get profileEditUnavailableError;

  /// No description provided for @playerNotActiveError.
  ///
  /// In en, this message translates to:
  /// **'This player is no longer active.'**
  String get playerNotActiveError;

  /// No description provided for @playerAlreadyWithdrawnError.
  ///
  /// In en, this message translates to:
  /// **'This player has already withdrawn.'**
  String get playerAlreadyWithdrawnError;

  /// No description provided for @gameNotPreparingError.
  ///
  /// In en, this message translates to:
  /// **'The game is not in preparation.'**
  String get gameNotPreparingError;

  /// No description provided for @gameNotInProgressError.
  ///
  /// In en, this message translates to:
  /// **'There is no game in progress to abandon.'**
  String get gameNotInProgressError;

  /// No description provided for @cancelPreparationOnlyError.
  ///
  /// In en, this message translates to:
  /// **'Only a game preparation can be cancelled.'**
  String get cancelPreparationOnlyError;

  /// No description provided for @teamsRequireTwoError.
  ///
  /// In en, this message translates to:
  /// **'Team mode requires exactly two teams.'**
  String get teamsRequireTwoError;

  /// No description provided for @cannotRemoveLastTeamPlayerError.
  ///
  /// In en, this message translates to:
  /// **'A team cannot be left empty. Reassign players before removing this one.'**
  String get cannotRemoveLastTeamPlayerError;

  /// No description provided for @teamAssignmentUnavailableError.
  ///
  /// In en, this message translates to:
  /// **'Team assignment is available only in Casual or Custom games with two active teams.'**
  String get teamAssignmentUnavailableError;

  /// No description provided for @playerNotInTeamError.
  ///
  /// In en, this message translates to:
  /// **'This player is not assigned to a team.'**
  String get playerNotInTeamError;

  /// No description provided for @eachTeamNeedsPlayerError.
  ///
  /// In en, this message translates to:
  /// **'Each team must have at least one player.'**
  String get eachTeamNeedsPlayerError;

  /// No description provided for @gameCanOnlyConfigureBeforeStartError.
  ///
  /// In en, this message translates to:
  /// **'The game can only be configured before it starts.'**
  String get gameCanOnlyConfigureBeforeStartError;

  /// No description provided for @customizationOnlyCasualCustomError.
  ///
  /// In en, this message translates to:
  /// **'This customization is available only for Casual and Custom games.'**
  String get customizationOnlyCasualCustomError;

  /// No description provided for @recoveredSessionNotRestorableError.
  ///
  /// In en, this message translates to:
  /// **'The recovered session cannot be restored.'**
  String get recoveredSessionNotRestorableError;

  /// No description provided for @advancedConfigurationOnlyError.
  ///
  /// In en, this message translates to:
  /// **'Advanced configuration is available only for Casual and Custom games.'**
  String get advancedConfigurationOnlyError;

  /// No description provided for @maxPlayersReachedError.
  ///
  /// In en, this message translates to:
  /// **'The maximum number of players has been reached ({max}).'**
  String maxPlayersReachedError(int max);

  /// No description provided for @minPlayersRequiredError.
  ///
  /// In en, this message translates to:
  /// **'The game must have at least {min} players.'**
  String minPlayersRequiredError(int min);

  /// No description provided for @playerCountRangeError.
  ///
  /// In en, this message translates to:
  /// **'The number of players must be between {min} and {max}.'**
  String playerCountRangeError(int min, int max);

  /// No description provided for @formatConfigurationLockedError.
  ///
  /// In en, this message translates to:
  /// **'The configuration for this format is locked.'**
  String get formatConfigurationLockedError;

  /// No description provided for @currentPlayersExceedMaximumError.
  ///
  /// In en, this message translates to:
  /// **'The current number of players exceeds the new maximum.'**
  String get currentPlayersExceedMaximumError;

  /// No description provided for @twoHeadedGiantConfigurationError.
  ///
  /// In en, this message translates to:
  /// **'Two-Headed Giant requires four players in two teams of two with shared team life.'**
  String get twoHeadedGiantConfigurationError;

  /// No description provided for @allPlayersNeedTeamError.
  ///
  /// In en, this message translates to:
  /// **'Every player must be assigned to a team before starting.'**
  String get allPlayersNeedTeamError;

  /// No description provided for @commanderDamageUnavailableError.
  ///
  /// In en, this message translates to:
  /// **'Commander damage is not available in this game format.'**
  String get commanderDamageUnavailableError;

  /// No description provided for @duplicateProfileNameError.
  ///
  /// In en, this message translates to:
  /// **'A profile with this name already exists.'**
  String get duplicateProfileNameError;

  /// No description provided for @playerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a player name.'**
  String get playerNameRequired;

  /// No description provided for @playerNumber.
  ///
  /// In en, this message translates to:
  /// **'Player {number}'**
  String playerNumber(int number);

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageItalian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get languageItalian;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get languageSpanish;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get languageFrench;

  /// No description provided for @languageGerman.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get languageGerman;

  /// No description provided for @languagePortuguese.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get languagePortuguese;

  /// No description provided for @addPlayer.
  ///
  /// In en, this message translates to:
  /// **'Add player'**
  String get addPlayer;

  /// No description provided for @removePlayer.
  ///
  /// In en, this message translates to:
  /// **'Remove player'**
  String get removePlayer;

  /// No description provided for @dataTransfer.
  ///
  /// In en, this message translates to:
  /// **'Data transfer'**
  String get dataTransfer;

  /// No description provided for @dataTransferDescription.
  ///
  /// In en, this message translates to:
  /// **'Export your players and game history to a JSON file, or import a previous export.'**
  String get dataTransferDescription;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get exportData;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get importData;

  /// No description provided for @replaceDataQuestion.
  ///
  /// In en, this message translates to:
  /// **'Replace current data?'**
  String get replaceDataQuestion;

  /// No description provided for @replaceDataConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Importing this file will replace all current player profiles and game sessions. This cannot be undone.'**
  String get replaceDataConfirmation;

  /// No description provided for @dataImportCompleted.
  ///
  /// In en, this message translates to:
  /// **'Data imported successfully.'**
  String get dataImportCompleted;

  /// No description provided for @invalidBackupFile.
  ///
  /// In en, this message translates to:
  /// **'This file is not a valid MyLifeCounter export.'**
  String get invalidBackupFile;

  /// No description provided for @unsupportedBackupFile.
  ///
  /// In en, this message translates to:
  /// **'This backup version is not supported.'**
  String get unsupportedBackupFile;

  /// No description provided for @dataTransferFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to complete data transfer.'**
  String get dataTransferFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'pt',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
