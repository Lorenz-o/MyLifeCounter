import '../../../../generated/l10n/app_localizations.dart';
import '../../../../l10n/default_name_localizer.dart';
import 'game_preparation_panel.dart';
import 'diagnostics_screen.dart';
import 'dart:async';
import '../../../players/domain/player.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';


import '../../../../core/database/app_database.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../players/data/player_repository.dart';
import '../../../players/presentation/screens/players_screen.dart';
import '../../../statistics/presentation/screens/history_statistics_screen.dart';
import '../../data/game_session_repository.dart';
import '../../domain/game.dart';
import '../../domain/game_format.dart';
import '../../domain/game_player.dart';
import '../../domain/game_team.dart';
import '../../domain/table_configuration.dart';
import '../controllers/game_session_controller.dart';

class GameScreen extends StatefulWidget {
  final void Function(BuildContext, AppDatabase?) onOpenSettings;

  const GameScreen({super.key, required this.onOpenSettings});

  @override
  State<GameScreen> createState() => _GameScreenState();
}


class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  AppLocalizations get strings => AppLocalizations.of(context)!;
  GameSessionController? _controller;
  Object? _initializationError;
  PlayerRepository? _playerRepository;
  bool _showMainMenu = true;
  bool _gameRequiresAwake = false;
  bool? _screenAwakeEnabled;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initialize();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _syncScreenAwake();
  }

  void _syncScreenAwake() {
    final isForeground =
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    final shouldEnable = _gameRequiresAwake && isForeground;
    if (_screenAwakeEnabled == shouldEnable) return;

    _screenAwakeEnabled = shouldEnable;
    unawaited(
      WakelockPlus.toggle(enable: shouldEnable).catchError(
        (Object error, StackTrace stack) {
          _screenAwakeEnabled = null;
          unawaited(
            AppLogger.error('Could not update screen-awake state', error, stack),
          );
        },
      ),
    );
  }

  Future<void> _initialize() async {
    AppDatabase? database;

    try {
      database = await AppDatabase.open();

      final repository = GameSessionRepository(
        appDatabase: database,
      );

      final playerRepository = PlayerRepository(
        appDatabase: database,
      );

      final controller = await GameSessionController.initialize(
        repository: repository,
      );

      if (!mounted) {
        controller.dispose();
        await repository.close();
        return;
      }

      setState(() {
        _controller = controller;
        _playerRepository = playerRepository;
      });

    } catch (error, stack) {
      unawaited(AppLogger.error('Game screen initialization failed', error, stack));
      if (database != null) {
        await database.close();
      }

      if (!mounted) return;

      setState(() {
        _initializationError = error;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_screenAwakeEnabled == true) {
      unawaited(
        WakelockPlus.disable().catchError((Object error, StackTrace stack) {
          unawaited(AppLogger.error('Could not release screen wakelock', error, stack));
        }),
      );
    }
    final controller = _controller;

    if (controller != null) {
      controller.dispose();
      unawaited(controller.shutdown());
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final controller = _controller;

    if (_initializationError != null) {
      return Scaffold(
        backgroundColor: const Color(0xFF080F18),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Color(0xFFE78383),
                  size: 42,
                ),
                const SizedBox(height: 16),
                Text(
                  strings.dbInitError,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  strings.unexpectedError,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _initializationError = null;
                    });
                    _initialize();
                  },
                  child: Text(strings.retry),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (controller == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF080F18),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF63D8F5),
          ),
        ),
      );
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final game = controller.game;
        _gameRequiresAwake = !_showMainMenu && game.isInProgress;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _syncScreenAwake();
        });

        if (_showMainMenu) {
          return _MainMenu(
            onNewGame: () {
              _showNewGameDialog(
                replacingRecoveredSession: controller.hasRecoverableSession,
              );
            },
            onPlayers: _showPlayers,
            onHistory: _showHistoryStatistics,
            onSettings: () => widget.onOpenSettings(
              context,
              _playerRepository?.appDatabase,
            ),
            onDiagnostics: _openDiagnostics,
          );
        }

        return Scaffold(
          backgroundColor: const Color(0xFF080F18),
          body: SafeArea(
            child: Column(
              children: [
                _GameHeader(
                  game: game,
                  onNewGame: _showNewGameDialog,
                  onCancelGame: _confirmAbandonGame,
                  onTableSettings: _showTableSettings,
                  onPlayers: _showPlayers,
                  onHistory: _showHistoryStatistics,
                  onUndo: controller.undo,
                  onSettings: () => widget.onOpenSettings(
                    context,
                    _playerRepository?.appDatabase,
                  ),
                  canUndo: controller.canUndo,
                ),
                if (controller.persistenceError != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Color(0xFFE78383),
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            strings.saveGameError,
                            style: TextStyle(
                              color: Color(0xFFE78383),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: game.isPreparing
                      ? GamePreparationPanel(
                    game: game,
                    onStart: controller.startPreparedGame,
                    onStartingLifeChanged: (game.format == GameFormat.casual || game.format == GameFormat.custom)
                        ? controller.updateCasualStartingLife
                        : null,
                    onAddPlayer: (game.format == GameFormat.casual || game.format == GameFormat.custom)
                        ? controller.addCasualPlayer
                        : null,
                    onRemovePlayer: (game.format == GameFormat.casual || game.format == GameFormat.custom)
                        ? controller.removeCasualPlayer
                        : null,
                    onConfigureCustom:
                        (game.format == GameFormat.casual ||
                                game.format == GameFormat.custom)
                            ? () => _showCustomConfigurationDialog()
                            : null,
                    onCommanderCountChanged: (playerId, count) {
                      controller.setPlayerCommanderCount(
                        playerId: playerId,
                        count: count,
                      );
                    },
                    onManageProfile: (playerId) {
                      final selected = controller.game.players.firstWhere(
                        (candidate) => candidate.id == playerId,
                      );
                      _showProfileAssociationDialog(selected);
                    },
                    onTeamChanged: (game.format == GameFormat.custom ||
                            game.format == GameFormat.casual) &&
                            game.configuration.teamMode
                        ? (playerId, teamIndex) {
                            try {
                              controller.moveCustomPlayerToTeam(
                                playerId: playerId,
                                teamIndex: teamIndex,
                              );
                            } catch (error) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(_localizedGameError(error, strings))),
                              );
                            }
                          }
                        : null,
                    onCancel: () {
                      controller.cancelPreparedGame();
                      setState(() => _showMainMenu = true);
                    },
                  )
                      : game.isCompleted
                      ? _GameFinished(game: game)
                      : GamePlayerGrid(
                    game: game,
                    tableConfiguration: controller.tableConfiguration,
                    onLifeChanged: controller.adjustLife,
                    onOpenMenu: _showPlayerMenu,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openDiagnostics() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const DiagnosticsScreen(),
      ),
    );
  }

  void _showPlayerMenu(GamePlayer player, bool isRotated) {
    final controller = _controller;
    if (controller == null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF142235),
      builder: (sheetContext) {
        return RotatedBox(
          quarterTurns: isRotated ? 2 : 0,
          child: StatefulBuilder(
          builder: (context, setSheetState) {
            final currentGame = controller.game;

            final currentPlayer = currentGame.players.firstWhere(
                  (candidate) => candidate.id == player.id,
            );

            void refreshAfterCounterChange() {
              if (controller.game.isCompleted) {
                Navigator.pop(sheetContext);
              } else {
                setSheetState(() {});
              }
            }

            return _PlayerMenu(
              game: currentGame,
              player: currentPlayer,
              onAddPoison: (amount) {
                final team = currentPlayer.teamId == null
                    ? null
                    : currentGame.teams.firstWhere(
                        (candidate) => candidate.id == currentPlayer.teamId,
                      );
                final counterOwner = amount < 0 && team != null
                    ? currentGame.players.firstWhere(
                        (candidate) =>
                            team.containsPlayer(candidate.id) &&
                            candidate.poisonCounters > 0,
                        orElse: () => currentPlayer,
                      )
                    : currentPlayer;
                controller.addPoison(
                  counterOwner.id,
                  amount,
                );
                refreshAfterCounterChange();
              },
              onAddCommanderDamage: (commanderId, amount) {
                unawaited(
                  HapticFeedback.selectionClick().catchError((Object _) {}),
                );
                final team = currentPlayer.teamId == null
                    ? null
                    : currentGame.teams.firstWhere(
                        (candidate) => candidate.id == currentPlayer.teamId,
                      );
                final damageOwner = amount < 0 && team != null
                    ? currentGame.players.firstWhere(
                        (candidate) =>
                            team.containsPlayer(candidate.id) &&
                            (candidate.commanderDamageReceived[commanderId] ??
                                    0) >
                                0,
                        orElse: () => currentPlayer,
                      )
                    : currentPlayer;
                controller.addCommanderDamage(
                  playerId: damageOwner.id,
                  commanderId: commanderId,
                  amount: amount,
                );
                refreshAfterCounterChange();
              },
              onManageProfile: () {
                Navigator.pop(sheetContext);
                _showProfileAssociationDialog(currentPlayer);
              },
              onWithdraw: () {
                Navigator.pop(sheetContext);
                controller.withdraw(currentPlayer.id);
              },
            );
          },
          ),
        );
      },
    );
  }

  Future<void> _showProfileAssociationDialog(
      GamePlayer player,
      ) async {
    final controller = _controller;
    final repository = _playerRepository;

    if (controller == null || repository == null) return;

    List<Player> profiles;

    try {
      profiles = await repository.loadAll();
    } catch (error, stack) {
      unawaited(AppLogger.error('Loading player profiles failed', error, stack));
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.gameLoadProfilesError(strings.unexpectedError)),
        ),
      );
      return;
    }

    if (!mounted) return;

    String? selectedProfileId = player.playerId;

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(strings.profileFor(localizedPlayerName(player.displayName, strings))),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.profileAssociationHelp,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String?>(
                    initialValue: profiles.any(
                          (profile) => profile.id == selectedProfileId,
                    )
                        ? selectedProfileId
                        : null,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: strings.profileLabel,
                    ),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(strings.guest),
                      ),
                      ...profiles.map(
                            (profile) => DropdownMenuItem<String?>(
                          value: profile.id,
                          child: Text(profile.name),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setDialogState(() {
                        selectedProfileId = value;
                      });
                    },
                  ),
                  if (profiles.isEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      strings.noProfilesYet,
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: Text(strings.cancel),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(
                      dialogContext,
                      selectedProfileId ?? '',
                    );
                  },
                  child: Text(strings.confirm),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted || result == null) return;

    try {
      final selectedProfile = result.isEmpty
          ? null
          : profiles.firstWhere((profile) => profile.id == result);
      controller.updatePlayerProfile(
        gamePlayerId: player.id,
        profileId: selectedProfile?.id,
        profileName: selectedProfile?.name,
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _localizedGameError(error, strings),
          ),
        ),
      );
    }
  }

  Future<void> _showCustomConfigurationDialog() async {
    final controller = _controller;
    if (controller == null ||
        !controller.game.isPreparing ||
        (controller.game.format != GameFormat.custom &&
            controller.game.format != GameFormat.casual)) {
      return;
    }

    final current = controller.game.configuration;
    final life = TextEditingController(text: current.startingLife.toString());
    final minimum = TextEditingController(text: current.minPlayers.toString());
    final maximum = TextEditingController(text: current.maxPlayers.toString());
    final rules = TextEditingController(text: current.customRules.join('\n'));
    var teamMode = current.teamMode;
    var sharedLife = current.sharedTeamLife;
    var commander = current.commanderEnabled;

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(
              controller.game.format == GameFormat.casual
                  ? strings.casualConfiguration
                  : strings.customConfiguration,
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: life,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: strings.startingLife),
                  ),
                  Row(children: [
                    Expanded(child: TextField(
                      controller: minimum,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: strings.minPlayers),
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: TextField(
                      controller: maximum,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: strings.maxPlayers),
                    )),
                  ]),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(strings.teamMode),
                    value: teamMode,
                    onChanged: (value) => setDialogState(() {
                      teamMode = value;
                      if (!value) sharedLife = false;
                    }),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(strings.sharedLife),
                    value: sharedLife,
                    onChanged: teamMode
                        ? (value) => setDialogState(() => sharedLife = value)
                        : null,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(strings.commanderPoisonRules),
                    value: commander,
                    onChanged: (value) => setDialogState(() => commander = value),
                  ),
                  TextField(
                    controller: rules,
                    minLines: 2,
                    maxLines: 5,
                    decoration: InputDecoration(
                      labelText: strings.customRules,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(strings.cancel),
              ),
              FilledButton(
                onPressed: () {
                  final startingLife = int.tryParse(life.text.trim());
                  final minPlayers = int.tryParse(minimum.text.trim());
                  final maxPlayers = int.tryParse(maximum.text.trim());
                  if (startingLife == null || minPlayers == null ||
                      maxPlayers == null || startingLife < 1 ||
                      minPlayers < 2 || maxPlayers > 6 ||
                      minPlayers > maxPlayers ||
                      controller.game.players.length > maxPlayers ||
                      controller.game.players.length < minPlayers) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(
                        strings.invalidConfigValues,
                      )),
                    );
                    return;
                  }
                  try {
                    controller.updatePreparedConfiguration(
                      startingLife: startingLife,
                      minPlayers: minPlayers,
                      maxPlayers: maxPlayers,
                      teamMode: teamMode,
                      sharedTeamLife: sharedLife,
                      commanderEnabled: commander,
                      customRules: rules.text
                          .split('\n')
                          .map((rule) => rule.trim())
                          .where((rule) => rule.isNotEmpty)
                          .toList(),
                    );
                    Navigator.pop(dialogContext);
                  } catch (error) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(_localizedGameError(error, strings))),
                    );
                  }
                },
                child: Text(strings.saveConfig),
              ),
            ],
          ),
        ),
      );
    } finally {
      life.dispose();
      minimum.dispose();
      maximum.dispose();
      rules.dispose();
    }
  }

  Future<void> _confirmAbandonGame() async {
    final controller = _controller;
    if (controller == null || !controller.game.isInProgress) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.cancelGameQuestion),
        content: Text(strings.cancelGameHelp),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.continuePlaying),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.cancelGame),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;
    controller.abandonCurrentGame();
    setState(() => _showMainMenu = true);
  }

  void _showNewGameDialog({
    bool replacingRecoveredSession = false,
  }) {
    final controller = _controller;
    if (controller == null) return;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF142235),
      builder: (sheetContext) {
        return _NewGameSheet(
          onStart: (format, count) {
            if (replacingRecoveredSession) {
              controller.discardRecoveredSessionAndPrepareNewGame(
                format: format,
                playerCount: count,
              );
            } else {
              controller.prepareNewGame(
                format: format,
                playerCount: count,
              );
            }

            Navigator.pop(sheetContext);
            if (mounted) setState(() => _showMainMenu = false);
          },
        );
      },
    );
  }

  void _showTableSettings() {
    final controller = _controller;
    if (controller == null) return;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF142235),
      builder: (sheetContext) {
        return _TableLayoutSheet(
          selectedLayout: controller.tableConfiguration.layout,
          onLayoutChanged: (layout) {
            controller.setTableLayout(layout);
            Navigator.pop(sheetContext);
          },
        );
      },
    );
  }

  void _showHistoryStatistics() {
    final repository = _playerRepository;
    if (repository == null) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HistoryStatisticsScreen(
          repository: GameSessionRepository(
            appDatabase: repository.appDatabase,
          ),
        ),
      ),
    );
  }

  void _showPlayers() {
    final repository = _playerRepository;
    if (repository == null) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlayersScreen(repository: repository),
      ),
    );
  }
}

