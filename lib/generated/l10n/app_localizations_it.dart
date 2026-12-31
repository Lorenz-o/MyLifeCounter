// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'MyLifeCounter';

  @override
  String get undoLastAction => 'Annulla ultima azione';

  @override
  String get tableLayout => 'Disposizione tavolo';

  @override
  String get historyAndStatistics => 'Storico e statistiche';

  @override
  String get playerProfiles => 'Profili giocatore';

  @override
  String get newGame => 'Nuova partita';

  @override
  String get settings => 'Impostazioni';

  @override
  String get appLanguage => 'Lingua dell\'app';

  @override
  String get systemDefault => 'Lingua del dispositivo';

  @override
  String get cardCatalog => 'Catalogo carte';

  @override
  String get catalogImportDescription =>
      'Scarica tutte le stampe e le lingue da Scryfall per la ricerca offline.';

  @override
  String catalogImporting(int count) {
    return 'Importazione in corso: $count stampe...';
  }

  @override
  String catalogImportCompleted(int count) {
    return 'Importazione completata: $count stampe elaborate.';
  }

  @override
  String get catalogImportFailed => 'Importazione non riuscita';

  @override
  String get importCatalogButton => 'Importa / aggiorna catalogo';

  @override
  String catalogLocalCount(int count) {
    return 'Catalogo locale: $count stampe.';
  }

  @override
  String get catalogImageNote =>
      'Dati delle carte forniti da Scryfall. Le immagini restano collegate agli URL originali.';

  @override
  String get cardImages => 'Immagini carte';

  @override
  String get searchCard => 'Cerca una carta…';

  @override
  String get setCodeHint => 'Codice set (es. mkm)';

  @override
  String get language => 'Lingua';

  @override
  String get allLanguages => 'Tutte';

  @override
  String get applyFilters => 'Applica filtri';

  @override
  String get noImagesFound => 'Nessuna immagine trovata';

  @override
  String get loadMoreImages => 'Carica altre immagini';

  @override
  String get gamePreparation => 'Preparazione partita';

  @override
  String get preparationDescription =>
      'Controlla il formato e i giocatori. La partita inizierà solo quando darai conferma.';

  @override
  String get formatLabel => 'Formato';

  @override
  String get playersLabel => 'Giocatori';

  @override
  String get startingLifeLabel => 'Punti vita iniziali';

  @override
  String get customizeCasual => 'Personalizza Casual';

  @override
  String get customizeCustom => 'Personalizza Custom';

  @override
  String get advancedConfiguration => 'Configurazione avanzata';

  @override
  String get playerRange => 'Intervallo giocatori';

  @override
  String get teamsLabel => 'Squadre';

  @override
  String get enabled => 'Attive';

  @override
  String get disabled => 'Disattive';

  @override
  String get sharedLife => 'Punti vita condivisi';

  @override
  String commanderNumber(String player, int number) {
    return '$player — Comandante $number';
  }

  @override
  String get commanderLabel => 'Commander';

  @override
  String get additionalRules => 'Regole aggiuntive';

  @override
  String get playerCount => 'Numero giocatori';

  @override
  String get preparationEditHint =>
      'Puoi modificare il numero di giocatori entro i limiti configurati e personalizzare le impostazioni prima di iniziare.';

  @override
  String get teamMode => 'Modalità squadre';

  @override
  String chooseCommanderImage(int count) {
    return 'Scegli immagine Commander $count';
  }

  @override
  String changeCommanderImage(int count) {
    return 'Modifica immagine Commander $count';
  }

  @override
  String get startGame => 'Inizia partita';

  @override
  String get cancelPreparation => 'Annulla preparazione';

  @override
  String get editProfile => 'Modifica profilo';

  @override
  String get linkProfile => 'Associa profilo';

  @override
  String get newPlayerProfile => 'Nuovo profilo';

  @override
  String get editPlayerProfile => 'Modifica profilo';

  @override
  String get playerName => 'Nome giocatore';

  @override
  String get cancel => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String get deleteProfileQuestion => 'Eliminare il profilo?';

  @override
  String deleteProfileConfirmation(String name) {
    return 'Vuoi eliminare il profilo “$name”?';
  }

  @override
  String get delete => 'Elimina';

  @override
  String saveProfileError(String error) {
    return 'Impossibile salvare il profilo: $error';
  }

  @override
  String deleteProfileError(String error) {
    return 'Impossibile eliminare il profilo: $error';
  }

  @override
  String get retry => 'Riprova';

  @override
  String get noSavedProfiles => 'Non ci sono ancora profili salvati.';

  @override
  String get createProfileToStart => 'Crea un profilo per iniziare.';

  @override
  String get createdOn => 'Creato il';

  @override
  String get rename => 'Rinomina';

  @override
  String get active => 'Attivo';

  @override
  String teamNumber(int number) {
    return 'Squadra $number';
  }

  @override
  String get historyTab => 'Storico';

  @override
  String get statisticsTab => 'Statistiche';

  @override
  String get refresh => 'Aggiorna';

  @override
  String get yourGames => 'LE TUE PARTITE';

  @override
  String archivedGames(int count) {
    return '$count partite archiviate';
  }

  @override
  String get allFormats => 'Tutti i formati';

  @override
  String get statusLabel => 'Stato';

  @override
  String get allStatuses => 'Tutti gli stati';

  @override
  String get completed => 'Completate';

  @override
  String get abandoned => 'Abbandonate';

  @override
  String get cancelled => 'Annullate';

  @override
  String get noGamesFound => 'Nessuna partita trovata';

  @override
  String get changeFilters =>
      'Prova a cambiare i filtri o completa una nuova partita.';

  @override
  String get overview => 'PANORAMICA';

  @override
  String get filterStats => 'Filtra statistiche per formato';

  @override
  String get gamesPlayed => 'Partite giocate';

  @override
  String get rankedProfiles => 'Profili in classifica';

  @override
  String get playerRanking => 'CLASSIFICA GIOCATORI';

  @override
  String get statsUnavailable => 'Statistiche non ancora disponibili';

  @override
  String get associateProfiles =>
      'Associa i profili ai giocatori e completa alcune partite.';

  @override
  String get teams2hg => 'SQUADRE 2HG';

  @override
  String get statsNote =>
      'Le statistiche personali includono solo le partite in cui il giocatore era associato a un profilo. Le partite 2HG sono conteggiate come risultati di squadra.';

  @override
  String get noStats => 'Nessuna statistica disponibile.';

  @override
  String get close => 'Chiudi';

  @override
  String get result => 'RISULTATO';

  @override
  String get participants => 'Partecipanti';

  @override
  String get exits => 'ELIMINAZIONI E RITIRI';

  @override
  String get actionHistory => 'CRONOLOGIA AZIONI';

  @override
  String get teams => 'SQUADRE';

  @override
  String get loadHistoryError => 'Impossibile caricare lo storico';

  @override
  String get resumePreparation => 'Continua preparazione';

  @override
  String get resumeGame => 'Riprendi partita';

  @override
  String get dbInitError => 'Impossibile inizializzare il database';

  @override
  String get saveGameError =>
      'Impossibile salvare la partita. I dati potrebbero non essere aggiornati.';

  @override
  String get selectCommanderImages =>
      'Seleziona l’immagine di tutti i Commander prima di iniziare.';

  @override
  String profileFor(String name) {
    return 'Profilo di $name';
  }

  @override
  String get profileLabel => 'Profilo';

  @override
  String get guest => 'Ospite / Nessun profilo';

  @override
  String get confirm => 'Conferma';

  @override
  String get startingLife => 'Punti vita iniziali';

  @override
  String get minPlayers => 'Min giocatori';

  @override
  String get maxPlayers => 'Max giocatori';

  @override
  String get commanderPoisonRules => 'Regole Commander e veleno';

  @override
  String get customRules => 'Regole personalizzate (una per riga)';

  @override
  String get saveConfig => 'Salva configurazione';

  @override
  String get cancelGameQuestion => 'Annullare la partita?';

  @override
  String get cancelGameHelp =>
      'La partita verrà registrata come abbandonata. Potrai poi scegliere il formato per una nuova partita.';

  @override
  String get continuePlaying => 'Continua a giocare';

  @override
  String get cancelGame => 'Annulla partita';

  @override
  String get cancelGameTooltip => 'Annulla partita';

  @override
  String get noPlayer => 'Nessun giocatore';

  @override
  String get rotatePlayer => 'Ruota giocatore';

  @override
  String get restoreOrientation => 'Ripristina orientamento';

  @override
  String get playerMenu => 'Menu giocatore';

  @override
  String get eliminated => 'ELIMINATO';

  @override
  String get playerOut => 'Giocatore fuori dalla partita.';

  @override
  String get poisonCounters => 'Contatori veleno';

  @override
  String teamTotal(String value) {
    return 'Totale squadra: $value';
  }

  @override
  String total(String value) {
    return 'Totale: $value';
  }

  @override
  String get teamPoison => 'Veleno squadra';

  @override
  String get poison => 'Veleno';

  @override
  String get commanderDamage => 'DANNI COMMANDER RICEVUTI';

  @override
  String get noOpponentCommander => 'Nessun comandante avversario configurato.';

  @override
  String get withdrawPlayer => 'Ritira giocatore';

  @override
  String get withdrawConfirm => 'Confermi il ritiro?';

  @override
  String get decrease => 'Diminuisci';

  @override
  String get increase => 'Aumenta';

  @override
  String get newGameHeading => 'NUOVA PARTITA';

  @override
  String get continuePreparation => 'CONTINUA ALLA PREPARAZIONE';

  @override
  String get tableLayoutHeading => 'DISPOSIZIONE DEL TAVOLO';

  @override
  String get oneColumn => 'Una colonna';

  @override
  String get twoColumns => 'Due colonne';

  @override
  String get threeColumns => 'Tre colonne';

  @override
  String get gameFinished => 'PARTITA TERMINATA';

  @override
  String gameLoadProfilesError(String error) {
    return 'Impossibile caricare i profili: $error';
  }

  @override
  String get loadProfilesError => 'Impossibile caricare i profili';

  @override
  String get recoveryPreparationTitle => 'Preparazione interrotta';

  @override
  String get recoveryGameTitle => 'Partita interrotta';

  @override
  String get recoveryPreparationMessage =>
      'È stata trovata una partita ancora in preparazione. Vuoi continuare da dove eri rimasto?';

  @override
  String get recoveryGameMessage =>
      'È stata trovata una partita non terminata. Vuoi riprenderla?';

  @override
  String get profileAssociationHelp =>
      'Associa un profilo salvato a questo posto. Il nome storico della partita resterà invariato.';

  @override
  String get noProfilesYet =>
      'Non hai ancora creato profili. Puoi farlo dalla schermata Profili giocatore.';

  @override
  String profileUpdateError(String error) {
    return 'Impossibile aggiornare il profilo: $error';
  }

  @override
  String get casualConfiguration => 'Configurazione Casual';

  @override
  String get customConfiguration => 'Configurazione personalizzata';

  @override
  String get invalidConfigValues =>
      'Valori non validi: verifica punti vita, intervallo e numero di giocatori presenti.';

  @override
  String invalidConfiguration(String error) {
    return 'Configurazione non valida: $error';
  }

  @override
  String get teamPoisonCounters => 'Contatori veleno della squadra';

  @override
  String get teamCommanderDamageTooltip =>
      'Massimo danno da un singolo Commander alla squadra';

  @override
  String get commanderDamageTooltip => 'Massimo danno da un singolo Commander';

  @override
  String withdrawPlayerMessage(String name) {
    return '$name uscirà dalla partita.';
  }

  @override
  String get twoHeadedGiantCommanderDescription =>
      'Two-Headed Giant Commander: 4 giocatori, 2 squadre.';

  @override
  String get twoHeadedGiantDescription =>
      'Two-Headed Giant: 4 giocatori, 2 squadre.';

  @override
  String get casualFormat => 'Casual';

  @override
  String get customFormat => 'Personalizzato';

  @override
  String get preparing => 'In preparazione';

  @override
  String get inProgress => 'In corso';

  @override
  String get winnerLabel => 'Vincitore';

  @override
  String playerRecord(int matches, int wins, int draws, int losses) {
    return '$matches partite · $wins V · $draws P · $losses S';
  }

  @override
  String lifePoints(int points) {
    return '$points PV';
  }

  @override
  String teamPlacement(int position) {
    return '$position° posto';
  }

  @override
  String playerCountLabel(int count) {
    return '$count giocatori';
  }

  @override
  String winsShort(int count) {
    return '$count V';
  }

  @override
  String matchesCount(int count) {
    return '$count partite';
  }

  @override
  String rankingRecord(int draws, int losses, String percent) {
    return '$draws pareggi · $losses sconfitte · $percent% vittorie';
  }

  @override
  String teamRecord(int matches, int draws, int losses) {
    return '$matches partite · $draws pareggi · $losses sconfitte';
  }

  @override
  String commanderCount(int count) {
    return '$count Commander';
  }

  @override
  String actionLifeDescription(String player, String amount) {
    return '$player: $amount punti vita';
  }

  @override
  String actionPoisonDescription(String player, String amount) {
    return '$player: $amount veleno';
  }

  @override
  String actionCommanderDamageDescription(String player, String amount) {
    return '$player: $amount danni Commander';
  }

  @override
  String actionWithdrawalDescription(String player) {
    return '$player si è ritirato';
  }

  @override
  String get playerEliminated => 'Eliminato';

  @override
  String get playerWithdrawn => 'Ritirato';

  @override
  String get teamEliminated => 'Squadra eliminata';

  @override
  String get eliminationByLife => 'Punti vita';

  @override
  String get eliminationByPoison => 'Contatori veleno';

  @override
  String get eliminationByCommanderDamage => 'Danni Commander';

  @override
  String get eliminationByTeamLoss => 'Sconfitta della squadra';

  @override
  String get unexpectedError => 'Si è verificato un problema. Riprova.';

  @override
  String get commanderNotEnabledError =>
      'Il formato di questa partita non supporta Commander.';

  @override
  String get duplicateCommanderError =>
      'La stessa carta Commander non può essere assegnata a entrambi gli slot.';

  @override
  String get profileAlreadyAssignedError =>
      'Questo profilo è già associato a un altro giocatore.';

  @override
  String get profileEditUnavailableError =>
      'I profili possono essere modificati solo durante la preparazione o una partita in corso.';

  @override
  String get playerNotActiveError => 'Questo giocatore non è più attivo.';

  @override
  String get playerAlreadyWithdrawnError =>
      'Questo giocatore si è già ritirato.';

  @override
  String get gameNotPreparingError => 'La partita non è in preparazione.';

  @override
  String get gameNotInProgressError =>
      'Non c’è una partita in corso da annullare.';

  @override
  String get cancelPreparationOnlyError =>
      'È possibile annullare solo una preparazione.';

  @override
  String get teamsRequireTwoError =>
      'La modalità squadre richiede due squadre.';

  @override
  String get cannotRemoveLastTeamPlayerError =>
      'Non puoi svuotare una squadra: riassegna prima i giocatori.';

  @override
  String get teamAssignmentUnavailableError =>
      'L\'assegnazione delle squadre è disponibile solo nelle partite Casual o Custom con due squadre attive.';

  @override
  String get playerNotInTeamError =>
      'Questo giocatore non è assegnato a una squadra.';

  @override
  String get eachTeamNeedsPlayerError =>
      'Ogni squadra deve avere almeno un giocatore.';

  @override
  String get gameCanOnlyConfigureBeforeStartError =>
      'La partita può essere configurata solo prima dell’avvio.';

  @override
  String get customizationOnlyCasualCustomError =>
      'Questa personalizzazione è disponibile solo per Casual e Custom.';

  @override
  String get recoveredSessionNotRestorableError =>
      'La sessione recuperata non è ripristinabile.';

  @override
  String get advancedConfigurationOnlyError =>
      'La configurazione avanzata è disponibile solo per le partite Casual e Custom.';

  @override
  String maxPlayersReachedError(int max) {
    return 'È già stato raggiunto il numero massimo di $max giocatori.';
  }

  @override
  String minPlayersRequiredError(int min) {
    return 'La partita deve avere almeno $min giocatori.';
  }

  @override
  String playerCountRangeError(int min, int max) {
    return 'Il numero di giocatori deve essere compreso tra $min e $max.';
  }

  @override
  String get formatConfigurationLockedError =>
      'La configurazione di questo formato è bloccata.';

  @override
  String get currentPlayersExceedMaximumError =>
      'Il numero attuale di giocatori supera il nuovo limite massimo.';

  @override
  String get twoHeadedGiantConfigurationError =>
      'Two-Headed Giant richiede quattro giocatori divisi in due squadre da due con punti vita condivisi.';

  @override
  String get allPlayersNeedTeamError =>
      'Prima di iniziare, ogni giocatore deve essere assegnato a una squadra.';

  @override
  String get commanderDamageUnavailableError =>
      'I danni Commander non sono previsti in questo formato.';

  @override
  String get duplicateProfileNameError =>
      'Esiste già un profilo con questo nome.';

  @override
  String get playerNameRequired => 'Inserisci il nome del giocatore.';

  @override
  String playerNumber(int number) {
    return 'Giocatore $number';
  }

  @override
  String get languageEnglish => 'Inglese';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageSpanish => 'Spagnolo';

  @override
  String get languageFrench => 'Francese';

  @override
  String get languageGerman => 'Tedesco';

  @override
  String get languagePortuguese => 'Portoghese';

  @override
  String get addPlayer => 'Aggiungi giocatore';

  @override
  String get removePlayer => 'Rimuovi giocatore';

  @override
  String get dataTransfer => 'Trasferimento dati';

  @override
  String get dataTransferDescription =>
      'Esporta giocatori e storico partite in un file JSON oppure importa un\'esportazione precedente.';

  @override
  String get exportData => 'Esporta dati';

  @override
  String get importData => 'Importa dati';

  @override
  String get replaceDataQuestion => 'Sostituire i dati attuali?';

  @override
  String get replaceDataConfirmation =>
      'L\'importazione sostituirà tutti i profili giocatore e le sessioni presenti. L\'operazione non può essere annullata.';

  @override
  String get dataImportCompleted => 'Dati importati correttamente.';

  @override
  String get invalidBackupFile =>
      'Il file non è un\'esportazione valida di MyLifeCounter.';

  @override
  String get unsupportedBackupFile =>
      'Questa versione del file di esportazione non è supportata.';

  @override
  String get dataTransferFailed =>
      'Impossibile completare il trasferimento dei dati.';
}
