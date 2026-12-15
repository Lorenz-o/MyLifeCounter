import 'package:material_ui/material_ui.dart';

import '../../domain/game_team.dart';
import '../../domain/game.dart';
import '../../domain/game_format.dart';
import '../../domain/game_player.dart';
import '../../domain/table_configuration.dart';
import '../controllers/game_session_controller.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameSessionController _controller;

  @override
  void initState() {
    super.initState();
    _controller = GameSessionController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final game = _controller.game;

        return Scaffold(
          backgroundColor: const Color(0xFF080F18),
          body: SafeArea(
            child: Column(
              children: [
                _GameHeader(
                  game: game,
                  onNewGame: _showNewGameDialog,
                  onTableSettings: _showTableSettings,
                  onUndo: _controller.undo,
                  canUndo: _controller.canUndo,
                ),
                Expanded(
                  child: game.isCompleted
                      ? _GameFinished(game: game)
                      : _PlayerGrid(
                          game: game,
                          tableConfiguration: _controller.tableConfiguration,
                          onLifeChanged: _controller.adjustLife,
                          onOpenMenu: _showPlayerMenu,
                          onToggleRotation: _controller.togglePlayerRotation,
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPlayerMenu(GamePlayer player) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF142235),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final currentGame = _controller.game;

            final currentPlayer = currentGame.players.firstWhere(
                  (candidate) => candidate.id == player.id,
            );

            // Nel Two-Headed Giant il veleno è condiviso:
            // usiamo il primo membro della squadra come riferimento
            // per memorizzare tutte le variazioni del totale.
            final poisonOwnerId =
            currentGame.usesSharedTeamPoison &&
                currentPlayer.teamId != null
                ? currentGame.teams
                .firstWhere(
                  (team) => team.id == currentPlayer.teamId,
            )
                .playerIds
                .first
                : currentPlayer.id;

            void refreshAfterCounterChange() {
              if (_controller.game.isCompleted) {
                Navigator.pop(sheetContext);
              } else {
                setSheetState(() {});
              }
            }

            return _PlayerMenu(
              game: currentGame,
              player: currentPlayer,
              onAddPoison: (amount) {
                _controller.addPoison(poisonOwnerId, amount);
                refreshAfterCounterChange();
              },
              onAddCommanderDamage: (commanderId, amount) {
                _controller.addCommanderDamage(
                  playerId: currentPlayer.id,
                  commanderId: commanderId,
                  amount: amount,
                );
                refreshAfterCounterChange();
              },
              onWithdraw: () {
                Navigator.pop(sheetContext);
                _controller.withdraw(currentPlayer.id);
              },
            );
          },
        );
      },
    );
  }
  void _showNewGameDialog() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF142235),
      builder: (sheetContext) {
        return _NewGameSheet(
          onStart: (format, count) {
            _controller.startNewGame(format: format, playerCount: count);
            Navigator.pop(sheetContext);
          },
        );
      },
    );
  }

  void _showTableSettings() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF142235),
      builder: (sheetContext) {
        return _TableLayoutSheet(
          selectedLayout: _controller.tableConfiguration.layout,
          onLayoutChanged: (layout) {
            _controller.setTableLayout(layout);
            Navigator.pop(sheetContext);
          },
        );
      },
    );
  }
}

class _GameHeader extends StatelessWidget {
  final Game game;
  final VoidCallback onNewGame;
  final VoidCallback onTableSettings;
  final VoidCallback onUndo;
  final bool canUndo;

