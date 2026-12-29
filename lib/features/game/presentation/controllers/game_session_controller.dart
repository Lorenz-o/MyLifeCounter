
import '../../domain/game_configuration.dart';
import 'package:flutter/foundation.dart';

import '../../data/game_session_repository.dart';
import '../../data/game_session_state_codec.dart';
import '../../domain/game.dart';
import '../../domain/game_action.dart';
import '../../domain/game_counter_adjustments.dart';
import '../../domain/game_format.dart';
import '../../domain/game_player.dart';
import '../../domain/game_team.dart';
import '../../domain/table_configuration.dart';

class GameSessionController extends ChangeNotifier {
  Game? _game;
  TableConfiguration? _tableConfiguration;

  final List<GameAction> _actions = [];
  final List<GameUndoEntry> _undoEntries = [];

  GameSessionRepository? _repository;
  StoredGameSession? _recoveredSession;
  Future<void> _pendingPersistence = Future.value();
  Object? _persistenceError;

  Game get game => _game!;
  TableConfiguration get tableConfiguration => _tableConfiguration!;

  List<GameAction> get actions => List.unmodifiable(_actions);
  bool get canUndo => _undoEntries.isNotEmpty;

  GameAction? get lastAction => _actions.isEmpty ? null : _actions.last;

  bool get hasRecoverableSession => _recoveredSession != null;
  Object? get persistenceError => _persistenceError;

  bool _disposed = false;
  bool _isShuttingDown = false;
  Future<void>? _shutdownFuture;

  GameSessionController() {
    _createNewGame(
      format: GameFormat.commander,
      playerCount: 4,
    );
  }

  /// Scarta la sessione recuperata e prepara una nuova partita.
  void discardRecoveredSessionAndPrepareNewGame({
    required GameFormat format,
    required int playerCount,
  }) {
    _ensureActive();

    final recovered = _recoveredSession;

    if (recovered == null) {
      prepareNewGame(
        format: format,
        playerCount: playerCount,
      );
      return;
    }

    if (recovered.game.isInProgress) {
      _game = recovered.game.abandon(
        abandonedAt: DateTime.now(),
      );
    } else if (recovered.game.isPreparing) {
      _game = recovered.game.cancel(
        cancelledAt: DateTime.now(),
      );
    } else {
      throw StateError('La sessione recuperata non è ripristinabile.');
    }

    _recoveredSession = null;
    _schedulePersistence();

    _createPreparedGame(
      format: format,
      playerCount: playerCount,
    );

    _schedulePersistence();
    notifyListeners();
  }

  GameSessionController._withSession(
      StoredGameSession session,
      GameSessionRepository repository,
      ) {
    _repository = repository;
    _game = session.game;
    _tableConfiguration = session.tableConfiguration;
    _actions.addAll(session.actions);
    _undoEntries.addAll(session.undoEntries);
  }

  static Future<GameSessionController> initialize({
    required GameSessionRepository repository,
  }) async {
    final stored = await repository.loadActiveSession();

    if (stored != null) {
      final controller = GameSessionController._withSession(
        stored,
        repository,
      );

      controller._recoveredSession = stored;
      return controller;
    }

    final controller = GameSessionController();
    controller._repository = repository;

    controller._createPreparedGame(
      format: GameFormat.commander,
      playerCount: 4,
    );

    controller._schedulePersistence();
    return controller;
  }

  /// Conferma il ripristino della partita recuperata.
  void resumeRecoveredSession() {
    _ensureActive();

    if (_recoveredSession == null) return;

    _recoveredSession = null;
    notifyListeners();
  }

  /// Archivia come abbandonata la partita recuperata
  /// e ne avvia una nuova.
  void discardRecoveredSessionAndStartNewGame({
    required GameFormat format,
    required int playerCount,
  }) {
    _ensureActive();

    final recovered = _recoveredSession;

    if (recovered == null) {
      startNewGame(
        format: format,
        playerCount: playerCount,
      );
      return;
    }

    _game = recovered.game.abandon(
      abandonedAt: DateTime.now(),
    );
    _recoveredSession = null;

    _schedulePersistence();

    _createNewGame(
      format: format,
      playerCount: playerCount,
    );

    _schedulePersistence();
    notifyListeners();
  }

