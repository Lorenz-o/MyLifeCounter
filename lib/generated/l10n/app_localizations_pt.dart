// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'MyLifeCounter';

  @override
  String get undoLastAction => 'Anular última ação';

  @override
  String get tableLayout => 'Disposição da mesa';

  @override
  String get historyAndStatistics => 'Histórico e estatísticas';

  @override
  String get playerProfiles => 'Perfis dos jogadores';

  @override
  String get newGame => 'Novo jogo';

  @override
  String get settings => 'Definições';

  @override
  String get appLanguage => 'Idioma da aplicação';

  @override
  String get systemDefault => 'Usar idioma do dispositivo';

  @override
  String get cardCatalog => 'Catálogo de cartas';

  @override
  String get catalogImportDescription =>
      'Descarrega todas as edições e idiomas do Scryfall para pesquisa offline.';

  @override
  String catalogImporting(int count) {
    return 'A importar: $count edições...';
  }

  @override
  String catalogImportCompleted(int count) {
    return 'Importação concluída: $count edições processadas.';
  }

  @override
  String get catalogImportFailed => 'Falha na importação';

  @override
  String get importCatalogButton => 'Importar / atualizar catálogo';

  @override
  String catalogLocalCount(int count) {
    return 'Catálogo local: $count edições.';
  }

  @override
  String get catalogImageNote =>
      'Dados das cartas fornecidos pelo Scryfall. As imagens mantêm os URLs originais.';

  @override
  String get cardImages => 'Imagens das cartas';

  @override
  String get searchCard => 'Pesquisar uma carta…';

  @override
  String get setCodeHint => 'Código da edição (ex.: mkm)';

  @override
  String get language => 'Idioma';

  @override
  String get allLanguages => 'Todas';

  @override
  String get applyFilters => 'Aplicar filtros';

  @override
  String get noImagesFound => 'Nenhuma imagem encontrada';

  @override
  String get loadMoreImages => 'Carregar mais imagens';

  @override
  String get gamePreparation => 'Preparação do jogo';

  @override
  String get preparationDescription =>
      'Verifica o formato e os jogadores. O jogo só começa depois da confirmação.';

  @override
  String get formatLabel => 'Formato';

  @override
  String get playersLabel => 'Jogadores';

  @override
  String get startingLifeLabel => 'Pontos de vida iniciais';

  @override
  String get customizeCasual => 'Personalizar Casual';

  @override
  String get customizeCustom => 'Personalizar Custom';

  @override
  String get advancedConfiguration => 'Configuração avançada';

  @override
  String get playerRange => 'Limite de jogadores';

  @override
  String get teamsLabel => 'Equipas';

  @override
  String get enabled => 'Ativas';

  @override
  String get disabled => 'Desativadas';

  @override
  String get sharedLife => 'Vida partilhada';

  @override
  String commanderNumber(String player, int number) {
    return '$player — Comandante $number';
  }

  @override
  String get commanderLabel => 'Commander';

  @override
  String get additionalRules => 'Regras adicionais';

  @override
  String get playerCount => 'Número de jogadores';

  @override
  String get preparationEditHint =>
      'Podes alterar o número de jogadores dentro dos limites definidos e personalizar as opções antes de começar.';

  @override
  String get teamMode => 'Modo de equipas';

  @override
  String chooseCommanderImage(int count) {
    return 'Escolher imagem do Commander $count';
  }

  @override
  String changeCommanderImage(int count) {
    return 'Alterar imagem do Commander $count';
  }

  @override
  String get startGame => 'Iniciar jogo';

  @override
  String get cancelPreparation => 'Cancelar preparação';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get linkProfile => 'Associar perfil';

  @override
  String get newPlayerProfile => 'Novo perfil';

  @override
  String get editPlayerProfile => 'Editar perfil';

  @override
  String get playerName => 'Nome do jogador';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get deleteProfileQuestion => 'Eliminar o perfil?';

  @override
  String deleteProfileConfirmation(String name) {
    return 'Queres eliminar o perfil «$name»?';
  }

  @override
  String get delete => 'Eliminar';

  @override
  String saveProfileError(String error) {
    return 'Não foi possível guardar o perfil: $error';
  }

  @override
  String deleteProfileError(String error) {
    return 'Não foi possível eliminar o perfil: $error';
  }

  @override
  String get retry => 'Tentar novamente';

  @override
  String get noSavedProfiles => 'Ainda não existem perfis guardados.';

  @override
  String get createProfileToStart => 'Cria um perfil para começar.';

  @override
  String get createdOn => 'Criado em';

  @override
  String get rename => 'Renomear';

  @override
  String get active => 'Ativo';

  @override
  String teamNumber(int number) {
    return 'Equipa $number';
  }

  @override
  String get historyTab => 'Histórico';

  @override
  String get statisticsTab => 'Estatísticas';

  @override
  String get refresh => 'Atualizar';

  @override
  String get yourGames => 'OS TEUS JOGOS';

  @override
  String archivedGames(int count) {
    return '$count jogos arquivados';
  }

  @override
  String get allFormats => 'Todos os formatos';

  @override
  String get statusLabel => 'Estado';

  @override
  String get allStatuses => 'Todos os estados';

  @override
  String get completed => 'Concluídas';

  @override
  String get abandoned => 'Abandonadas';

  @override
  String get cancelled => 'Canceladas';

  @override
  String get noGamesFound => 'Nenhum jogo encontrado';

  @override
  String get changeFilters =>
      'Experimenta alterar os filtros ou termina um novo jogo.';

  @override
  String get overview => 'VISÃO GERAL';

  @override
  String get filterStats => 'Filtrar estatísticas por formato';

  @override
  String get gamesPlayed => 'Jogos disputados';

  @override
  String get rankedProfiles => 'Perfis no ranking';

  @override
  String get playerRanking => 'CLASSIFICAÇÃO DE JOGADORES';

  @override
  String get statsUnavailable => 'Estatísticas ainda não disponíveis';

  @override
  String get associateProfiles =>
      'Associa perfis aos jogadores e termina algumas partidas.';

  @override
  String get teams2hg => 'EQUIPAS 2HG';

  @override
  String get statsNote =>
      'As estatísticas pessoais incluem apenas jogos em que o jogador estava associado a um perfil. Os jogos 2HG contam como resultados de equipa.';

  @override
  String get noStats => 'Sem estatísticas disponíveis.';

  @override
  String get close => 'Fechar';

  @override
  String get result => 'RESULTADO';

  @override
  String get participants => 'Participantes';

  @override
  String get exits => 'ELIMINAÇÕES E DESISTÊNCIAS';

  @override
  String get actionHistory => 'HISTÓRICO DE AÇÕES';

  @override
  String get teams => 'EQUIPAS';

  @override
  String get loadHistoryError => 'Não foi possível carregar o histórico';

  @override
  String get resumePreparation => 'Continuar preparação';

  @override
  String get resumeGame => 'Retomar jogo';

  @override
  String get dbInitError => 'Não foi possível inicializar a base de dados';

  @override
  String get saveGameError =>
      'Não foi possível guardar o jogo. Os dados podem não estar atualizados.';

  @override
  String get selectCommanderImages =>
      'Seleciona a imagem de todos os Commander antes de começar.';

  @override
  String profileFor(String name) {
    return 'Perfil de $name';
  }

  @override
  String get profileLabel => 'Perfil';

  @override
  String get guest => 'Convidado / Sem perfil';

  @override
  String get confirm => 'Confirmar';

  @override
  String get startingLife => 'Pontos de vida iniciais';

  @override
  String get minPlayers => 'Mínimo de jogadores';

  @override
  String get maxPlayers => 'Máximo de jogadores';

  @override
  String get commanderPoisonRules => 'Regras de Commander e veneno';

  @override
  String get customRules => 'Regras personalizadas (uma por linha)';

  @override
  String get saveConfig => 'Guardar configuração';

  @override
  String get cancelGameQuestion => 'Cancelar o jogo?';

  @override
  String get cancelGameHelp =>
      'O jogo será registado como abandonado. Depois poderás escolher o formato de um novo jogo.';

  @override
  String get continuePlaying => 'Continuar a jogar';

  @override
  String get cancelGame => 'Cancelar jogo';

  @override
  String get cancelGameTooltip => 'Cancelar jogo';

  @override
  String get noPlayer => 'Nenhum jogador';

  @override
  String get rotatePlayer => 'Rodar jogador';

  @override
  String get restoreOrientation => 'Restaurar orientação';

  @override
  String get playerMenu => 'Menu do jogador';

  @override
  String get eliminated => 'ELIMINADO';

  @override
  String get playerOut => 'O jogador está fora do jogo.';

  @override
  String get poisonCounters => 'Contadores de veneno';

  @override
  String teamTotal(String value) {
    return 'Total da equipa: $value';
  }

  @override
  String total(String value) {
    return 'Total: $value';
  }

  @override
  String get teamPoison => 'Veneno da equipa';

  @override
  String get poison => 'Veneno';

  @override
  String get commanderDamage => 'DANO DE COMMANDER RECEBIDO';

  @override
  String get noOpponentCommander => 'Nenhum Commander adversário configurado.';

  @override
  String get withdrawPlayer => 'Retirar jogador';

  @override
  String get withdrawConfirm => 'Confirmar desistência?';

  @override
  String get decrease => 'Diminuir';

  @override
  String get increase => 'Aumentar';

  @override
  String get newGameHeading => 'NOVO JOGO';

  @override
  String get continuePreparation => 'CONTINUAR PARA A PREPARAÇÃO';

  @override
  String get tableLayoutHeading => 'DISPOSIÇÃO DA MESA';

  @override
  String get oneColumn => 'Uma coluna';

  @override
  String get twoColumns => 'Duas colunas';

  @override
  String get threeColumns => 'Três colunas';

  @override
  String get gameFinished => 'JOGO TERMINADO';

  @override
  String gameLoadProfilesError(String error) {
    return 'Não foi possível carregar os perfis: $error';
  }

  @override
  String get loadProfilesError => 'Não foi possível carregar os perfis';

  @override
  String get recoveryPreparationTitle => 'Preparação interrompida';

  @override
  String get recoveryGameTitle => 'Jogo interrompido';

  @override
  String get recoveryPreparationMessage =>
      'Foi encontrada uma preparação de jogo por terminar. Queres continuar de onde ficaste?';

  @override
  String get recoveryGameMessage =>
      'Foi encontrado um jogo por terminar. Queres retomá-lo?';

  @override
  String get profileAssociationHelp =>
      'Associa um perfil guardado a este lugar. O nome histórico do jogador no jogo será mantido.';

  @override
  String get noProfilesYet =>
      'Ainda não criaste perfis. Podes fazê-lo no ecrã Perfis de jogador.';

  @override
  String profileUpdateError(String error) {
    return 'Não foi possível atualizar o perfil: $error';
  }

  @override
  String get casualConfiguration => 'Configuração Casual';

  @override
  String get customConfiguration => 'Configuração personalizada';

  @override
  String get invalidConfigValues =>
      'Valores inválidos: verifica os pontos de vida, o intervalo e o número atual de jogadores.';

  @override
  String invalidConfiguration(String error) {
    return 'Configuração inválida: $error';
  }

  @override
  String get teamPoisonCounters => 'Contadores de veneno da equipa';

  @override
  String get teamCommanderDamageTooltip =>
      'Dano máximo causado por um único Commander à equipa';

  @override
  String get commanderDamageTooltip =>
      'Dano máximo causado por um único Commander';

  @override
  String withdrawPlayerMessage(String name) {
    return '$name vai sair do jogo.';
  }

  @override
  String get twoHeadedGiantCommanderDescription =>
      'Two-Headed Giant Commander: 4 jogadores, 2 equipas.';

  @override
  String get twoHeadedGiantDescription =>
      'Two-Headed Giant: 4 jogadores, 2 equipas.';

  @override
  String get casualFormat => 'Casual';

  @override
  String get customFormat => 'Personalizado';

  @override
  String get preparing => 'Em preparação';

  @override
  String get inProgress => 'Em curso';

  @override
  String get winnerLabel => 'Vencedor';

  @override
  String playerRecord(int matches, int wins, int draws, int losses) {
    return '$matches jogos · $wins V · $draws E · $losses D';
  }

  @override
  String lifePoints(int points) {
    return '$points pontos de vida';
  }

  @override
  String teamPlacement(int position) {
    return '$positionº lugar';
  }

  @override
  String playerCountLabel(int count) {
    return '$count jogadores';
  }

  @override
  String winsShort(int count) {
    return '$count V';
  }

  @override
  String matchesCount(int count) {
    return '$count jogos';
  }

  @override
  String rankingRecord(int draws, int losses, String percent) {
    return '$draws empates · $losses derrotas · $percent% vitórias';
  }

  @override
  String teamRecord(int matches, int draws, int losses) {
    return '$matches jogos · $draws empates · $losses derrotas';
  }

  @override
  String commanderCount(int count) {
    return '$count Commander';
  }

  @override
  String actionLifeDescription(String player, String amount) {
    return '$player: $amount pontos de vida';
  }

  @override
  String actionPoisonDescription(String player, String amount) {
    return '$player: $amount veneno';
  }

  @override
  String actionCommanderDamageDescription(String player, String amount) {
    return '$player: $amount de dano de Commander';
  }

  @override
  String actionWithdrawalDescription(String player) {
    return '$player retirou-se';
  }

  @override
  String get playerEliminated => 'Eliminado';

  @override
  String get playerWithdrawn => 'Retirou-se';

  @override
  String get teamEliminated => 'Equipa eliminada';

  @override
  String get eliminationByLife => 'Pontos de vida';

  @override
  String get eliminationByPoison => 'Marcadores de veneno';

  @override
  String get eliminationByCommanderDamage => 'Dano de Commander';

  @override
  String get eliminationByTeamLoss => 'Derrota da equipa';

  @override
  String get unexpectedError => 'Ocorreu um erro. Tenta novamente.';

  @override
  String get commanderNotEnabledError =>
      'Commander não está ativado para este formato de jogo.';

  @override
  String get duplicateCommanderError =>
      'A mesma carta Commander não pode ser atribuída aos dois espaços.';

  @override
  String get profileAlreadyAssignedError =>
      'Este perfil já está associado a outro jogador.';

  @override
  String get profileEditUnavailableError =>
      'Os perfis só podem ser editados durante a preparação ou uma partida em curso.';

  @override
  String get playerNotActiveError => 'Este jogador já não está ativo.';

  @override
  String get playerAlreadyWithdrawnError => 'Este jogador já se retirou.';

  @override
  String get gameNotPreparingError => 'O jogo não está em preparação.';

  @override
  String get gameNotInProgressError =>
      'Não existe nenhum jogo em curso para abandonar.';

  @override
  String get cancelPreparationOnlyError =>
      'Só é possível cancelar uma preparação de jogo.';

  @override
  String get teamsRequireTwoError => 'O modo de equipas requer duas equipas.';

  @override
  String get cannotRemoveLastTeamPlayerError =>
      'Uma equipa não pode ficar vazia. Reatribui os jogadores antes de remover este.';

  @override
  String get teamAssignmentUnavailableError =>
      'A atribuição de equipas só está disponível em jogos Casual ou Custom com duas equipas ativas.';

  @override
  String get playerNotInTeamError =>
      'Este jogador não está atribuído a nenhuma equipa.';

  @override
  String get eachTeamNeedsPlayerError =>
      'Cada equipa tem de ter pelo menos um jogador.';

  @override
  String get gameCanOnlyConfigureBeforeStartError =>
      'O jogo só pode ser configurado antes de começar.';

  @override
  String get customizationOnlyCasualCustomError =>
      'Esta personalização só está disponível para jogos Casual e Custom.';

  @override
  String get recoveredSessionNotRestorableError =>
      'Não é possível restaurar a sessão recuperada.';

  @override
  String get advancedConfigurationOnlyError =>
      'A configuração avançada só está disponível para jogos Casual e Custom.';

  @override
  String maxPlayersReachedError(int max) {
    return 'O número máximo de jogadores ($max) foi atingido.';
  }

  @override
  String minPlayersRequiredError(int min) {
    return 'O jogo tem de ter pelo menos $min jogadores.';
  }

  @override
  String playerCountRangeError(int min, int max) {
    return 'O número de jogadores tem de estar entre $min e $max.';
  }

  @override
  String get formatConfigurationLockedError =>
      'A configuração deste formato está bloqueada.';

  @override
  String get currentPlayersExceedMaximumError =>
      'O número atual de jogadores excede o novo máximo.';

  @override
  String get twoHeadedGiantConfigurationError =>
      'Two-Headed Giant requer quatro jogadores em duas equipas de dois com pontos de vida partilhados.';

  @override
  String get allPlayersNeedTeamError =>
      'Todos os jogadores têm de estar atribuídos a uma equipa antes de começar.';

  @override
  String get commanderDamageUnavailableError =>
      'O dano de Commander não está disponível neste formato de jogo.';

  @override
  String get duplicateProfileNameError => 'Já existe um perfil com este nome.';

  @override
  String get playerNameRequired => 'Introduz o nome do jogador.';

  @override
  String playerNumber(int number) {
    return 'Jogador $number';
  }

  @override
  String get languageEnglish => 'Inglês';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageSpanish => 'Espanhol';

  @override
  String get languageFrench => 'Francês';

  @override
  String get languageGerman => 'Alemão';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get addPlayer => 'Adicionar jogador';

  @override
  String get removePlayer => 'Remover jogador';

  @override
  String get dataTransfer => 'Transferência de dados';

  @override
  String get dataTransferDescription =>
      'Exporta jogadores e histórico para um ficheiro JSON ou importa uma exportação anterior.';

  @override
  String get exportData => 'Exportar dados';

  @override
  String get importData => 'Importar dados';

  @override
  String get replaceDataQuestion => 'Substituir os dados atuais?';

  @override
  String get replaceDataConfirmation =>
      'A importação substituirá todos os perfis de jogador e sessões atuais. Esta ação não pode ser anulada.';

  @override
  String get dataImportCompleted => 'Dados importados com sucesso.';

  @override
  String get invalidBackupFile =>
      'Este ficheiro não é uma exportação válida do MyLifeCounter.';

  @override
  String get unsupportedBackupFile =>
      'Esta versão da exportação não é suportada.';

  @override
  String get dataTransferFailed =>
      'Não foi possível concluir a transferência de dados.';
}
