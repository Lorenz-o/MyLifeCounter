// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'MyLifeCounter';

  @override
  String get undoLastAction => 'Annuler la dernière action';

  @override
  String get tableLayout => 'Disposition de la table';

  @override
  String get historyAndStatistics => 'Historique et statistiques';

  @override
  String get playerProfiles => 'Profils des joueurs';

  @override
  String get newGame => 'Nouvelle partie';

  @override
  String get settings => 'Paramètres';

  @override
  String get appLanguage => 'Langue de l’application';

  @override
  String get systemDefault => 'Langue de l’appareil';

  @override
  String get cardCatalog => 'Catalogue de cartes';

  @override
  String get catalogImportDescription =>
      'Téléchargez toutes les éditions et langues de Scryfall pour une recherche hors ligne.';

  @override
  String catalogImporting(int count) {
    return 'Importation : $count éditions...';
  }

  @override
  String catalogImportCompleted(int count) {
    return 'Importation terminée : $count éditions traitées.';
  }

  @override
  String get catalogImportFailed => 'Échec de l’importation';

  @override
  String get importCatalogButton => 'Importer / mettre à jour le catalogue';

  @override
  String catalogLocalCount(int count) {
    return 'Catalogue local : $count éditions.';
  }

  @override
  String get catalogImageNote =>
      'Données des cartes fournies par Scryfall. Les images restent liées à leurs URL d’origine.';

  @override
  String get cardImages => 'Images des cartes';

  @override
  String get searchCard => 'Rechercher une carte…';

  @override
  String get setCodeHint => 'Code d’édition (ex. mkm)';

  @override
  String get language => 'Langue';

  @override
  String get allLanguages => 'Toutes';

  @override
  String get applyFilters => 'Appliquer les filtres';

  @override
  String get noImagesFound => 'Aucune image trouvée';

  @override
  String get loadMoreImages => 'Charger plus d’images';

  @override
  String get gamePreparation => 'Préparation de partie';

  @override
  String get preparationDescription =>
      'Vérifiez le format et les joueurs. La partie ne commencera qu’après confirmation.';

  @override
  String get formatLabel => 'Format';

  @override
  String get playersLabel => 'Joueurs';

  @override
  String get startingLifeLabel => 'Points de vie initiaux';

  @override
  String get customizeCasual => 'Personnaliser Casual';

  @override
  String get customizeCustom => 'Personnaliser Custom';

  @override
  String get advancedConfiguration => 'Paramètres avancés';

  @override
  String get playerRange => 'Limite de joueurs';

  @override
  String get teamsLabel => 'Équipes';

  @override
  String get enabled => 'Activées';

  @override
  String get disabled => 'Désactivées';

  @override
  String get sharedLife => 'Points de vie partagés';

  @override
  String commanderNumber(String player, int number) {
    return '$player — Commandant $number';
  }

  @override
  String get commanderLabel => 'Commander';

  @override
  String get additionalRules => 'Règles supplémentaires';

  @override
  String get playerCount => 'Nombre de joueurs';

  @override
  String get preparationEditHint =>
      'Vous pouvez modifier le nombre de joueurs dans les limites définies et personnaliser les paramètres avant de commencer.';

  @override
  String get teamMode => 'Mode équipe';

  @override
  String chooseCommanderImage(int count) {
    return 'Choisir l’image du Commander $count';
  }

  @override
  String changeCommanderImage(int count) {
    return 'Modifier l’image du Commander $count';
  }

  @override
  String get startGame => 'Démarrer la partie';

  @override
  String get cancelPreparation => 'Annuler la préparation';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get linkProfile => 'Associer un profil';

  @override
  String get newPlayerProfile => 'Nouveau profil';

  @override
  String get editPlayerProfile => 'Modifier le profil';

  @override
  String get playerName => 'Nom du joueur';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get deleteProfileQuestion => 'Supprimer le profil ?';

  @override
  String deleteProfileConfirmation(String name) {
    return 'Voulez-vous supprimer le profil « $name » ?';
  }

  @override
  String get delete => 'Supprimer';

  @override
  String saveProfileError(String error) {
    return 'Impossible d’enregistrer le profil : $error';
  }

  @override
  String deleteProfileError(String error) {
    return 'Impossible de supprimer le profil : $error';
  }

  @override
  String get retry => 'Réessayer';

  @override
  String get noSavedProfiles => 'Aucun profil enregistré pour le moment.';

  @override
  String get createProfileToStart => 'Créez un profil pour commencer.';

  @override
  String get createdOn => 'Créé le';

  @override
  String get rename => 'Renommer';

  @override
  String get active => 'Actif';

  @override
  String teamNumber(int number) {
    return 'Équipe $number';
  }

  @override
  String get historyTab => 'Historique';

  @override
  String get statisticsTab => 'Statistiques';

  @override
  String get refresh => 'Actualiser';

  @override
  String get yourGames => 'VOS PARTIES';

  @override
  String archivedGames(int count) {
    return '$count parties archivées';
  }

  @override
  String get allFormats => 'Tous les formats';

  @override
  String get statusLabel => 'Statut';

  @override
  String get allStatuses => 'Tous les statuts';

  @override
  String get completed => 'Terminées';

  @override
  String get abandoned => 'Abandonnées';

  @override
  String get cancelled => 'Annulées';

  @override
  String get noGamesFound => 'Aucune partie trouvée';

  @override
  String get changeFilters =>
      'Essayez de modifier les filtres ou terminez une nouvelle partie.';

  @override
  String get overview => 'APERÇU';

  @override
  String get filterStats => 'Filtrer les statistiques par format';

  @override
  String get gamesPlayed => 'Parties jouées';

  @override
  String get rankedProfiles => 'Profils classés';

  @override
  String get playerRanking => 'CLASSEMENT DES JOUEURS';

  @override
  String get statsUnavailable => 'Statistiques pas encore disponibles';

  @override
  String get associateProfiles =>
      'Associez les profils aux joueurs et terminez quelques parties.';

  @override
  String get teams2hg => 'ÉQUIPES 2HG';

  @override
  String get statsNote =>
      'Les statistiques personnelles incluent uniquement les parties où le joueur était associé à un profil. Les parties 2HG comptent comme résultats d’équipe.';

  @override
  String get noStats => 'Aucune statistique disponible.';

  @override
  String get close => 'Fermer';

  @override
  String get result => 'RÉSULTAT';

  @override
  String get participants => 'Participants';

  @override
  String get exits => 'ÉLIMINATIONS ET ABANDONS';

  @override
  String get actionHistory => 'HISTORIQUE DES ACTIONS';

  @override
  String get teams => 'ÉQUIPES';

  @override
  String get loadHistoryError => 'Impossible de charger l’historique';

  @override
  String get resumePreparation => 'Continuer la préparation';

  @override
  String get resumeGame => 'Reprendre la partie';

  @override
  String get dbInitError => 'Impossible d’initialiser la base de données';

  @override
  String get saveGameError =>
      'Impossible d’enregistrer la partie. Les données ne sont peut-être pas à jour.';

  @override
  String get selectCommanderImages =>
      'Sélectionnez l’image de chaque Commander avant de commencer.';

  @override
  String profileFor(String name) {
    return 'Profil de $name';
  }

  @override
  String get profileLabel => 'Profil';

  @override
  String get guest => 'Invité / Aucun profil';

  @override
  String get confirm => 'Confirmer';

  @override
  String get startingLife => 'Points de vie initiaux';

  @override
  String get minPlayers => 'Nombre minimum de joueurs';

  @override
  String get maxPlayers => 'Nombre maximum de joueurs';

  @override
  String get commanderPoisonRules => 'Règles Commander et poison';

  @override
  String get customRules => 'Règles personnalisées (une par ligne)';

  @override
  String get saveConfig => 'Enregistrer la configuration';

  @override
  String get cancelGameQuestion => 'Annuler la partie ?';

  @override
  String get cancelGameHelp =>
      'La partie sera enregistrée comme abandonnée. Vous pourrez ensuite choisir le format d’une nouvelle partie.';

  @override
  String get continuePlaying => 'Continuer à jouer';

  @override
  String get cancelGame => 'Annuler la partie';

  @override
  String get cancelGameTooltip => 'Annuler la partie';

  @override
  String get noPlayer => 'Aucun joueur';

  @override
  String get rotatePlayer => 'Faire pivoter le joueur';

  @override
  String get restoreOrientation => 'Rétablir l’orientation';

  @override
  String get playerMenu => 'Menu du joueur';

  @override
  String get eliminated => 'ÉLIMINÉ';

  @override
  String get playerOut => 'Le joueur est hors de la partie.';

  @override
  String get poisonCounters => 'Compteurs de poison';

  @override
  String teamTotal(String value) {
    return 'Total de l’équipe : $value';
  }

  @override
  String total(String value) {
    return 'Total : $value';
  }

  @override
  String get teamPoison => 'Poison de l’équipe';

  @override
  String get poison => 'Poison';

  @override
  String get commanderDamage => 'DÉGÂTS DE COMMANDER REÇUS';

  @override
  String get noOpponentCommander => 'Aucun Commander adverse configuré.';

  @override
  String get withdrawPlayer => 'Retirer le joueur';

  @override
  String get withdrawConfirm => 'Confirmer le retrait ?';

  @override
  String get decrease => 'Diminuer';

  @override
  String get increase => 'Augmenter';

  @override
  String get newGameHeading => 'NOUVELLE PARTIE';

  @override
  String get continuePreparation => 'CONTINUER LA PRÉPARATION';

  @override
  String get tableLayoutHeading => 'DISPOSITION DE LA TABLE';

  @override
  String get oneColumn => 'Une colonne';

  @override
  String get twoColumns => 'Deux colonnes';

  @override
  String get threeColumns => 'Trois colonnes';

  @override
  String get gameFinished => 'PARTIE TERMINÉE';

  @override
  String gameLoadProfilesError(String error) {
    return 'Impossible de charger les profils : $error';
  }

  @override
  String get loadProfilesError => 'Impossible de charger les profils';

  @override
  String get recoveryPreparationTitle => 'Préparation interrompue';

  @override
  String get recoveryGameTitle => 'Partie interrompue';

  @override
  String get recoveryPreparationMessage =>
      'Une préparation de partie inachevée a été trouvée. Voulez-vous reprendre là où vous en étiez ?';

  @override
  String get recoveryGameMessage =>
      'Une partie inachevée a été trouvée. Voulez-vous la reprendre ?';

  @override
  String get profileAssociationHelp =>
      'Associez un profil enregistré à cette place. Le nom historique du joueur dans la partie restera inchangé.';

  @override
  String get noProfilesYet =>
      'Vous n\'avez pas encore créé de profils. Vous pouvez le faire depuis l\'écran Profils des joueurs.';

  @override
  String profileUpdateError(String error) {
    return 'Impossible de mettre à jour le profil : $error';
  }

  @override
  String get casualConfiguration => 'Configuration Casual';

  @override
  String get customConfiguration => 'Configuration personnalisée';

  @override
  String get invalidConfigValues =>
      'Valeurs invalides : vérifiez les points de vie, la plage et le nombre actuel de joueurs.';

  @override
  String invalidConfiguration(String error) {
    return 'Configuration invalide : $error';
  }

  @override
  String get teamPoisonCounters => 'Compteurs de poison de l’équipe';

  @override
  String get teamCommanderDamageTooltip =>
      'Dégâts maximums infligés à l’équipe par un seul Commander';

  @override
  String get commanderDamageTooltip =>
      'Dégâts maximums infligés par un seul Commander';

  @override
  String withdrawPlayerMessage(String name) {
    return '$name va quitter la partie.';
  }

  @override
  String get twoHeadedGiantCommanderDescription =>
      'Two-Headed Giant Commander : 4 joueurs, 2 équipes.';

  @override
  String get twoHeadedGiantDescription =>
      'Two-Headed Giant : 4 joueurs, 2 équipes.';

  @override
  String get casualFormat => 'Casual';

  @override
  String get customFormat => 'Personnalisé';

  @override
  String get preparing => 'En préparation';

  @override
  String get inProgress => 'En cours';

  @override
  String get winnerLabel => 'Vainqueur';

  @override
  String playerRecord(int matches, int wins, int draws, int losses) {
    return '$matches parties · $wins V · $draws N · $losses D';
  }

  @override
  String lifePoints(int points) {
    return '$points PV';
  }

  @override
  String teamPlacement(int position) {
    return '${position}e place';
  }

  @override
  String playerCountLabel(int count) {
    return '$count joueurs';
  }

  @override
  String winsShort(int count) {
    return '$count V';
  }

  @override
  String matchesCount(int count) {
    return '$count parties';
  }

  @override
  String rankingRecord(int draws, int losses, String percent) {
    return '$draws nuls · $losses défaites · $percent% de victoires';
  }

  @override
  String teamRecord(int matches, int draws, int losses) {
    return '$matches parties · $draws nuls · $losses défaites';
  }

  @override
  String commanderCount(int count) {
    return '$count Commander';
  }

  @override
  String actionLifeDescription(String player, String amount) {
    return '$player : $amount points de vie';
  }

  @override
  String actionPoisonDescription(String player, String amount) {
    return '$player : $amount poison';
  }

  @override
  String actionCommanderDamageDescription(String player, String amount) {
    return '$player : $amount blessures de Commander';
  }

  @override
  String actionWithdrawalDescription(String player) {
    return '$player s’est retiré';
  }

  @override
  String get playerEliminated => 'Éliminé';

  @override
  String get playerWithdrawn => 'S’est retiré';

  @override
  String get teamEliminated => 'Équipe éliminée';

  @override
  String get eliminationByLife => 'Points de vie';

  @override
  String get eliminationByPoison => 'Marqueurs poison';

  @override
  String get eliminationByCommanderDamage => 'Blessures de Commander';

  @override
  String get eliminationByTeamLoss => 'Défaite de l’équipe';

  @override
  String get unexpectedError =>
      'Une erreur s’est produite. Veuillez réessayer.';

  @override
  String get commanderNotEnabledError =>
      'Commander n’est pas activé pour ce format de partie.';

  @override
  String get duplicateCommanderError =>
      'La même carte Commander ne peut pas être attribuée aux deux emplacements.';

  @override
  String get profileAlreadyAssignedError =>
      'Ce profil est déjà associé à un autre joueur.';

  @override
  String get profileEditUnavailableError =>
      'Les profils ne peuvent être modifiés que pendant la préparation ou une partie en cours.';

  @override
  String get playerNotActiveError => 'Ce joueur n’est plus actif.';

  @override
  String get playerAlreadyWithdrawnError => 'Ce joueur s’est déjà retiré.';

  @override
  String get gameNotPreparingError => 'La partie n’est pas en préparation.';

  @override
  String get gameNotInProgressError => 'Aucune partie en cours à abandonner.';

  @override
  String get cancelPreparationOnlyError =>
      'Seule une préparation de partie peut être annulée.';

  @override
  String get teamsRequireTwoError => 'Le mode équipe nécessite deux équipes.';

  @override
  String get cannotRemoveLastTeamPlayerError =>
      'Une équipe ne peut pas être vide. Réattribuez les joueurs avant d’en retirer un.';

  @override
  String get teamAssignmentUnavailableError =>
      'L’attribution des équipes est disponible uniquement en Casual ou Custom avec deux équipes actives.';

  @override
  String get playerNotInTeamError => 'Ce joueur n’est affecté à aucune équipe.';

  @override
  String get eachTeamNeedsPlayerError =>
      'Chaque équipe doit compter au moins un joueur.';

  @override
  String get gameCanOnlyConfigureBeforeStartError =>
      'La partie ne peut être configurée qu’avant son démarrage.';

  @override
  String get customizationOnlyCasualCustomError =>
      'Cette personnalisation est disponible uniquement pour les parties Casual et Custom.';

  @override
  String get recoveredSessionNotRestorableError =>
      'La session récupérée ne peut pas être restaurée.';

  @override
  String get advancedConfigurationOnlyError =>
      'La configuration avancée est disponible uniquement pour les parties Casual et Custom.';

  @override
  String maxPlayersReachedError(int max) {
    return 'Le nombre maximum de joueurs ($max) a été atteint.';
  }

  @override
  String minPlayersRequiredError(int min) {
    return 'La partie doit compter au moins $min joueurs.';
  }

  @override
  String playerCountRangeError(int min, int max) {
    return 'Le nombre de joueurs doit être compris entre $min et $max.';
  }

  @override
  String get formatConfigurationLockedError =>
      'La configuration de ce format est verrouillée.';

  @override
  String get currentPlayersExceedMaximumError =>
      'Le nombre actuel de joueurs dépasse le nouveau maximum.';

  @override
  String get twoHeadedGiantConfigurationError =>
      'Two-Headed Giant nécessite quatre joueurs répartis en deux équipes de deux avec des points de vie partagés.';

  @override
  String get allPlayersNeedTeamError =>
      'Chaque joueur doit être affecté à une équipe avant le démarrage.';

  @override
  String get commanderDamageUnavailableError =>
      'Les blessures de Commander ne sont pas disponibles dans ce format de partie.';

  @override
  String get duplicateProfileNameError =>
      'Un profil portant ce nom existe déjà.';

  @override
  String get playerNameRequired => 'Saisissez le nom du joueur.';

  @override
  String playerNumber(int number) {
    return 'Joueur $number';
  }

  @override
  String get languageEnglish => 'Anglais';

  @override
  String get languageItalian => 'Italien';

  @override
  String get languageSpanish => 'Espagnol';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageGerman => 'Allemand';

  @override
  String get languagePortuguese => 'Portugais';

  @override
  String get addPlayer => 'Ajouter un joueur';

  @override
  String get removePlayer => 'Retirer un joueur';

  @override
  String get dataTransfer => 'Transfert des données';

  @override
  String get dataTransferDescription =>
      'Exportez les joueurs et l’historique dans un fichier JSON ou importez une exportation précédente.';

  @override
  String get exportData => 'Exporter les données';

  @override
  String get importData => 'Importer les données';

  @override
  String get replaceDataQuestion => 'Remplacer les données actuelles ?';

  @override
  String get replaceDataConfirmation =>
      'L’importation remplacera tous les profils de joueurs et toutes les sessions actuels. Cette action est irréversible.';

  @override
  String get dataImportCompleted => 'Données importées avec succès.';

  @override
  String get invalidBackupFile =>
      'Ce fichier n’est pas une exportation MyLifeCounter valide.';

  @override
  String get unsupportedBackupFile =>
      'Cette version d’exportation n’est pas prise en charge.';

  @override
  String get dataTransferFailed =>
      'Impossible de terminer le transfert des données.';
}