class _MainMenu extends StatelessWidget {
  final VoidCallback onNewGame;
  final VoidCallback onPlayers;
  final VoidCallback onHistory;
  final VoidCallback onSettings;
  final VoidCallback onDiagnostics;

  const _MainMenu({
    required this.onNewGame,
    required this.onPlayers,
    required this.onHistory,
    required this.onSettings,
    required this.onDiagnostics,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF080F18),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'MY LIFE COUNTER',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF63D8F5),
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'MAGIC: THE GATHERING',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF8199AD),
                      fontSize: 12,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 44),
                  FilledButton.icon(
                    onPressed: onNewGame,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(strings.newGame.toUpperCase()),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF63D8F5),
                      foregroundColor: const Color(0xFF081522),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: onPlayers,
                    icon: const Icon(Icons.people_alt_outlined),
                    label: Text(strings.playerProfiles),
                  ),
                  OutlinedButton.icon(
                    onPressed: onHistory,
                    icon: const Icon(Icons.query_stats),
                    label: Text(strings.historyAndStatistics),
                  ),
                  OutlinedButton.icon(
                    onPressed: onSettings,
                    icon: const Icon(Icons.settings_outlined),
                    label: Text(strings.settings),
                  ),
                  OutlinedButton.icon(
                    onPressed: onDiagnostics,
                    icon: const Icon(Icons.bug_report_outlined),
                    label: const Text('Diagnostica e log'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GameHeader extends StatelessWidget {
  final Game game;
  final VoidCallback onNewGame;
  final VoidCallback onCancelGame;
  final VoidCallback onTableSettings;
  final VoidCallback onPlayers;
  final VoidCallback onHistory;
  final VoidCallback onUndo;
  final VoidCallback onSettings;
  final bool canUndo;

  const _GameHeader({
    required this.game,
    required this.onNewGame,
    required this.onCancelGame,
    required this.onTableSettings,
    required this.onPlayers,
    required this.onHistory,
    required this.onUndo,
    required this.onSettings,
    required this.canUndo,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;

        final brand = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'MY LIFE COUNTER',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: const Color(0xFF63D8F5),
                fontSize: compact ? 15 : 17,
                fontWeight: FontWeight.bold,
                letterSpacing: compact ? 1.4 : 2,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'MAGIC: THE GATHERING',
              maxLines: 1,
              style: TextStyle(
                color: Color(0xFF8199AD),
                fontSize: 10,
                letterSpacing: 1.5,
              ),
            ),
          ],
        );

        final format = Text(
          _formatName(game.format, strings),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: compact ? TextAlign.start : TextAlign.end,
          style: const TextStyle(
            color: Color(0xFFB8D7E8),
            fontWeight: FontWeight.w600,
          ),
        );

        final actions = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (game.isInProgress)
              IconButton(
                visualDensity: compact
                    ? VisualDensity.compact
                    : VisualDensity.standard,
                tooltip: strings.cancelGameTooltip,
                onPressed: onCancelGame,
                icon: const Icon(
                  Icons.stop_circle_outlined,
                  color: Color(0xFFE78383),
                ),
              ),
            if (!game.isPreparing)
              IconButton(
                visualDensity: compact
                    ? VisualDensity.compact
                    : VisualDensity.standard,
                tooltip: strings.settings,
                onPressed: onSettings,
                icon: const Icon(
                  Icons.settings_outlined,
                  color: Color(0xFF80B8D0),
                ),
              ),
            if (!game.isPreparing)
              IconButton(
                visualDensity: compact
                    ? VisualDensity.compact
                    : VisualDensity.standard,
                tooltip: strings.undoLastAction,
                onPressed: canUndo ? onUndo : null,
                icon: const Icon(
                  Icons.undo_rounded,
                  color: Color(0xFF63D8F5),
                ),
              ),
            IconButton(
              visualDensity: compact
                  ? VisualDensity.compact
                  : VisualDensity.standard,
              tooltip: AppLocalizations.of(context)!.tableLayout,
              onPressed: onTableSettings,
              icon: const Icon(
                Icons.grid_view_rounded,
                color: Color(0xFF80B8D0),
              ),
            ),
            IconButton(
              visualDensity: compact
                  ? VisualDensity.compact
                  : VisualDensity.standard,
              tooltip: AppLocalizations.of(context)!.historyAndStatistics,
              onPressed: onHistory,
              icon: const Icon(
                Icons.query_stats,
                color: Color(0xFF80B8D0),
              ),
            ),
            IconButton(
              visualDensity: compact
                  ? VisualDensity.compact
                  : VisualDensity.standard,
              tooltip: AppLocalizations.of(context)!.playerProfiles,
              onPressed: onPlayers,
              icon: const Icon(
                Icons.people_alt_outlined,
                color: Color(0xFF80B8D0),
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: onNewGame,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(strings.newGame),
              style: FilledButton.styleFrom(
                foregroundColor: const Color(0xFF63D8F5),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 9 : 12,
                ),
              ),
            ),
          ],
        );

        if (compact) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(child: brand),
                    const SizedBox(width: 8),
                    Flexible(child: format),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (!game.isPreparing)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: strings.undoLastAction,
                        onPressed: canUndo ? onUndo : null,
                        icon: const Icon(Icons.undo_rounded,
                            color: Color(0xFF63D8F5)),
                      ),
                    PopupMenuButton<int>(
                      tooltip: strings.settings,
                      icon: const Icon(Icons.more_horiz,
                          color: Color(0xFF80B8D0)),
                      onSelected: (value) {
                        if (value == 0) {
                          onSettings();
                        } else if (value == 1) {
                          onTableSettings();
                        } else if (value == 2) {
                          onHistory();
                        } else if (value == 3) {
                          onPlayers();
                        } else if (value == 4) {
                          onCancelGame();
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(value: 0, child: Text(strings.settings)),
                        if (game.format == GameFormat.commander)
                          PopupMenuItem(value: 1, child: Text(strings.tableLayout)),
                        PopupMenuItem(value: 2, child: Text(strings.historyAndStatistics)),
                        PopupMenuItem(value: 3, child: Text(strings.playerProfiles)),
                        if (game.isInProgress)
                          PopupMenuItem(value: 4, child: Text(strings.cancelGameTooltip)),
                      ],
                    ),
                    const SizedBox(width: 4),
                    FilledButton.tonalIcon(
                      onPressed: onNewGame,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(strings.newGame),
                      style: FilledButton.styleFrom(
                        foregroundColor: const Color(0xFF63D8F5),
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
          child: Row(
            children: [
              Expanded(child: brand),
              const SizedBox(width: 8),
              Flexible(child: format),
              const SizedBox(width: 4),
              actions,
            ],
          ),
        );
      },
    );
  }
}