  /// Crea una nuova partita in preparazione, senza avviarla.
  ///
  /// Se esiste una partita in corso, viene archiviata come abbandonata.
  /// Se esiste una preparazione precedente, viene annullata.
  void prepareNewGame({
    required GameFormat format,
    required int playerCount,
  }) {
    _ensureActive();

    if (game.isInProgress) {
      _game = game.abandon(abandonedAt: DateTime.now());
      _schedulePersistence();
    } else if (game.isPreparing) {
      _game = game.cancel(cancelledAt: DateTime.now());
      _schedulePersistence();
    }

    _createPreparedGame(
      format: format,
      playerCount: playerCount,
    );

    _schedulePersistence();
    notifyListeners();
  }

  /// Avvia la partita attualmente in preparazione.
  void startPreparedGame() {
    _ensureActive();

    if (!game.isPreparing) {
      throw StateError('La partita non è in preparazione.');
    }
    if (game.configuration.commanderEnabled &&
        game.players.any((player) => player.commanderIds.isEmpty ||
            player.commanderIds.any((id) => id.startsWith('commander-slot:')))) {
      throw StateError('Seleziona l’immagine di tutti i Commander prima di iniziare.');
    }

    _game = game.start(startedAt: DateTime.now());

    _schedulePersistence();
    notifyListeners();
  }

  /// Registra l'abbandono della partita corrente prima di tornare al menu.
  void abandonCurrentGame() {
    _ensureActive();
    if (!game.isInProgress) {
      throw StateError('Non c’è una partita in corso da annullare.');
    }
    _game = game.abandon(abandonedAt: DateTime.now());
    _schedulePersistence();
    notifyListeners();
  }

  /// Annulla la preparazione corrente.
  void cancelPreparedGame() {
    _ensureActive();

    if (!game.isPreparing) {
      throw StateError('È possibile annullare solo una preparazione.');
    }

    _game = game.cancel(cancelledAt: DateTime.now());

    _schedulePersistence();
    notifyListeners();
  }

  void _validatePlayerCount({
    required int playerCount,
    required GameConfiguration configuration,
  }) {
    if (playerCount < configuration.minPlayers ||
        playerCount > configuration.maxPlayers) {
      throw ArgumentError(
        'Il numero di giocatori deve essere compreso tra '
            '${configuration.minPlayers} e ${configuration.maxPlayers}.',
      );
    }
  }

  void _createPreparedGame({
    required GameFormat format,
    required int playerCount,
  }) {
    var next = Game.create(
      id: 'game-${DateTime.now().microsecondsSinceEpoch}',
      format: format,
      createdAt: DateTime.now(),
    );

    _validatePlayerCount(
      playerCount: playerCount,
      configuration: next.configuration,
    );

    for (var i = 0; i < playerCount; i++) {
      final id = 'seat-${i + 1}';

      next = next.addPlayer(
        next.createPlayer(
          id: id,
          displayName: 'Giocatore ${i + 1}',
          teamId: format.isTwoHeadedGiant
              ? (i < 2 ? 'team-1' : 'team-2')
              : null,
          commanderIds: next.configuration.commanderEnabled
              ? ['commander-slot:$id:0']
              : const [],
        ),
      );
    }

    if (format.isTwoHeadedGiant) {
      next = next.addTeam(
        GameTeam(
          id: 'team-1',
          name: 'Squadra 1',
          playerIds: const ['seat-1', 'seat-2'],
          startingLife: next.configuration.startingLife,
        ),
      );

      next = next.addTeam(
        GameTeam(
          id: 'team-2',
          name: 'Squadra 2',
          playerIds: const ['seat-3', 'seat-4'],
          startingLife: next.configuration.startingLife,
        ),
      );
    }

    // La partita resta in stato preparing.
    _game = next;

    _tableConfiguration = TableConfiguration(
      playerCount: playerCount,
      layout: TableLayoutPreset.twoColumns,
    );

    _actions.clear();
    _undoEntries.clear();
  }

