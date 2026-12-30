import 'package:material_ui/material_ui.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../l10n/default_name_localizer.dart';

import '../../../game/data/game_session_repository.dart';
import '../../../game/domain/game.dart';
import '../../../game/domain/game_action.dart';
import '../../../game/domain/game_exit.dart';
import '../../../game/domain/game_player.dart';
import '../../../game/domain/game_format.dart';
import '../../../game/domain/game_status.dart';
import '../../domain/format_statistics.dart';

class HistoryStatisticsScreen extends StatefulWidget {
  final GameSessionRepository repository;

  const HistoryStatisticsScreen({
    super.key,
    required this.repository,
  });

  @override
  State<HistoryStatisticsScreen> createState() =>
      _HistoryStatisticsScreenState();
}

class _HistoryStatisticsScreenState extends State<HistoryStatisticsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  List<Game> _games = const [];
  bool _loading = true;
  Object? _error;
  GameFormat? _formatFilter;
  GameStatus? _statusFilter;
  GameFormat? _statisticsFormatFilter;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _loadHistory();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final games = await widget.repository.loadHistory(limit: 1000);
      if (!mounted) return;
      setState(() {
        _games = games;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  List<Game> get _filteredGames => _games.where((game) {
        if (_formatFilter != null && game.format != _formatFilter) {
          return false;
        }
        if (_statusFilter != null && game.status != _statusFilter) {
          return false;
        }
        return true;
      }).toList();

  AppLocalizations get strings => AppLocalizations.of(context)!;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF080F18),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101D2B),
        foregroundColor: Colors.white,
        title: Text(
          strings.historyAndStatistics,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: const Color(0xFF63D8F5),
          labelColor: const Color(0xFF63D8F5),
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(icon: Icon(Icons.history), text: strings.historyTab),
            Tab(icon: Icon(Icons.query_stats), text: strings.statisticsTab),
          ],
        ),
        actions: [
          IconButton(
            tooltip: strings.refresh,
            onPressed: _loadHistory,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF63D8F5)),
            )
          : _error != null
              ? _ErrorState(error: _error!, onRetry: _loadHistory)
              : TabBarView(
                  controller: _tabs,
                  children: [
                    _buildHistoryTab(),
                    _buildStatisticsTab(),
                  ],
                ),
    );
  }

  Widget _buildHistoryTab() {
    final games = _filteredGames;
    return RefreshIndicator(
      onRefresh: _loadHistory,
      color: const Color(0xFF63D8F5),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            strings.yourGames,
            style: TextStyle(
              color: Color(0xFF63D8F5),
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            strings.archivedGames(_games.length),
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              SizedBox(
                width: 190,
                child: DropdownButtonFormField<GameFormat?>(
                  initialValue: _formatFilter,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: strings.formatLabel,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: [
                    DropdownMenuItem<GameFormat?>(
                      value: null,
                      child: Text(strings.allFormats),
                    ),
                    ...GameFormat.values.map(
                      (format) => DropdownMenuItem<GameFormat?>(
                        value: format,
                        child: Text(_formatName(format, strings)),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() => _formatFilter = value),
                ),
              ),
              SizedBox(
                width: 190,
                child: DropdownButtonFormField<GameStatus?>(
                  initialValue: _statusFilter,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: strings.statusLabel,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: [
                    DropdownMenuItem<GameStatus?>(
                      value: null,
                      child: Text(strings.allStatuses),
                    ),
                    DropdownMenuItem<GameStatus?>(
                      value: GameStatus.completed,
                      child: Text(strings.completed),
                    ),
                    DropdownMenuItem<GameStatus?>(
                      value: GameStatus.abandoned,
                      child: Text(strings.abandoned),
                    ),
                    DropdownMenuItem<GameStatus?>(
                      value: GameStatus.cancelled,
                      child: Text(strings.cancelled),
                    ),
                  ],
                  onChanged: (value) => setState(() => _statusFilter = value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (games.isEmpty)
            _EmptyState(
              icon: Icons.sports_esports_outlined,
              title: strings.noGamesFound,
              message: strings.changeFilters,
            )
          else
            ...games.map(
              (game) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _HistoryGameTile(
                  game: game,
                  onTap: () => _showGameDetails(game),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatisticsTab() {
    final completed = _games.where((game) => game.isCompleted).toList();
    final scopedCompleted = _statisticsFormatFilter == null
        ? completed
        : completed.where((game) => game.format == _statisticsFormatFilter).toList();
    final calculator = FormatStatisticsCalculator();
    final playerTotals = <String, _PlayerSummary>{};
    final teamTotals = <String, _TeamSummary>{};

    for (final format in GameFormat.values) {
      final statistics = calculator.calculate(scopedCompleted, format: format);
      for (final entry in statistics.players.entries) {
        final stat = entry.value;
        final total = playerTotals.putIfAbsent(
          entry.key,
          () => _PlayerSummary(entry.key, stat.playerName),
        );
        total.matches += stat.matches;
        total.wins += stat.wins;
        total.draws += stat.draws;
        total.losses += stat.losses;
      }
      for (final entry in statistics.teams.entries) {
        final stat = entry.value;
        final total = teamTotals.putIfAbsent(
          entry.key,
          () => _TeamSummary(stat.playerNames),
        );
        total.matches += stat.matches;
        total.wins += stat.wins;
        total.draws += stat.draws;
        total.losses += stat.losses;
      }
    }

    final players = playerTotals.values.toList()
      ..sort((a, b) {
        final wins = b.wins.compareTo(a.wins);
        return wins != 0 ? wins : b.matches.compareTo(a.matches);
      });
    final teams = teamTotals.values.toList()
      ..sort((a, b) {
        final wins = b.wins.compareTo(a.wins);
        return wins != 0 ? wins : b.matches.compareTo(a.matches);
      });
    final scopedGames = _statisticsFormatFilter == null
        ? _games
        : _games.where((game) => game.format == _statisticsFormatFilter);
    final abandoned = scopedGames
        .where((game) => game.status == GameStatus.abandoned)
        .length;
    final cancelled = scopedGames
        .where((game) => game.status == GameStatus.cancelled)
        .length;

    return RefreshIndicator(
      onRefresh: _loadHistory,
      color: const Color(0xFF63D8F5),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            strings.overview,
            style: TextStyle(
              color: Color(0xFF63D8F5),
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<GameFormat?>(
            initialValue: _statisticsFormatFilter,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: strings.filterStats,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
            items: [
              DropdownMenuItem<GameFormat?>(
                value: null,
                child: Text(strings.allFormats),
              ),
              ...GameFormat.values.map(
                (format) => DropdownMenuItem<GameFormat?>(
                  value: format,
                  child: Text(_formatName(format, strings)),
                ),
              ),
            ],
            onChanged: (value) => setState(
              () => _statisticsFormatFilter = value,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 520 ? 4 : 2;
              final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _MetricCard(
                    width: width,
                    label: strings.gamesPlayed,
                    value: '${scopedCompleted.length}',
                    icon: Icons.sports_esports_outlined,
                  ),
                  _MetricCard(
                    width: width,
                    label: strings.rankedProfiles,
                    value: '${players.length}',
                    icon: Icons.people_outline,
                  ),
                  _MetricCard(
                    width: width,
                    label: strings.abandoned,
                    value: '$abandoned',
                    icon: Icons.exit_to_app,
                  ),
                  _MetricCard(
                    width: width,
                    label: strings.cancelled,
                    value: '$cancelled',
                    icon: Icons.cancel_outlined,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          _SectionTitle(title: strings.playerRanking),
          const SizedBox(height: 8),
          if (players.isEmpty)
            _EmptyState(
              icon: Icons.emoji_events_outlined,
              title: strings.statsUnavailable,
              message: strings.associateProfiles,
            )
          else
            ...players.asMap().entries.map(
              (entry) => _RankingTile(
                rank: entry.key + 1,
                name: entry.value.name,
                matches: entry.value.matches,
                wins: entry.value.wins,
                draws: entry.value.draws,
                losses: entry.value.losses,
                winRate: entry.value.winRate,
                onTap: () => _showPlayerDetails(
                  entry.value.playerId,
                  entry.value.name,
                ),
              ),
            ),
          if (teams.isNotEmpty) ...[
            const SizedBox(height: 24),
            _SectionTitle(title: strings.teams2hg),
            const SizedBox(height: 8),
            ...teams.map(
              (team) => _TeamRankingTile(team: team),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            strings.statsNote,
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
        ],
      ),
    );
  }


  Future<void> _showPlayerDetails(String profileId, String playerName) async {
    final calculator = FormatStatisticsCalculator();
    final formatStats = GameFormat.values
        .map((format) => calculator.calculate(_games, format: format).players[profileId])
        .whereType<PlayerFormatStatistics>()
        .toList()
      ..sort((a, b) => a.format.name.compareTo(b.format.name));

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localizedPlayerName(playerName, strings)),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: formatStats.isEmpty
                ? Text(strings.noStats)
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: formatStats.map((stat) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        children: [
                          Expanded(child: Text(_formatName(stat.format, strings))),
                          Text(
                            strings.playerRecord(stat.matches, stat.wins, stat.draws, stat.losses),
                            textAlign: TextAlign.end,
                          ),
                        ],
                      ),
                    )).toList(),
                  ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(strings.close),
          ),
        ],
      ),
    );
  }

  Future<void> _showGameDetails(Game game) async {
    final sessionFuture = widget.repository.loadSession(game.id);
    final rankedPlayers = game.players.toList()
      ..sort((a, b) => (game.placements[a.id] ?? 99)
          .compareTo(game.placements[b.id] ?? 99));
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_formatName(game.format, strings)),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${_statusName(game.status, strings)} · ${_dateTime(context, game.finishedAt ?? game.createdAt)}',
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
                const SizedBox(height: 16),
                if (game.isCompleted) ...[
                  Text(
                    strings.result,
                    style: TextStyle(
                      color: Color(0xFF63D8F5),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...rankedPlayers.map((player) {
                      final position = game.placements[player.id];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 34,
                              child: Text(
                                position == null ? '—' : '$position°',
                                style: const TextStyle(
                                  color: Color(0xFF63D8F5),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                localizedPlayerName(player.displayName, strings),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            Text(
                              strings.lifePoints(player.life),
                              style: const TextStyle(color: Colors.white60),
                            ),
                          ],
                        ),
                      );
                    }),
                ] else ...[
                  Text(
                    strings.participants,
                    style: TextStyle(
                      color: Color(0xFF63D8F5),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...game.players.map(
                    (player) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        localizedPlayerName(player.displayName, strings),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],

                if (game.exitEvents.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    strings.exits,
                    style: TextStyle(
                      color: Color(0xFF63D8F5),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...game.exitEvents.map((event) {
                    final player = game.players.firstWhere(
                      (candidate) => candidate.id == event.playerId,
                    );
                    final reason = event.reason == null
                        ? ''
                        : ' · ${_eliminationReasonName(event.reason!, strings)}';
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        '${localizedPlayerName(player.displayName, strings)} · ${_exitTypeName(event.type, strings)}$reason · ${_dateTime(context, event.occurredAt)}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    );
                  }),
                ],
                FutureBuilder<StoredGameSession?>(
                  future: sessionFuture,
                  builder: (context, snapshot) {
                    final actions = snapshot.data?.actions;
                    if (actions == null || actions.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        Text(
                          strings.actionHistory,
                          style: TextStyle(
                            color: Color(0xFF63D8F5),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...actions.map((action) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            '${_actionDescription(action, strings)} · ${_dateTime(context, action.occurredAt)}'
                            '${action.isUndone ? ' · ${strings.cancelled}' : ''}',
                            style: TextStyle(
                              color: action.isUndone
                                  ? Colors.white38
                                  : Colors.white70,
                            ),
                          ),
                        )),
                      ],
                    );
                  },
                ),
                if (game.teams.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    strings.teams,
                    style: TextStyle(
                      color: Color(0xFF63D8F5),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ...game.teams.map(
                    (team) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        '${localizedTeamName(team.name, strings)}: ${team.playerIds.map((id) => localizedPlayerName(game.players.firstWhere((p) => p.id == id).displayName, strings)).join(', ')}'
                        '${game.isCompleted && game.teamPlacements.containsKey(team.id) ? ' · ${strings.teamPlacement(game.teamPlacements[team.id]!)}' : ''}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(strings.close),
          ),
        ],
      ),
    );
  }
}

class _HistoryGameTile extends StatelessWidget {
  final Game game;
  final VoidCallback onTap;

  const _HistoryGameTile({required this.game, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final date = game.finishedAt ?? game.createdAt;
    final winners = game.isCompleted
        ? game.players
            .where((player) => game.placements[player.id] == 1)
            .map((player) => localizedPlayerName(player.displayName, strings))
            .toList()
        : <String>[];
    return Card(
      color: const Color(0xFF142235),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF203B52),
          child: Icon(
            game.isCompleted ? Icons.emoji_events_outlined : Icons.history,
            color: const Color(0xFF63D8F5),
          ),
        ),
        title: Text(
          _formatName(game.format, strings),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${_dateTime(context, date)} · ${strings.playerCountLabel(game.players.length)}'
          '${winners.isEmpty ? '' : '\\n${strings.winnerLabel}: ${winners.join(', ')}'}',
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
        isThreeLine: winners.isNotEmpty,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _statusName(game.status, strings),
              style: TextStyle(
                color: game.isCompleted
                    ? const Color(0xFF63D8F5)
                    : const Color(0xFFE6B978),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white38),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final double width;
  final String label;
  final String value;
  final IconData icon;

  const _MetricCard({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        color: const Color(0xFF142235),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: const Color(0xFF63D8F5), size: 20),
              const SizedBox(height: 12),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: const TextStyle(color: Colors.white60, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RankingTile extends StatelessWidget {
  final int rank;
  final String name;
  final int matches;
  final int wins;
  final int draws;
  final int losses;
  final double winRate;
  final VoidCallback onTap;

  const _RankingTile({
    required this.rank,
    required this.name,
    required this.matches,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.winRate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return InkWell(
      onTap: onTap,
      child: Card(
        color: const Color(0xFF142235),
        child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    '$rank',
                    style: const TextStyle(
                      color: Color(0xFF63D8F5),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    localizedPlayerName(name, strings),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  strings.winsShort(wins),
                  style: const TextStyle(
                    color: Color(0xFF8BD7B0),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: winRate.clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: const Color(0xFF29445A),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF63D8F5)),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Text(
                  strings.matchesCount(matches),
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
                const Spacer(),
                Text(
                  strings.rankingRecord(draws, losses, (winRate * 100).toStringAsFixed(0)),
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _TeamRankingTile extends StatelessWidget {
  final _TeamSummary team;

  const _TeamRankingTile({required this.team});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Card(
      color: const Color(0xFF142235),
      child: ListTile(
        leading: const Icon(Icons.groups_outlined, color: Color(0xFF63D8F5)),
        title: Text(
          team.names.map((name) => localizedPlayerName(name, strings)).join(' + '),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          strings.teamRecord(team.matches, team.draws, team.losses),
          style: const TextStyle(color: Colors.white54, fontSize: 11),
        ),
        trailing: Text(
          strings.winsShort(team.wins),
          style: const TextStyle(
            color: Color(0xFF8BD7B0),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _PlayerSummary {
  final String playerId;
  final String name;
  int matches = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;

  _PlayerSummary(this.playerId, this.name);

  double get winRate => matches == 0 ? 0 : wins / matches;
}

class _TeamSummary {
  final List<String> names;
  int matches = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;

  _TeamSummary(List<String> names) : names = List.unmodifiable(names);
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF63D8F5),
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.3,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 12),
      child: Column(
        children: [
          Icon(icon, size: 42, color: Colors.white30),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const _ErrorState({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFE78383), size: 40),
            const SizedBox(height: 12),
            Text(
              strings.loadHistoryError,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              strings.unexpectedError,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: Text(strings.retry)),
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

String _statusName(GameStatus status, AppLocalizations strings) {
  switch (status) {
    case GameStatus.preparing:
      return strings.preparing;
    case GameStatus.inProgress:
      return strings.inProgress;
    case GameStatus.completed:
      return strings.completed;
    case GameStatus.cancelled:
      return strings.cancelled;
    case GameStatus.abandoned:
      return strings.abandoned;
  }
}

String _dateTime(BuildContext context, DateTime value) {
  final localizations = MaterialLocalizations.of(context);
  final date = localizations.formatMediumDate(value);
  final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(value));
  return '$date $time';
}

String _actionDescription(GameAction action, AppLocalizations strings) {
  switch (action.type) {
    case GameActionType.life:
      return strings.actionLifeDescription(
        localizedPlayerName(action.playerName, strings),
        action.amount > 0 ? '+${action.amount}' : '${action.amount}',
      );
    case GameActionType.poison:
      return strings.actionPoisonDescription(
        localizedPlayerName(action.playerName, strings),
        action.amount > 0 ? '+${action.amount}' : '${action.amount}',
      );
    case GameActionType.commanderDamage:
      return strings.actionCommanderDamageDescription(
        localizedPlayerName(action.playerName, strings),
        action.amount > 0 ? '+${action.amount}' : '${action.amount}',
      );
    case GameActionType.withdrawal:
      return strings.actionWithdrawalDescription(localizedPlayerName(action.playerName, strings));
  }
}

String _exitTypeName(GameExitType type, AppLocalizations strings) {
  switch (type) {
    case GameExitType.eliminated:
      return strings.playerEliminated;
    case GameExitType.withdrawn:
      return strings.playerWithdrawn;
    case GameExitType.teamEliminated:
      return strings.teamEliminated;
  }
}

String _eliminationReasonName(EliminationReason reason, AppLocalizations strings) {
  switch (reason) {
    case EliminationReason.life:
      return strings.eliminationByLife;
    case EliminationReason.poison:
      return strings.eliminationByPoison;
    case EliminationReason.commanderDamage:
      return strings.eliminationByCommanderDamage;
    case EliminationReason.teamLoss:
      return strings.eliminationByTeamLoss;
  }
}
