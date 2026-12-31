// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'MyLifeCounter';

  @override
  String get undoLastAction => 'Deshacer última acción';

  @override
  String get tableLayout => 'Distribución de la mesa';

  @override
  String get historyAndStatistics => 'Historial y estadísticas';

  @override
  String get playerProfiles => 'Perfiles de jugador';

  @override
  String get newGame => 'Nueva partida';

  @override
  String get settings => 'Ajustes';

  @override
  String get appLanguage => 'Idioma de la aplicación';

  @override
  String get systemDefault => 'Usar idioma del dispositivo';

  @override
  String get cardCatalog => 'Catálogo de cartas';

  @override
  String get catalogImportDescription =>
      'Descarga todas las ediciones e idiomas de Scryfall para buscar sin conexión.';

  @override
  String catalogImporting(int count) {
    return 'Importando: $count ediciones...';
  }

  @override
  String catalogImportCompleted(int count) {
    return 'Importación completada: $count ediciones procesadas.';
  }

  @override
  String get catalogImportFailed => 'Error al importar';

  @override
  String get importCatalogButton => 'Importar / actualizar catálogo';

  @override
  String catalogLocalCount(int count) {
    return 'Catálogo local: $count ediciones.';
  }

  @override
  String get catalogImageNote =>
      'Datos de cartas proporcionados por Scryfall. Las imágenes siguen enlazadas a sus URL originales.';

  @override
  String get cardImages => 'Imágenes de cartas';

  @override
  String get searchCard => 'Buscar una carta…';

  @override
  String get setCodeHint => 'Código de edición (p. ej., mkm)';

  @override
  String get language => 'Idioma';

  @override
  String get allLanguages => 'Todos';

  @override
  String get applyFilters => 'Aplicar filtros';

  @override
  String get noImagesFound => 'No se encontraron imágenes';

  @override
  String get loadMoreImages => 'Cargar más imágenes';

  @override
  String get gamePreparation => 'Preparación de partida';

  @override
  String get preparationDescription =>
      'Revisa el formato y los jugadores. La partida comenzará cuando confirmes.';

  @override
  String get formatLabel => 'Formato';

  @override
  String get playersLabel => 'Jugadores';

  @override
  String get startingLifeLabel => 'Puntos de vida iniciales';

  @override
  String get customizeCasual => 'Personalizar Casual';

  @override
  String get customizeCustom => 'Personalizar Custom';

  @override
  String get advancedConfiguration => 'Configuración avanzada';

  @override
  String get playerRange => 'Límite de jugadores';

  @override
  String get teamsLabel => 'Equipos';

  @override
  String get enabled => 'Activados';

  @override
  String get disabled => 'Desactivados';

  @override
  String get sharedLife => 'Vida compartida';

  @override
  String commanderNumber(String player, int number) {
    return '$player — Comandante $number';
  }

  @override
  String get commanderLabel => 'Commander';

  @override
  String get additionalRules => 'Reglas adicionales';

  @override
  String get playerCount => 'Número de jugadores';

  @override
  String get preparationEditHint =>
      'Puedes cambiar el número de jugadores dentro de los límites configurados y personalizar los ajustes antes de empezar.';

  @override
  String get teamMode => 'Modo por equipos';

  @override
  String chooseCommanderImage(int count) {
    return 'Elegir imagen de Commander $count';
  }

  @override
  String changeCommanderImage(int count) {
    return 'Cambiar imagen de Commander $count';
  }

  @override
  String get startGame => 'Iniciar partida';

  @override
  String get cancelPreparation => 'Cancelar preparación';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get linkProfile => 'Vincular perfil';

  @override
  String get newPlayerProfile => 'Nuevo perfil';

  @override
  String get editPlayerProfile => 'Editar perfil';

  @override
  String get playerName => 'Nombre del jugador';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get deleteProfileQuestion => '¿Eliminar el perfil?';

  @override
  String deleteProfileConfirmation(String name) {
    return '¿Quieres eliminar el perfil «$name»?';
  }

  @override
  String get delete => 'Eliminar';

  @override
  String saveProfileError(String error) {
    return 'No se pudo guardar el perfil: $error';
  }

  @override
  String deleteProfileError(String error) {
    return 'No se pudo eliminar el perfil: $error';
  }

  @override
  String get retry => 'Reintentar';

  @override
  String get noSavedProfiles => 'Todavía no hay perfiles guardados.';

  @override
  String get createProfileToStart => 'Crea un perfil para empezar.';

  @override
  String get createdOn => 'Creado el';

  @override
  String get rename => 'Cambiar nombre';

  @override
  String get active => 'Activo';

  @override
  String teamNumber(int number) {
    return 'Equipo $number';
  }

  @override
  String get historyTab => 'Historial';

  @override
  String get statisticsTab => 'Estadísticas';

  @override
  String get refresh => 'Actualizar';

  @override
  String get yourGames => 'TUS PARTIDAS';

  @override
  String archivedGames(int count) {
    return '$count partidas archivadas';
  }

  @override
  String get allFormats => 'Todos los formatos';

  @override
  String get statusLabel => 'Estado';

  @override
  String get allStatuses => 'Todos los estados';

  @override
  String get completed => 'Completadas';

  @override
  String get abandoned => 'Abandonadas';

  @override
  String get cancelled => 'Canceladas';

  @override
  String get noGamesFound => 'No se encontraron partidas';

  @override
  String get changeFilters =>
      'Prueba a cambiar los filtros o termina una nueva partida.';

  @override
  String get overview => 'RESUMEN';

  @override
  String get filterStats => 'Filtrar estadísticas por formato';

  @override
  String get gamesPlayed => 'Partidas jugadas';

  @override
  String get rankedProfiles => 'Perfiles en clasificación';

  @override
  String get playerRanking => 'CLASIFICACIÓN DE JUGADORES';

  @override
  String get statsUnavailable => 'Estadísticas aún no disponibles';

  @override
  String get associateProfiles =>
      'Vincula perfiles a los jugadores y termina algunas partidas.';

  @override
  String get teams2hg => 'EQUIPOS 2HG';

  @override
  String get statsNote =>
      'Las estadísticas personales solo incluyen partidas en las que el jugador estaba vinculado a un perfil. Las partidas 2HG cuentan como resultados de equipo.';

  @override
  String get noStats => 'No hay estadísticas disponibles.';

  @override
  String get close => 'Cerrar';

  @override
  String get result => 'RESULTADO';

  @override
  String get participants => 'Participantes';

  @override
  String get exits => 'ELIMINACIONES Y RETIRADAS';

  @override
  String get actionHistory => 'HISTORIAL DE ACCIONES';

  @override
  String get teams => 'EQUIPOS';

  @override
  String get loadHistoryError => 'No se pudo cargar el historial';

  @override
  String get resumePreparation => 'Continuar preparación';

  @override
  String get resumeGame => 'Reanudar partida';

  @override
  String get dbInitError => 'No se pudo inicializar la base de datos';

  @override
  String get saveGameError =>
      'No se pudo guardar la partida. Es posible que los datos no estén actualizados.';

  @override
  String get selectCommanderImages =>
      'Selecciona la imagen de todos los Commander antes de empezar.';

  @override
  String profileFor(String name) {
    return 'Perfil de $name';
  }

  @override
  String get profileLabel => 'Perfil';

  @override
  String get guest => 'Invitado / Sin perfil';

  @override
  String get confirm => 'Confirmar';

  @override
  String get startingLife => 'Puntos de vida iniciales';

  @override
  String get minPlayers => 'Mínimo de jugadores';

  @override
  String get maxPlayers => 'Máximo de jugadores';

  @override
  String get commanderPoisonRules => 'Reglas de Commander y veneno';

  @override
  String get customRules => 'Reglas personalizadas (una por línea)';

  @override
  String get saveConfig => 'Guardar configuración';

  @override
  String get cancelGameQuestion => '¿Cancelar la partida?';

  @override
  String get cancelGameHelp =>
      'La partida se registrará como abandonada. Después podrás elegir el formato de una nueva partida.';

  @override
  String get continuePlaying => 'Seguir jugando';

  @override
  String get cancelGame => 'Cancelar partida';

  @override
  String get cancelGameTooltip => 'Cancelar partida';

  @override
  String get noPlayer => 'Ningún jugador';

  @override
  String get rotatePlayer => 'Girar jugador';

  @override
  String get restoreOrientation => 'Restablecer orientación';

  @override
  String get playerMenu => 'Menú del jugador';

  @override
  String get eliminated => 'ELIMINADO';

  @override
  String get playerOut => 'El jugador está fuera de la partida.';

  @override
  String get poisonCounters => 'Contadores de veneno';

  @override
  String teamTotal(String value) {
    return 'Total del equipo: $value';
  }

  @override
  String total(String value) {
    return 'Total: $value';
  }

  @override
  String get teamPoison => 'Veneno del equipo';

  @override
  String get poison => 'Veneno';

  @override
  String get commanderDamage => 'DAÑO DE COMMANDER RECIBIDO';

  @override
  String get noOpponentCommander =>
      'No hay ningún Commander rival configurado.';

  @override
  String get withdrawPlayer => 'Retirar jugador';

  @override
  String get withdrawConfirm => '¿Confirmar retirada?';

  @override
  String get decrease => 'Disminuir';

  @override
  String get increase => 'Aumentar';

  @override
  String get newGameHeading => 'NUEVA PARTIDA';

  @override
  String get continuePreparation => 'CONTINUAR A LA PREPARACIÓN';

  @override
  String get tableLayoutHeading => 'DISTRIBUCIÓN DE LA MESA';

  @override
  String get oneColumn => 'Una columna';

  @override
  String get twoColumns => 'Dos columnas';

  @override
  String get threeColumns => 'Tres columnas';

  @override
  String get gameFinished => 'PARTIDA TERMINADA';

  @override
  String gameLoadProfilesError(String error) {
    return 'No se pudieron cargar los perfiles: $error';
  }

  @override
  String get loadProfilesError => 'No se pudieron cargar los perfiles';

  @override
  String get recoveryPreparationTitle => 'Preparación interrumpida';

  @override
  String get recoveryGameTitle => 'Partida interrumpida';

  @override
  String get recoveryPreparationMessage =>
      'Se encontró una partida cuya preparación no había terminado. ¿Quieres continuar donde lo dejaste?';

  @override
  String get recoveryGameMessage =>
      'Se encontró una partida sin terminar. ¿Quieres reanudarla?';

  @override
  String get profileAssociationHelp =>
      'Vincula un perfil guardado a este puesto. El nombre histórico del jugador en la partida no cambiará.';

  @override
  String get noProfilesYet =>
      'Todavía no has creado perfiles. Puedes hacerlo desde la pantalla Perfiles de jugador.';

  @override
  String profileUpdateError(String error) {
    return 'No se pudo actualizar el perfil: $error';
  }

  @override
  String get casualConfiguration => 'Configuración Casual';

  @override
  String get customConfiguration => 'Configuración personalizada';

  @override
  String get invalidConfigValues =>
      'Valores no válidos: comprueba las vidas, el intervalo y el número actual de jugadores.';

  @override
  String invalidConfiguration(String error) {
    return 'Configuración no válida: $error';
  }

  @override
  String get teamPoisonCounters => 'Contadores de veneno del equipo';

  @override
  String get teamCommanderDamageTooltip =>
      'Daño máximo de un solo Commander al equipo';

  @override
  String get commanderDamageTooltip => 'Daño máximo de un solo Commander';

  @override
  String withdrawPlayerMessage(String name) {
    return '$name saldrá de la partida.';
  }

  @override
  String get twoHeadedGiantCommanderDescription =>
      'Two-Headed Giant Commander: 4 jugadores, 2 equipos.';

  @override
  String get twoHeadedGiantDescription =>
      'Two-Headed Giant: 4 jugadores, 2 equipos.';

  @override
  String get casualFormat => 'Casual';

  @override
  String get customFormat => 'Personalizado';

  @override
  String get preparing => 'En preparación';

  @override
  String get inProgress => 'En curso';

  @override
  String get winnerLabel => 'Ganador';

  @override
  String playerRecord(int matches, int wins, int draws, int losses) {
    return '$matches partidas · $wins V · $draws E · $losses D';
  }

  @override
  String lifePoints(int points) {
    return '$points vidas';
  }

  @override
  String teamPlacement(int position) {
    return 'puesto $position';
  }

  @override
  String playerCountLabel(int count) {
    return '$count jugadores';
  }

  @override
  String winsShort(int count) {
    return '$count V';
  }

  @override
  String matchesCount(int count) {
    return '$count partidas';
  }

  @override
  String rankingRecord(int draws, int losses, String percent) {
    return '$draws empates · $losses derrotas · $percent% victorias';
  }

  @override
  String teamRecord(int matches, int draws, int losses) {
    return '$matches partidas · $draws empates · $losses derrotas';
  }

  @override
  String commanderCount(int count) {
    return '$count Commander';
  }

  @override
  String actionLifeDescription(String player, String amount) {
    return '$player: $amount vidas';
  }

  @override
  String actionPoisonDescription(String player, String amount) {
    return '$player: $amount veneno';
  }

  @override
  String actionCommanderDamageDescription(String player, String amount) {
    return '$player: $amount de daño de Commander';
  }

  @override
  String actionWithdrawalDescription(String player) {
    return '$player se retiró';
  }

  @override
  String get playerEliminated => 'Eliminado';

  @override
  String get playerWithdrawn => 'Se retiró';

  @override
  String get teamEliminated => 'Equipo eliminado';

  @override
  String get eliminationByLife => 'Puntos de vida';

  @override
  String get eliminationByPoison => 'Contadores de veneno';

  @override
  String get eliminationByCommanderDamage => 'Daño de Commander';

  @override
  String get eliminationByTeamLoss => 'Derrota del equipo';

  @override
  String get unexpectedError => 'Se ha producido un error. Inténtalo de nuevo.';

  @override
  String get commanderNotEnabledError =>
      'Commander no está habilitado para este formato de partida.';

  @override
  String get duplicateCommanderError =>
      'La misma carta Commander no se puede asignar a ambas ranuras.';

  @override
  String get profileAlreadyAssignedError =>
      'Este perfil ya está asignado a otro jugador.';

  @override
  String get profileEditUnavailableError =>
      'Los perfiles solo se pueden editar durante la preparación o una partida en curso.';

  @override
  String get playerNotActiveError => 'Este jugador ya no está activo.';

  @override
  String get playerAlreadyWithdrawnError => 'Este jugador ya se ha retirado.';

  @override
  String get gameNotPreparingError => 'La partida no está en preparación.';

  @override
  String get gameNotInProgressError =>
      'No hay ninguna partida en curso que abandonar.';

  @override
  String get cancelPreparationOnlyError =>
      'Solo se puede cancelar una preparación de partida.';

  @override
  String get teamsRequireTwoError =>
      'El modo por equipos requiere dos equipos.';

  @override
  String get cannotRemoveLastTeamPlayerError =>
      'Un equipo no puede quedarse vacío. Reasigna a los jugadores antes de eliminar a este.';

  @override
  String get teamAssignmentUnavailableError =>
      'La asignación de equipos solo está disponible en partidas Casual o Custom con dos equipos activos.';

  @override
  String get playerNotInTeamError =>
      'Este jugador no está asignado a ningún equipo.';

  @override
  String get eachTeamNeedsPlayerError =>
      'Cada equipo debe tener al menos un jugador.';

  @override
  String get gameCanOnlyConfigureBeforeStartError =>
      'La partida solo se puede configurar antes de empezar.';

  @override
  String get customizationOnlyCasualCustomError =>
      'Esta personalización solo está disponible para partidas Casual y Custom.';

  @override
  String get recoveredSessionNotRestorableError =>
      'No se puede restaurar la sesión recuperada.';

  @override
  String get advancedConfigurationOnlyError =>
      'La configuración avanzada solo está disponible para partidas Casual y Custom.';

  @override
  String maxPlayersReachedError(int max) {
    return 'Se ha alcanzado el número máximo de jugadores ($max).';
  }

  @override
  String minPlayersRequiredError(int min) {
    return 'La partida debe tener al menos $min jugadores.';
  }

  @override
  String playerCountRangeError(int min, int max) {
    return 'El número de jugadores debe estar entre $min y $max.';
  }

  @override
  String get formatConfigurationLockedError =>
      'La configuración de este formato está bloqueada.';

  @override
  String get currentPlayersExceedMaximumError =>
      'El número actual de jugadores supera el nuevo máximo.';

  @override
  String get twoHeadedGiantConfigurationError =>
      'Two-Headed Giant requiere cuatro jugadores en dos equipos de dos con vidas compartidas.';

  @override
  String get allPlayersNeedTeamError =>
      'Antes de empezar, todos los jugadores deben estar asignados a un equipo.';

  @override
  String get commanderDamageUnavailableError =>
      'El daño de Commander no está disponible en este formato de partida.';

  @override
  String get duplicateProfileNameError =>
      'Ya existe un perfil con este nombre.';

  @override
  String get playerNameRequired => 'Introduce el nombre del jugador.';

  @override
  String playerNumber(int number) {
    return 'Jugador $number';
  }

  @override
  String get languageEnglish => 'Inglés';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageFrench => 'Francés';

  @override
  String get languageGerman => 'Alemán';

  @override
  String get languagePortuguese => 'Portugués';

  @override
  String get addPlayer => 'Añadir jugador';

  @override
  String get removePlayer => 'Eliminar jugador';

  @override
  String get dataTransfer => 'Transferencia de datos';

  @override
  String get dataTransferDescription =>
      'Exporta jugadores e historial a un archivo JSON o importa una exportación anterior.';

  @override
  String get exportData => 'Exportar datos';

  @override
  String get importData => 'Importar datos';

  @override
  String get replaceDataQuestion => '¿Reemplazar los datos actuales?';

  @override
  String get replaceDataConfirmation =>
      'La importación reemplazará todos los perfiles de jugador y las sesiones actuales. Esta acción no se puede deshacer.';

  @override
  String get dataImportCompleted => 'Datos importados correctamente.';

  @override
  String get invalidBackupFile =>
      'El archivo no es una exportación válida de MyLifeCounter.';

  @override
  String get unsupportedBackupFile =>
      'Esta versión de exportación no es compatible.';

  @override
  String get dataTransferFailed =>
      'No se pudo completar la transferencia de datos.';
}