  /// Modifica la configurazione prima dell'avvio.
  /// Modifica avanzata riservata alle partite Custom.
  void updatePreparedConfiguration({
    required int startingLife,
    required int minPlayers,
    required int maxPlayers,
    bool? teamMode,
    bool? sharedTeamLife,
    bool? commanderEnabled,
    List<String>? customRules,
  }) {
    _ensureActive();

    if (!game.isPreparing) {
      throw StateError(
        'La configurazione può essere modificata solo prima dell’avvio.',
      );
    }

    if (game.format != GameFormat.custom &&
        game.format != GameFormat.casual) {
      throw StateError(
        'La configurazione avanzata è disponibile solo per Casual e Custom.',
      );
    }

    final configuration = game.configuration.copyWith(
      startingLife: startingLife,
      minPlayers: minPlayers,
      maxPlayers: maxPlayers,
      teamMode: teamMode,
      sharedTeamLife: sharedTeamLife,
      commanderEnabled: commanderEnabled,
      customRules: customRules,
    );

    var updated = game.updateConfiguration(configuration);
    if (configuration.teamMode && updated.teams.isEmpty) {
      final midpoint = (updated.players.length / 2).ceil();
      final firstIds = updated.players.take(midpoint).map((p) => p.id).toList();
      final secondIds = updated.players.skip(midpoint).map((p) => p.id).toList();
      updated = updated.addTeam(GameTeam(
        id: 'custom-team-1',
        name: 'Squadra 1',
        playerIds: firstIds,
        startingLife: configuration.startingLife,
      ));
      if (secondIds.isNotEmpty) {
        updated = updated.addTeam(GameTeam(
          id: 'custom-team-2',
          name: 'Squadra 2',
          playerIds: secondIds,
          startingLife: configuration.startingLife,
        ));
      }
    }
    _game = updated;

    _schedulePersistence();
    notifyListeners();
  }

  /// Modifica i punti vita iniziali di una partita Casual.
  void updateCasualStartingLife(int startingLife) {
    _ensureEditablePreparation();

    final configuration = game.configuration.copyWith(
      startingLife: startingLife,
    );

    _game = game.updateConfiguration(configuration);

    _schedulePersistence();
    notifyListeners();
  }

  /// Aggiunge un partecipante durante la preparazione.
  /// In modalità squadre viene assegnato alla squadra meno numerosa.
  void addCasualPlayer() {
    _ensureEditablePreparation();
    final currentCount = game.players.length;
    if (currentCount >= game.configuration.maxPlayers) {
      throw StateError(
        'È già stato raggiunto il massimo di ${game.configuration.maxPlayers} giocatori.',
      );
    }
    final playerNumber = currentCount + 1;
    final playerId = 'seat-$playerNumber';
    final existingTeams = game.teams;
    var updated = game;
    for (final team in existingTeams) {
      updated = updated.removeTeam(team.id);
    }
    updated = updated.addPlayer(
      updated.createPlayer(
        id: playerId,
        displayName: 'Giocatore $playerNumber',
        commanderIds: updated.configuration.commanderEnabled
            ? ['commander-slot:$playerId:0']
            : const [],
      ),
    );
    if (updated.configuration.teamMode) {
      if (existingTeams.length != 2) {
        throw StateError('La modalità squadre richiede due squadre.');
      }
      final memberships = existingTeams.map((team) => team.playerIds.toList()).toList();
      final targetIndex = memberships[0].length <= memberships[1].length ? 0 : 1;
      memberships[targetIndex].add(playerId);
      for (var index = 0; index < existingTeams.length; index++) {
        updated = updated.addTeam(GameTeam(
          id: existingTeams[index].id,
          name: existingTeams[index].name,
          playerIds: memberships[index],
          startingLife: updated.configuration.startingLife,
        ));
      }
    }
    _game = updated;
    _tableConfiguration = TableConfiguration(
      playerCount: updated.players.length,
      layout: tableConfiguration.layout,
      rotatedPlayers: tableConfiguration.rotatedPlayers,
    );
    _schedulePersistence();
    notifyListeners();
  }