  const _GameHeader({
    required this.game,
    required this.onNewGame,
    required this.onTableSettings,
    required this.onUndo,
    required this.canUndo,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MY LIFE COUNTER',
                  style: TextStyle(
                    color: Color(0xFF63D8F5),
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'MAGIC: THE GATHERING',
                  style: TextStyle(
                    color: Color(0xFF8199AD),
                    fontSize: 10,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
          Text(
            _formatName(game.format),
            style: const TextStyle(
              color: Color(0xFFB8D7E8),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Annulla ultima azione',
            onPressed: canUndo ? onUndo : null,
            icon: const Icon(Icons.undo_rounded, color: Color(0xFF63D8F5)),
          ),
          IconButton(
            tooltip: 'Disposizione tavolo',
            onPressed: onTableSettings,
            icon: const Icon(Icons.grid_view_rounded, color: Color(0xFF80B8D0)),
          ),
          IconButton(
            tooltip: 'Nuova partita',
            onPressed: onNewGame,
            icon: const Icon(
              Icons.add_circle_outline,
              color: Color(0xFF63D8F5),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerGrid extends StatelessWidget {
  final Game game;
  final TableConfiguration tableConfiguration;
  final void Function(String playerId, int amount) onLifeChanged;
  final ValueChanged<GamePlayer> onOpenMenu;
  final ValueChanged<int> onToggleRotation;

  const _PlayerGrid({
    required this.game,
    required this.tableConfiguration,
    required this.onLifeChanged,
    required this.onOpenMenu,
    required this.onToggleRotation,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final playerCount = game.players.length;

        if (playerCount == 0) {
          return const Center(
            child: Text(
              'Nessun giocatore',
              style: TextStyle(color: Colors.white70),
            ),
          );
        }

        final columns = tableConfiguration.columns.clamp(1, playerCount);
        final spacing = 10.0;
        final rows = (playerCount / columns).ceil();

        final availableWidth =
            constraints.maxWidth - 24 - spacing * (columns - 1);

        final availableHeight =
            constraints.maxHeight - 24 - spacing * (rows - 1);

        final cellWidth = availableWidth / columns;
        final cellHeight = availableHeight / rows;

        final aspectRatio = cellHeight > 0
            ? (cellWidth / cellHeight).clamp(0.55, 1.8)
            : 1.0;

        return GridView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: playerCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: aspectRatio,
          ),
          itemBuilder: (context, index) {
            final player = game.players[index];

            final team = player.teamId == null
                ? null
                : game.teams
                      .where((candidate) => candidate.id == player.teamId)
                      .firstOrNull;

            final isRotated = tableConfiguration.isPlayerRotated(index);

            return RotatedBox(
              quarterTurns: isRotated ? 2 : 0,
              child: _PlayerPanel(
                key: ValueKey(player.id),
                game: game,
                player: player,
                team: team,
                isRotated: isRotated,
                onLifeChanged: (amount) {
                  onLifeChanged(player.id, amount);
                },
                onOpenMenu: () => onOpenMenu(player),
                onToggleRotation: () => onToggleRotation(index),
              ),
            );
          },
        );
      },
    );
  }
}

class _PlayerPanel extends StatelessWidget {
  final Game game;
  final GamePlayer player;
  final GameTeam? team;
  final bool isRotated;
  final ValueChanged<int> onLifeChanged;
  final VoidCallback onOpenMenu;
  final VoidCallback onToggleRotation;

  const _PlayerPanel({
    super.key,
    required this.game,
    required this.player,
    required this.team,
    required this.isRotated,
    required this.onLifeChanged,
    required this.onOpenMenu,
    required this.onToggleRotation,
  });

  @override
  Widget build(BuildContext context) {
    final sharedLife = game.usesSharedTeamLife && team != null;
    final life = sharedLife ? team!.life : player.life;

    final sharedPoison = game.usesSharedTeamPoison && team != null;
    final poison = sharedPoison
        ? team!.poisonCountersFor(game.players)
        : player.poisonCounters;

    final eliminated = sharedLife
        ? (team?.isEliminated ?? false) ||
              poison >= Game.twoHeadedGiantPoisonThreshold
        : player.isOutOfGame;

    final totalCommanderDamage = player.commanderDamageReceived.values.fold(
      0,
      (total, damage) => total + damage,
    );

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF142235),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: eliminated ? const Color(0xFF8C4651) : const Color(0xFF31536B),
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
                  player.displayName.toUpperCase(),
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
                tooltip: isRotated
                    ? 'Ripristina orientamento'
                    : 'Ruota giocatore',
                onPressed: onToggleRotation,
                icon: const Icon(
                  Icons.screen_rotation_alt,
                  color: Color(0xFF80B8D0),
                  size: 19,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Menu giocatore',
                onPressed: onOpenMenu,
                icon: const Icon(Icons.more_vert, color: Color(0xFF63D8F5)),
              ),
            ],
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  eliminated ? 'OUT' : '$life',
                  style: TextStyle(
                    color: eliminated ? const Color(0xFFE78383) : Colors.white,
                    fontSize: 76,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _LifeButton(
                  symbol: '−',
                  onTap: () => onLifeChanged(-1),
                  onLongPress: () => onLifeChanged(-10),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _LifeButton(
                  symbol: '+',
                  onTap: () => onLifeChanged(1),
                  onLongPress: () => onLifeChanged(10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (game.configuration.commanderEnabled) ...[
                _CounterLabel(
                  icon: Icons.coronavirus_outlined,
                  value: '$poison',
                  tooltip: 'Contatori veleno',
                ),
                const SizedBox(width: 12),
                _CounterLabel(
                  icon: Icons.shield_outlined,
                  value: '$totalCommanderDamage',
                  tooltip: 'Danni Commander totali',
                ),
              ],
              const Spacer(),
              if (eliminated)
                const Text(
                  'ELIMINATO',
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

  const _LifeButton({
    required this.symbol,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        decoration: BoxDecoration(
          color: const Color(0xFF203B52),
          borderRadius: BorderRadius.circular(13),
        ),
        alignment: Alignment.center,
        child: Text(
          symbol,
          style: const TextStyle(
            color: Color(0xFF63D8F5),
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
          Icon(icon, size: 15, color: const Color(0xFF80B8D0)),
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
  final void Function(String commanderId, int amount) onAddCommanderDamage;
  final VoidCallback onWithdraw;

  const _PlayerMenu({
    required this.game,
    required this.player,
    required this.onAddPoison,
    required this.onAddCommanderDamage,
    required this.onWithdraw,
  });

  @override
  Widget build(BuildContext context) {
    final opponents = game.players.where(
      (candidate) =>
          candidate.id != player.id &&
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
              player.displayName,
              style: const TextStyle(
                color: Color(0xFF63D8F5),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),

            if (game.configuration.commanderEnabled) ...[
              const Text(
                'CONTATORI VELENO',
                style: TextStyle(
                  color: Color(0xFFB5D0E0),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                game.usesSharedTeamPoison
                    ? 'Totale squadra: $poison'
                    : 'Totale: $poison',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              _CounterStepper(
                label: game.usesSharedTeamPoison
                    ? 'Veleno squadra'
                    : 'Veleno',
                value: poison,
                onDecrease: () => onAddPoison(-1),
                onIncrease: () => onAddPoison(1),
              ),
              const SizedBox(height: 20),

              const Text(
                'DANNI COMMANDER RICEVUTI',
                style: TextStyle(
                  color: Color(0xFFB5D0E0),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              for (final opponent in opponents)
                for (final commanderId in opponent.commanderIds)
                  _CounterStepper(
                    label: opponent.displayName,
                    value: player.commanderDamageReceived[commanderId] ?? 0,
                    onDecrease: () {
                      onAddCommanderDamage(commanderId, -1);
                    },
                    onIncrease: () {
                      onAddCommanderDamage(commanderId, 1);
                    },
                  ),

              if (opponents.isEmpty)
                const Text(
                  'Nessun comandante avversario configurato.',
                  style: TextStyle(color: Colors.white54),
                ),

              const SizedBox(height: 18),
            ],

            const Divider(color: Color(0xFF31536B)),

            _MenuAction(
              label: 'Ritira giocatore',
              icon: Icons.exit_to_app,
              color: const Color(0xFFE78383),
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Confermi il ritiro?'),
                    content: Text(
                      '${player.displayName} uscirà dalla partita.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Annulla'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          onWithdraw();
                        },
                        child: const Text('Conferma'),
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
            tooltip: 'Diminuisci',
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
            tooltip: 'Aumenta',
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
      case GameFormat.draft:
      case GameFormat.sealed:
        return 2;
      case GameFormat.brawl:
      case GameFormat.twoHeadedGiant:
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

      if (format == GameFormat.twoHeadedGiant) {
        _playerCount = 4;
      } else {
        _playerCount = _playerCount.clamp(_minimumPlayers, _maximumPlayers);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'NUOVA PARTITA',
              style: TextStyle(
                color: Color(0xFF63D8F5),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<GameFormat>(
              initialValue: _format,
              decoration: const InputDecoration(labelText: 'Formato'),
              items: GameFormat.values.map((format) {
                return DropdownMenuItem(
                  value: format,
                  child: Text(_formatName(format)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) _changeFormat(value);
              },
            ),
            const SizedBox(height: 18),
            if (_format == GameFormat.twoHeadedGiant)
              const Text(
                'Two-Headed Giant: 4 giocatori, 2 squadre.',
                style: TextStyle(color: Color(0xFFB5D0E0)),
              )
            else
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Numero giocatori',
                      style: TextStyle(color: Color(0xFFB5D0E0)),
                    ),
                  ),
                  IconButton(
                    onPressed: _playerCount > _minimumPlayers
                        ? () => setState(() => _playerCount--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Text(
                    '$_playerCount',
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  IconButton(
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
                child: const Text('INIZIA PARTITA'),
              ),
            ),
          ],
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
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'DISPOSIZIONE DEL TAVOLO',
              style: TextStyle(
                color: Color(0xFF63D8F5),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            RadioGroup<TableLayoutPreset>(
              groupValue: selectedLayout,
              onChanged: (value) {
                if (value != null) {
                  onLayoutChanged(value);
                }
              },
              child: const Column(
                children: [
                  RadioListTile<TableLayoutPreset>(
                    value: TableLayoutPreset.oneColumn,
                    title: Text('Una colonna'),
                    activeColor: Color(0xFF63D8F5),
                  ),
                  RadioListTile<TableLayoutPreset>(
                    value: TableLayoutPreset.twoColumns,
                    title: Text('Due colonne'),
                    activeColor: Color(0xFF63D8F5),
                  ),
                  RadioListTile<TableLayoutPreset>(
                    value: TableLayoutPreset.threeColumns,
                    title: Text('Tre colonne'),
                    activeColor: Color(0xFF63D8F5),
                  ),
                ],
              ),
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
            const Text(
              'PARTITA TERMINATA',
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
                '${game.players.firstWhere((p) => p.id == entry.key).displayName}',
                style: const TextStyle(color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }
}

String _formatName(GameFormat format) {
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
      return 'Casual';
    case GameFormat.custom:
      return 'Custom';
  }
}