class GamePlayerGrid extends StatelessWidget {
  final Game game;
  final TableConfiguration tableConfiguration;
  final void Function(String playerId, int amount) onLifeChanged;
  final void Function(GamePlayer player, bool isRotated) onOpenMenu;

  const GamePlayerGrid({
    super.key,
    required this.game,
    required this.tableConfiguration,
    required this.onLifeChanged,
    required this.onOpenMenu,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final players = game.players;
    if (players.isEmpty) {
      return Center(
        child: Text(strings.noPlayer, style: const TextStyle(color: Colors.white70)),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final count = players.length;
        const gap = 8.0;
        final ordered = List<GamePlayer>.from(players);
        final isTwoHeadedGiant = game.format.isTwoHeadedGiant &&
            game.teams.length == 2 &&
            game.teams.every((team) => team.playerIds.length == 2);

        if (isTwoHeadedGiant) {
          final firstTeam = game.teams[0];
          final secondTeam = game.teams[1];
          GamePlayer member(String id) => players.firstWhere((p) => p.id == id);
          ordered
            ..clear()
            ..addAll([
              member(firstTeam.playerIds[0]),
              member(firstTeam.playerIds[1]),
              member(secondTeam.playerIds[0]),
              member(secondTeam.playerIds[1]),
            ]);
        }

        // Commander seating presets inspired by LifeTap's table arrangements.
        // Each inner list is one physical side/row of the table.
        List<int> rowSizes;
        if (count <= 2 || isTwoHeadedGiant || game.format != GameFormat.commander) {
          rowSizes = count == 2 ? [1, 1] : [ (count / 2).ceil(), count ~/ 2 ];
        } else if (constraints.maxHeight < 500 && count >= 4) {
          // In landscape, keep the table to two rows so each player panel
          // retains enough height for life, name and commander counters.
          final firstRow = (count / 2).ceil();
          rowSizes = [firstRow, count - firstRow];
        } else {
          switch (count) {
            case 3:
              rowSizes = switch (tableConfiguration.layout) {
                TableLayoutPreset.oneColumn => [1, 2],
                TableLayoutPreset.twoColumns => [2, 1],
                TableLayoutPreset.threeColumns => [1, 1, 1],
              };
            case 4:
              rowSizes = switch (tableConfiguration.layout) {
                TableLayoutPreset.oneColumn => [2, 2],
                TableLayoutPreset.twoColumns => [1, 2, 1],
                TableLayoutPreset.threeColumns => [1, 1, 1, 1],
              };
            case 5:
              rowSizes = switch (tableConfiguration.layout) {
                TableLayoutPreset.oneColumn => [1, 2, 2],
                TableLayoutPreset.twoColumns => [2, 1, 2],
                TableLayoutPreset.threeColumns => [2, 2, 1],
              };
            default:
              rowSizes = switch (tableConfiguration.layout) {
                TableLayoutPreset.oneColumn => [2, 2, 2],
                TableLayoutPreset.twoColumns => [1, 2, 2, 1],
                TableLayoutPreset.threeColumns => [3, 3],
              };
          }
        }

        final rows = <List<GamePlayer>>[];
        var offset = 0;
        for (final size in rowSizes) {
          if (offset >= ordered.length) break;
          final end = (offset + size).clamp(0, ordered.length);
          rows.add(ordered.sublist(offset, end));
          offset = end;
        }
        if (offset < ordered.length) {
          if (rows.isEmpty) {
            rows.add(ordered.sublist(offset));
          } else {
            rows.last.addAll(ordered.sublist(offset));
          }
        }

        Widget panelFor(GamePlayer player, bool rotate) {
          final team = player.teamId == null
              ? null
              : game.teams.where((t) => t.id == player.teamId).firstOrNull;
          return Expanded(
            child: RotatedBox(
              quarterTurns: rotate ? 2 : 0,
              child: GamePlayerPanel(
                key: ValueKey(player.id),
                game: game,
                player: player,
                team: team,
                isRotated: rotate,
                onLifeChanged: (amount) => onLifeChanged(player.id, amount),
                onOpenMenu: () => onOpenMenu(player, rotate),
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              for (var rowIndex = 0; rowIndex < rows.length; rowIndex++) ...[
                if (rowIndex > 0) const SizedBox(height: gap),
                Expanded(
                  child: Row(
                    children: [
                      for (var columnIndex = 0;
                          columnIndex < rows[rowIndex].length;
                          columnIndex++) ...[
                        if (columnIndex > 0) const SizedBox(width: gap),
                        panelFor(
                          rows[rowIndex][columnIndex],
                          rowIndex.isEven && count > 1,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class GamePlayerPanel extends StatelessWidget {
  final Game game;
  final GamePlayer player;
  final GameTeam? team;
  final bool isRotated;
  final ValueChanged<int> onLifeChanged;
  final VoidCallback onOpenMenu;

  const GamePlayerPanel({
    super.key,
    required this.game,
    required this.player,
    required this.team,
    required this.isRotated,
    required this.onLifeChanged,
    required this.onOpenMenu,
  });

  void _changeLife(int amount, {bool longPress = false}) {
    unawaited(
      (longPress
              ? HapticFeedback.mediumImpact()
              : HapticFeedback.selectionClick())
          .catchError((Object _) {}),
    );
    onLifeChanged(amount);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final sharedLife = game.usesSharedTeamLife && team != null;
    final life = sharedLife ? team!.life : player.life;
    final lifeDelta = life - game.configuration.startingLife;

    final sharedPoison = game.usesSharedTeamPoison && team != null;
    final poison = sharedPoison
        ? team!.poisonCountersFor(game.players)
        : player.poisonCounters;

    final eliminated = player.isOutOfGame ||
        player.eliminationReason != null ||
        (sharedLife &&
            ((team?.isEliminated ?? false) ||
                (sharedPoison &&
                    poison >= Game.twoHeadedGiantPoisonThreshold)));

    final commanderDamageValues =
        game.format == GameFormat.twoHeadedGiantCommander && team != null
        ? game.commanderDamageForTeam(team!.id).values
        : player.commanderDamageReceived.values;
    final maxCommanderDamage = commanderDamageValues.fold(
      0,
      (maximum, damage) => damage > maximum ? damage : maximum,
    );

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF142235),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: eliminated
              ? const Color(0xFF8C4651)
              : const Color(0xFF31536B),
          width: 1.3,
        ),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  localizedPlayerName(player.displayName, strings).toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFB5D0E0),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: strings.playerMenu,
                onPressed: onOpenMenu,
                icon: const Icon(
                  Icons.more_vert,
                  color: Color(0xFF63D8F5),
                ),
              ),
            ],
          ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      eliminated ? strings.eliminated : '$life',
                      style: TextStyle(
                        color: eliminated
                            ? const Color(0xFFE78383)
                            : Colors.white,
                        fontSize: 76,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                if (!eliminated && lifeDelta != 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: lifeDelta > 0
                              ? const Color(0xFF214936)
                              : const Color(0xFF4A2933),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          child: Text(
                            '${lifeDelta > 0 ? '+' : ''}$lifeDelta',
                            style: TextStyle(
                              color: lifeDelta > 0
                                  ? const Color(0xFF9BE0A7)
                                  : const Color(0xFFFFA1A1),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _LifeButton(
                  symbol: '−',
                  enabled: true,
                  onTap: () => _changeLife(-1),
                  onLongPress: () => _changeLife(-10, longPress: true),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _LifeButton(
                  symbol: '+',
                  enabled: true,
                  onTap: () => _changeLife(1),
                  onLongPress: () => _changeLife(10, longPress: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (game.configuration.commanderEnabled ||
                  game.usesSharedTeamPoison)
                _CounterLabel(
                  icon: Icons.coronavirus_outlined,
                  value: '$poison',
                  tooltip: game.usesSharedTeamPoison
                      ? strings.teamPoisonCounters
                      : strings.poisonCounters,
                ),
              if (!player.isOutOfGame && game.usesCommanderDamage) ...[
                const SizedBox(width: 12),
                _CounterLabel(
                  icon: Icons.shield_outlined,
                  value: '$maxCommanderDamage',
                  tooltip: game.format == GameFormat.twoHeadedGiantCommander
                      ? strings.teamCommanderDamageTooltip
                      : strings.commanderDamageTooltip,
                ),
              ],
              const Spacer(),
              if (eliminated)
                Text(
                  strings.eliminated,
                  style: TextStyle(
                    color: Color(0xFFE78383),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LifeButton extends StatelessWidget {
  final String symbol;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final bool enabled;

  const _LifeButton({
    required this.symbol,
    required this.onTap,
    required this.onLongPress,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      onLongPress: enabled ? onLongPress : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        decoration: BoxDecoration(
          color: enabled
              ? const Color(0xFF203B52)
              : const Color(0xFF182A3A),
          borderRadius: BorderRadius.circular(13),
        ),
        alignment: Alignment.center,
        child: Text(
          symbol,
          style: TextStyle(
            color: enabled
                ? const Color(0xFF63D8F5)
                : const Color(0xFF617789),
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _CounterLabel extends StatelessWidget {
  final IconData icon;
  final String value;
  final String tooltip;

  const _CounterLabel({
    required this.icon,
    required this.value,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: const Color(0xFF80B8D0),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFB5D0E0),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}


class _PlayerMenu extends StatelessWidget {
  final Game game;
  final GamePlayer player;
  final ValueChanged<int> onAddPoison;
  final void Function(String commanderId, int amount)
  onAddCommanderDamage;
  final VoidCallback onManageProfile;
  final VoidCallback onWithdraw;

  const _PlayerMenu({
    required this.game,
    required this.player,
    required this.onAddPoison,
    required this.onAddCommanderDamage,
    required this.onManageProfile,
    required this.onWithdraw,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final opponents = game.opponentsOf(player.id).where(
          (candidate) =>
      !candidate.isOutOfGame &&
          candidate.commanderIds.isNotEmpty,
    );

    final poison = game.usesSharedTeamPoison && player.teamId != null
        ? game.teams
        .firstWhere((team) => team.id == player.teamId)
        .poisonCountersFor(game.players)
        : player.poisonCounters;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              localizedPlayerName(player.displayName, strings),
              style: const TextStyle(
                color: Color(0xFF63D8F5),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
            if (player.isOutOfGame)
              Text(
                strings.playerOut,
                style: TextStyle(color: Colors.white54),
              ),
            if (!player.isOutOfGame &&
                (game.configuration.commanderEnabled ||
                    game.usesSharedTeamPoison)) ...[
              Text(
                strings.poisonCounters,
                style: TextStyle(
                  color: Color(0xFFB5D0E0),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                game.usesSharedTeamPoison
                    ? strings.teamTotal('$poison')
                    : strings.total('$poison'),
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              _CounterStepper(
                label: game.usesSharedTeamPoison
                    ? strings.teamPoison
                    : strings.poison,
                value: poison,
                onDecrease: () => onAddPoison(-1),
                onIncrease: () => onAddPoison(1),
              ),
              const SizedBox(height: 20),
            ],
            if (game.usesCommanderDamage) ...[
              Text(
                strings.commanderDamage,
                style: TextStyle(
                  color: Color(0xFFB5D0E0),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              for (final opponent in opponents)
                for (var index = 0;
                    index < opponent.commanderIds.length;
                    index++)
                  _CounterStepper(
                    label: opponent.commanderIds.length == 1
                        ? localizedPlayerName(opponent.displayName, strings)
                        : strings.commanderNumber(localizedPlayerName(opponent.displayName, strings), index + 1),
                    value: game.format == GameFormat.twoHeadedGiantCommander &&
                            player.teamId != null
                        ? game.commanderDamageForTeam(player.teamId!)[
                                opponent.commanderIds[index]] ??
                            0
                        : player.commanderDamageReceived[
                                opponent.commanderIds[index]] ??
                            0,
                    onDecrease: () {
                      onAddCommanderDamage(opponent.commanderIds[index], -1);
                    },
                    onIncrease: () {
                      onAddCommanderDamage(opponent.commanderIds[index], 1);
                    },
                  ),
              if (opponents.isEmpty)
                Text(
                  strings.noOpponentCommander,
                  style: TextStyle(color: Colors.white54),
                ),
              const SizedBox(height: 18),
            ],
            const Divider(color: Color(0xFF31536B)),
            _MenuAction(
              label: strings.linkProfile,
              icon: Icons.person_outline,
              onPressed: onManageProfile,
            ),
            if (!player.isOutOfGame)
              _MenuAction(
              label: strings.withdrawPlayer,
              icon: Icons.exit_to_app,
              color: const Color(0xFFE78383),
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(strings.withdrawConfirm),
                    content: Text(
                      strings.withdrawPlayerMessage(localizedPlayerName(player.displayName, strings)),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: Text(strings.cancel),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          onWithdraw();
                        },
                        child: Text(strings.confirm),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterStepper extends StatelessWidget {
  final String label;
  final int value;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _CounterStepper({
    required this.label,
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFFB5D0E0)),
            ),
          ),
          IconButton(
            tooltip: strings.decrease,
            visualDensity: VisualDensity.compact,
            onPressed: value > 0 ? onDecrease : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          SizedBox(
            width: 32,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            tooltip: strings.increase,
            visualDensity: VisualDensity.compact,
            onPressed: onIncrease,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}

class _MenuAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;

  const _MenuAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color = const Color(0xFFB5D0E0),
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(label, style: TextStyle(color: color)),
      onTap: onPressed,
    );
  }
}

class _NewGameSheet extends StatefulWidget {
  final void Function(GameFormat format, int playerCount) onStart;

  const _NewGameSheet({required this.onStart});

  @override
  State<_NewGameSheet> createState() => _NewGameSheetState();
}

class _NewGameSheetState extends State<_NewGameSheet> {
  GameFormat _format = GameFormat.commander;
  int _playerCount = 4;

  int get _minimumPlayers => 2;

  int get _maximumPlayers {
    switch (_format) {
      case GameFormat.standard:
      case GameFormat.pioneer:
      case GameFormat.modern:
      case GameFormat.legacy:
      case GameFormat.vintage:
      case GameFormat.pauper:
      case GameFormat.brawl:
      case GameFormat.duelCommander:
      case GameFormat.draft:
      case GameFormat.sealed:
        return 2;

      case GameFormat.twoHeadedGiant:
      case GameFormat.twoHeadedGiantCommander:
        return 4;

      case GameFormat.commander:
      case GameFormat.casual:
      case GameFormat.custom:
        return 6;
    }
  }

  void _changeFormat(GameFormat format) {
    setState(() {
      _format = format;

      if (format.isTwoHeadedGiant) {
        _playerCount = 4;
      } else {
        _playerCount =
            _playerCount.clamp(_minimumPlayers, _maximumPlayers);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.newGameHeading,
              style: TextStyle(
                color: Color(0xFF63D8F5),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<GameFormat>(
              initialValue: _format,
              decoration: InputDecoration(labelText: strings.formatLabel),
              items: GameFormat.values.map((format) {
                return DropdownMenuItem(
                  value: format,
                  child: Text(_formatName(format, strings)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) _changeFormat(value);
              },
            ),
            const SizedBox(height: 18),
            if (_format.isTwoHeadedGiant)
              Text(
                _format == GameFormat.twoHeadedGiantCommander
                    ? strings.twoHeadedGiantCommanderDescription
                    : strings.twoHeadedGiantDescription,
                style: const TextStyle(color: Color(0xFFB5D0E0)),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.playerCount,
                      style: TextStyle(color: Color(0xFFB5D0E0)),
                    ),
                  ),
                  IconButton(
                    tooltip: strings.removePlayer,
                    onPressed: _playerCount > _minimumPlayers
                        ? () => setState(() => _playerCount--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Text(
                    '$_playerCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                  IconButton(
                    tooltip: strings.addPlayer,
                    onPressed: _playerCount < _maximumPlayers
                        ? () => setState(() => _playerCount++)
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => widget.onStart(_format, _playerCount),
                child: Text(strings.continuePreparation),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}

class _TableLayoutSheet extends StatelessWidget {
  final TableLayoutPreset selectedLayout;
  final ValueChanged<TableLayoutPreset> onLayoutChanged;

  const _TableLayoutSheet({
    required this.selectedLayout,
    required this.onLayoutChanged,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.tableLayoutHeading,
              style: const TextStyle(color: Color(0xFF63D8F5),
                fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Scegli come distribuire i posti attorno al tavolo.',
              style: TextStyle(color: Color(0xFF9CB3C5))),
            const SizedBox(height: 12),
            RadioGroup<TableLayoutPreset>(
              groupValue: selectedLayout,
              onChanged: (value) {
                if (value != null) onLayoutChanged(value);
              },
              child: Column(children: [
                RadioListTile<TableLayoutPreset>(
                  value: TableLayoutPreset.oneColumn,
                  title: const Text('Tavolo compatto'),
                  subtitle: const Text('Posti distribuiti sui due lati'),
                  activeColor: Color(0xFF63D8F5)),
                RadioListTile<TableLayoutPreset>(
                  value: TableLayoutPreset.twoColumns,
                  title: const Text('Tavolo bilanciato'),
                  subtitle: const Text('Distribuzione simmetrica attorno al tavolo'),
                  activeColor: Color(0xFF63D8F5)),
                RadioListTile<TableLayoutPreset>(
                  value: TableLayoutPreset.threeColumns,
                  title: const Text('Tavolo ampio'),
                  subtitle: const Text('Più spazio tra le postazioni'),
                  activeColor: Color(0xFF63D8F5)),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameFinished extends StatelessWidget {
  final Game game;

  const _GameFinished({required this.game});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.emoji_events_outlined,
              color: Color(0xFF63D8F5),
              size: 52,
            ),
            const SizedBox(height: 16),
            Text(
              strings.gameFinished,
              style: TextStyle(
                color: Color(0xFF63D8F5),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            for (final entry in game.placements.entries)
              Text(
                '${entry.value}° — '
                    '${localizedPlayerName(game.players.firstWhere((p) => p.id == entry.key).displayName, strings)}',
                style: const TextStyle(color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }
}

String _formatName(GameFormat format, AppLocalizations strings) {
  switch (format) {
    case GameFormat.commander:
      return 'Commander';
    case GameFormat.standard:
      return 'Standard';
    case GameFormat.pioneer:
      return 'Pioneer';
    case GameFormat.modern:
      return 'Modern';
    case GameFormat.legacy:
      return 'Legacy';
    case GameFormat.vintage:
      return 'Vintage';
    case GameFormat.pauper:
      return 'Pauper';
    case GameFormat.brawl:
      return 'Brawl';
    case GameFormat.twoHeadedGiant:
      return 'Two-Headed Giant';
    case GameFormat.draft:
      return 'Draft';
    case GameFormat.sealed:
      return 'Sealed';
    case GameFormat.casual:
      return strings.casualFormat;
    case GameFormat.custom:
      return strings.customFormat;
    case GameFormat.duelCommander:
      return 'Duel Commander';
    case GameFormat.twoHeadedGiantCommander:
      return 'Two-Headed Giant Commander';
  }
}

String _localizedGameError(Object error, AppLocalizations strings) {
  final message = error.toString();
  if (message.contains('Il formato non prevede i Commander')) {
    return strings.commanderNotEnabledError;
  }
  if (message.contains('The same Commander card cannot occupy both slots')) {
    return strings.duplicateCommanderError;
  }
  if (message.contains('already assigned to another player')) {
    return strings.profileAlreadyAssignedError;
  }
  if (message.contains('Player profiles can only be edited')) {
    return strings.profileEditUnavailableError;
  }
  if (message.contains('Player is no longer active') ||
      message.contains('Eliminated player cannot withdraw')) {
    return strings.playerNotActiveError;
  }
  if (message.contains('Player has already withdrawn')) {
    return strings.playerAlreadyWithdrawnError;
  }
  if (message.contains('The game is not in preparation')) {
    return strings.gameNotPreparingError;
  }
  if (message.contains('There is no game in progress to abandon')) {
    return strings.gameNotInProgressError;
  }
  if (message.contains('Only a game preparation can be cancelled')) {
    return strings.cancelPreparationOnlyError;
  }
  if (message.contains('Team mode requires exactly two teams')) {
    return strings.teamsRequireTwoError;
  }
  if (message.contains('A team cannot be left empty')) {
    return strings.cannotRemoveLastTeamPlayerError;
  }
  if (message.contains('Team assignment is available only')) {
    return strings.teamAssignmentUnavailableError;
  }
  if (message.contains('This player is not assigned to a team') ||
      message.contains('The player to remove is not assigned to a team')) {
    return strings.playerNotInTeamError;
  }
  if (message.contains('Each team must have at least one player')) {
    return strings.eachTeamNeedsPlayerError;
  }
  if (message.contains('The game can only be configured before it starts')) {
    return strings.gameCanOnlyConfigureBeforeStartError;
  }
  if (message.contains('This customization is available only')) {
    return strings.customizationOnlyCasualCustomError;
  }
  if (message.contains('The recovered session cannot be restored')) {
    return strings.recoveredSessionNotRestorableError;
  }
  if (message.contains('Advanced configuration is available only')) {
    return strings.advancedConfigurationOnlyError;
  }
  if (message.contains('The maximum number of players has been reached')) {
    final match = RegExp(r'The maximum number of players has been reached \((\d+)\)').firstMatch(message);
    return strings.maxPlayersReachedError(int.tryParse(match?.group(1) ?? '') ?? 0);
  }
  if (message.contains('The game must have at least')) {
    final match = RegExp(r'The game must have at least (\d+) players').firstMatch(message);
    return strings.minPlayersRequiredError(int.tryParse(match?.group(1) ?? '') ?? 0);
  }
  if (message.contains('The number of players must be between')) {
    final match = RegExp(r'between (\d+) and (\d+)').firstMatch(message);
    return strings.playerCountRangeError(
      int.tryParse(match?.group(1) ?? '') ?? 0,
      int.tryParse(match?.group(2) ?? '') ?? 0,
    );
  }
  if (message.contains('The configuration for format')) {
    return strings.formatConfigurationLockedError;
  }
  if (message.contains('Current player count exceeds the new maximum')) {
    return strings.currentPlayersExceedMaximumError;
  }
  if (message.contains('Two-Headed Giant requires four players')) {
    return strings.twoHeadedGiantConfigurationError;
  }
  if (message.contains('Every player must be assigned to a team before starting')) {
    return strings.allPlayersNeedTeamError;
  }
  if (message.contains('I danni Commander non sono previsti in questo formato')) {
    return strings.commanderDamageUnavailableError;
  }
  return strings.unexpectedError;
}