  /// Rimuove l'ultimo partecipante senza lasciare squadre incoerenti.
  void removeCasualPlayer() {
    _ensureEditablePreparation();
    if (game.players.length <= game.configuration.minPlayers) {
      throw StateError(
        'La partita deve avere almeno ${game.configuration.minPlayers} giocatori.',
      );
    }
    final lastPlayer = game.players.last;
    final existingTeams = game.teams;
    if (game.configuration.teamMode) {
      final sourceTeam = existingTeams.firstWhere(
        (team) => team.containsPlayer(lastPlayer.id),
        orElse: () => throw StateError(
          'Il giocatore da rimuovere non è assegnato a una squadra.',
        ),
      );
      if (sourceTeam.playerCount <= 1) {
        throw StateError('Non puoi svuotare una squadra: riassegna prima i giocatori.');
      }
    }
    var updated = game;
    for (final team in existingTeams) {
      updated = updated.removeTeam(team.id);
    }
    updated = updated.removePlayer(lastPlayer.id);
    if (updated.configuration.teamMode) {
      for (final team in existingTeams) {
        final remainingIds = team.playerIds.where((id) => id != lastPlayer.id).toList();
        if (remainingIds.isNotEmpty) {
          updated = updated.addTeam(GameTeam(
            id: team.id,
            name: team.name,
            playerIds: remainingIds,
            startingLife: updated.configuration.startingLife,
          ));
        }
      }
    }
    _game = updated;
    final newCount = updated.players.length;
    final validRotations = tableConfiguration.rotatedPlayers.where((index) => index < newCount).toSet();
    _tableConfiguration = TableConfiguration(
      playerCount: newCount,
      layout: tableConfiguration.layout,
      rotatedPlayers: validRotations,
    );
    _schedulePersistence();
    notifyListeners();
  }

  /// Sposta un giocatore tra le due squadre di una partita Custom.
  void moveCustomPlayerToTeam({
    required String playerId,
    required int teamIndex,
  }) {
    _ensureEditablePreparation();
    if ((game.format != GameFormat.custom &&
            game.format != GameFormat.casual) ||
        !game.configuration.teamMode ||
        game.teams.length != 2 ||
        teamIndex < 0 ||
        teamIndex > 1) {
      throw StateError(
        'Assegnazione squadre disponibile solo in Casual o Custom con due squadre attive.',
      );
    }
    final source = game.teams.firstWhere(
      (team) => team.containsPlayer(playerId),
      orElse: () => throw ArgumentError('Giocatore non assegnato a una squadra.'),
    );
    final target = game.teams[teamIndex];
    if (source.id == target.id) return;
    if (source.playerCount <= 1) {
      throw StateError('Ogni squadra deve avere almeno un giocatore.');
    }

    final memberships = game.teams.map((team) => team.playerIds.toList()).toList();
    memberships[game.teams.indexOf(source)].remove(playerId);
    memberships[teamIndex].add(playerId);

    var updated = game;
    for (final team in game.teams) {
      updated = updated.removeTeam(team.id);
    }
    for (var index = 0; index < 2; index++) {
      updated = updated.addTeam(GameTeam(
        id: 'custom-team-${index + 1}',
        name: 'Squadra ${index + 1}',
        playerIds: memberships[index],
        startingLife: game.configuration.startingLife,
      ));
    }
    _game = updated;
    _schedulePersistence();
    notifyListeners();
  }

  void _ensureEditablePreparation() {
    _ensureActive();

    if (!game.isPreparing) {
      throw StateError(
        'La partita può essere configurata solo prima dell’avvio.',
      );
    }

    if (game.format != GameFormat.casual && game.format != GameFormat.custom) {
      throw StateError(
        'Questa personalizzazione è disponibile solo per Casual e Custom.',
      );
    }
  }

  void startNewGame({
    required GameFormat format,
    required int playerCount,
  }) {
    _ensureActive();

    if (game.isInProgress) {
      _game = game.abandon(abandonedAt: DateTime.now());
      _schedulePersistence();
    }

    _createNewGame(
      format: format,
      playerCount: playerCount,
    );

    _schedulePersistence();
    notifyListeners();
  }

  void _createNewGame({
    required GameFormat format,
    required int playerCount,
  }) {
    var next = Game.create(
      id: 'game-${DateTime.now().microsecondsSinceEpoch}',
      format: format,
      createdAt: DateTime.now(),
    );

    _validatePlayerCount(
      playerCount: playerCount,
      configuration: next.configuration,
    );

    for (var i = 0; i < playerCount; i++) {
      final id = 'seat-${i + 1}';

      next = next.addPlayer(
        next.createPlayer(
          id: id,
          displayName: 'Giocatore ${i + 1}',
          teamId: format.isTwoHeadedGiant
              ? (i < 2 ? 'team-1' : 'team-2')
              : null,
          commanderIds: next.configuration.commanderEnabled
              ? ['commander-$id']
              : const [],
        ),
      );
    }

    if (format.isTwoHeadedGiant) {
      next = next.addTeam(
        GameTeam(
          id: 'team-1',
          name: 'Squadra 1',
          playerIds: const ['seat-1', 'seat-2'],
          startingLife: next.configuration.startingLife,
        ),
      );

      next = next.addTeam(
        GameTeam(
          id: 'team-2',
          name: 'Squadra 2',
          playerIds: const ['seat-3', 'seat-4'],
          startingLife: next.configuration.startingLife,
        ),
      );
    }

    _game = next.start(startedAt: DateTime.now());

    _tableConfiguration = TableConfiguration(
      playerCount: playerCount,
      layout: TableLayoutPreset.twoColumns,
    );

    _actions.clear();
    _undoEntries.clear();
  }

  void setTableLayout(TableLayoutPreset layout) {
    _ensureActive();

    _tableConfiguration = tableConfiguration.copyWith(layout: layout);
    _schedulePersistence();
    notifyListeners();
  }

  void togglePlayerRotation(int playerIndex) {
    _ensureActive();

    _tableConfiguration = tableConfiguration.togglePlayerRotation(
      playerIndex,
    );

    _schedulePersistence();
    notifyListeners();
  }

  void adjustLife(String playerId, int amount) {
    _ensureActive();

    final player = _playerById(playerId);
    final updated = game.adjustPlayerLife(playerId, amount);

    _commit(
      updated,
      type: GameActionType.life,
      playerId: playerId,
      playerName: player.displayName,
      amount: amount,
    );
  }

  void adjustPoison(String playerId, int amount) {
    _ensureActive();

    final player = _playerById(playerId);
    final updated = game.adjustPoisonCounters(playerId, amount);

    _commit(
      updated,
      type: GameActionType.poison,
      playerId: playerId,
      playerName: player.displayName,
      amount: amount,
    );
  }

  void addPoison(String playerId, int amount) {
    adjustPoison(playerId, amount);
  }

  void adjustCommanderDamage({
    required String playerId,
    required String commanderId,
    required int amount,
  }) {
    _ensureActive();

    final player = _playerById(playerId);

    final updated = game.adjustCommanderDamage(
      playerId: playerId,
      commanderId: commanderId,
      amount: amount,
    );

    _commit(
      updated,
      type: GameActionType.commanderDamage,
      playerId: playerId,
      playerName: player.displayName,
      sourceId: commanderId,
      amount: amount,
    );
  }

  void addCommanderDamage({
    required String playerId,
    required String commanderId,
    required int amount,
  }) {
    adjustCommanderDamage(
      playerId: playerId,
      commanderId: commanderId,
      amount: amount,
    );
  }

  void withdraw(String playerId) {
    _ensureActive();

    final player = _playerById(playerId);

    final updated = game.withdrawPlayer(
      playerId,
      withdrawnAt: DateTime.now(),
    );

    _commit(
      updated,
      type: GameActionType.withdrawal,
      playerId: playerId,
      playerName: player.displayName,
      amount: 0,
    );
  }

  void setPlayerCommanderCount({
    required String playerId,
    required int count,
  }) {
    _ensureActive();
    _game = game.setPlayerCommanderCount(
      playerId: playerId,
      count: count,
    );
    _schedulePersistence();
    notifyListeners();
  }

  /// Assegna l'identità Oracle della carta scelta a uno slot Commander.
  void setPlayerCommanderId({
    required String playerId,
    required int slot,
    required String oracleId,
  }) {
    _ensureActive();
    _game = game.setPlayerCommanderId(
      playerId: playerId,
      slot: slot,
      oracleId: oracleId,
    );
    _schedulePersistence();
    notifyListeners();
  }

  void updatePlayerProfile({
    required String gamePlayerId,
    required String? profileId,
    String? profileName,
  }) {
    _ensureActive();

    final updatedGame = game.updatePlayerProfile(
      gamePlayerId: gamePlayerId,
      profileId: profileId,
      profileName: profileName,
    );

    _game = updatedGame;

    // Mantiene l'associazione anche negli snapshot di Undo:
    // annullare una variazione di gioco non deve scollegare il profilo.
    for (var i = 0; i < _undoEntries.length; i++) {
      final entry = _undoEntries[i];

      _undoEntries[i] = GameUndoEntry(
        actionIndex: entry.actionIndex,
        gameBefore: entry.gameBefore.updatePlayerProfile(
          gamePlayerId: gamePlayerId,
          profileId: profileId,
          profileName: profileName,
        ),
      );
    }

    _schedulePersistence();
    notifyListeners();
  }

  bool undo() {
    _ensureActive();

    if (_undoEntries.isEmpty) return false;

    final entry = _undoEntries.removeLast();

    _game = entry.gameBefore;
    _actions[entry.actionIndex] = _actions[entry.actionIndex].markUndone(
      DateTime.now(),
    );

    _schedulePersistence();
    notifyListeners();
    return true;
  }

  Future<void> flushPersistence() => _pendingPersistence;

  GamePlayer _playerById(String playerId) {
    return game.players.firstWhere(
          (player) => player.id == playerId,
      orElse: () => throw ArgumentError('Player not found: $playerId'),
    );
  }

  void _commit(
      Game updatedGame, {
        required GameActionType type,
        required String playerId,
        required String playerName,
        required int amount,
        String? sourceId,
      }) {
    final previousGame = game;

    if (identical(previousGame, updatedGame)) return;

    final now = DateTime.now();

    final action = GameAction(
      id: 'action-${now.microsecondsSinceEpoch}-${_actions.length}',
      type: type,
      playerId: playerId,
      playerName: playerName,
      sourceId: sourceId,
      amount: amount,
      occurredAt: now,
    );

    _undoEntries.add(
      GameUndoEntry(
        actionIndex: _actions.length,
        gameBefore: previousGame,
      ),
    );

    _actions.add(action);
    _game = updatedGame;

    _schedulePersistence();
    notifyListeners();
  }

  void _schedulePersistence() {
    if (_disposed || _isShuttingDown) return;

    final repository = _repository;
    if (repository == null) return;

    final gameSnapshot = game;
    final actionsSnapshot = List<GameAction>.of(_actions);
    final undoSnapshot = List<GameUndoEntry>.of(_undoEntries);
    final tableSnapshot = tableConfiguration;

    final previousWrite = _pendingPersistence;

    final write = previousWrite
        .catchError((Object _) {
      // Un errore precedente non deve impedire i salvataggi successivi.
    })
        .then((_) {
      return repository.save(
        game: gameSnapshot,
        actions: actionsSnapshot,
        tableConfiguration: tableSnapshot,
        undoEntries: undoSnapshot,
      );
    });

    _pendingPersistence = write.then(
          (_) {
        _persistenceError = null;
      },
      onError: (Object error, StackTrace stackTrace) {
        _persistenceError = error;

        if (!_disposed) {
          notifyListeners();
        }

        Error.throwWithStackTrace(error, stackTrace);
      },
    );
  }

  Future<void> shutdown() {
    final existingShutdown = _shutdownFuture;
    if (existingShutdown != null) return existingShutdown;

    // Blocca immediatamente nuove modifiche e nuovi salvataggi.
    _isShuttingDown = true;
    return _shutdownFuture = _closeResources();
  }

  Future<void> _closeResources() async {
    try {
      await flushPersistence();
    } catch (_) {
      // Il problema è già registrato in persistenceError.
    } finally {
      final repository = _repository;
      _repository = null;

      if (repository != null) {
        await repository.close();
      }
    }
  }

  void _ensureActive() {
    if (_disposed) {
      throw StateError(
        'GameSessionController has already been disposed.',
      );
    }

    if (_isShuttingDown) {
      throw StateError(
        'GameSessionController is shutting down.',
      );
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
