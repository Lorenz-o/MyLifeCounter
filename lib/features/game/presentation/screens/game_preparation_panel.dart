import 'package:material_ui/material_ui.dart';

import '../../domain/game.dart';
import '../../domain/game_format.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../../../../l10n/default_name_localizer.dart';

class GamePreparationPanel extends StatelessWidget {
  final Game game;
  final VoidCallback onStart;
  final VoidCallback onCancel;
  final ValueChanged<int>? onStartingLifeChanged;
  final VoidCallback? onAddPlayer;
  final VoidCallback? onRemovePlayer;
  final VoidCallback? onConfigureCustom;
  final ValueChanged<String>? onManageProfile;
  final void Function(String playerId, int teamIndex)? onTeamChanged;
  final void Function(String playerId, int count)? onCommanderCountChanged;

  const GamePreparationPanel({
    super.key,
    required this.game,
    required this.onStart,
    required this.onCancel,
    this.onStartingLifeChanged,
    this.onAddPlayer,
    this.onRemovePlayer,
    this.onConfigureCustom,
    this.onManageProfile,
    this.onTeamChanged,
    this.onCommanderCountChanged,
  });

  @override
  Widget build(BuildContext context) {
    final configuration = game.configuration;
    final strings = AppLocalizations.of(context)!;
    final compact = MediaQuery.sizeOf(context).height < 760;
    final sectionGap = compact ? 14.0 : 20.0;

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 16,
            vertical: compact ? 8 : 14,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(compact ? 12 : 18),
              decoration: BoxDecoration(
                color: const Color(0xFF142235),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xFF31536B),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.tune_rounded,
                        color: Color(0xFF63D8F5),
                        size: 25,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          strings.gamePreparation,
                          style: TextStyle(
                            color: Color(0xFF63D8F5),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    strings.preparationDescription,
                    style: TextStyle(
                      color: Color(0xFF9CB3C5),
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(height: sectionGap),
                  _PreparationValue(
                    label: strings.formatLabel,
                    value: _formatName(game.format, strings),
                  ),
                  const SizedBox(height: 14),
                  _PreparationValue(
                    label: strings.playersLabel,
                    value: '${game.players.length}',
                  ),
                  const SizedBox(height: 14),
                  _PreparationValue(
                    label: strings.startingLifeLabel,
                    value: '${configuration.startingLife}',
                  ),
                  if (game.format == GameFormat.casual || game.format == GameFormat.custom) ...[
                    SizedBox(height: sectionGap),
                    Text(
                      game.format == GameFormat.casual
                          ? strings.customizeCasual
                          : strings.customizeCustom,
                      style: TextStyle(
                        color: Color(0xFF63D8F5),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: onConfigureCustom,
                      icon: const Icon(Icons.settings),
                      label: Text(strings.advancedConfiguration),
                    ),
                    const SizedBox(height: 8),
                    _PreparationValue(
                      label: strings.playerRange,
                      value: '${configuration.minPlayers}–${configuration.maxPlayers}',
                    ),
                    _PreparationValue(
                      label: strings.teamsLabel,
                      value: configuration.teamMode ? strings.enabled : strings.disabled,
                    ),
                    _PreparationValue(
                      label: strings.sharedLife,
                      value: configuration.sharedTeamLife ? strings.enabled : strings.disabled,
                    ),
                    _PreparationValue(
                      label: strings.commanderLabel,
                      value: configuration.commanderEnabled ? strings.enabled : strings.disabled,
                    ),
                    if (configuration.customRules.isNotEmpty)
                      _PreparationValue(
                        label: strings.additionalRules,
                        value: '${configuration.customRules.length}',
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            strings.startingLifeLabel,
                            style: TextStyle(color: Color(0xFFB5D0E0)),
                          ),
                        ),
                        IconButton(
                          tooltip: strings.decrease,
                          onPressed: configuration.startingLife > 1
                              ? () => onStartingLifeChanged?.call(
                            configuration.startingLife - 1,
                          )
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        Text(
                          '${configuration.startingLife}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          tooltip: strings.increase,
                          onPressed: () => onStartingLifeChanged?.call(
                            configuration.startingLife + 1,
                          ),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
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
                          onPressed: game.players.length > configuration.minPlayers
                              ? onRemovePlayer
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        Text(
                          '${game.players.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          tooltip: strings.addPlayer,
                          onPressed: game.players.length < configuration.maxPlayers
                              ? onAddPlayer
                              : null,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      strings.preparationEditHint,
                      style: TextStyle(
                        color: Color(0xFF9CB3C5),
                        fontSize: 12,
                      ),
                    ),
                  ],
                  if (configuration.commanderEnabled) ...[
                    const SizedBox(height: 14),
                    _PreparationValue(
                      label: strings.commanderLabel,
                      value: strings.active,
                    ),
                  ],
                  if (configuration.teamMode) ...[
                    const SizedBox(height: 14),
                    _PreparationValue(
                      label: strings.teamMode,
                      value: strings.enabled,
                    ),
                  ],
                  if (configuration.sharedTeamLife) ...[
                    const SizedBox(height: 14),
                    _PreparationValue(
                      label: strings.sharedLife,
                      value: strings.enabled,
                    ),
                  ],
                  SizedBox(height: sectionGap + 2),
                  Text(
                    strings.playersLabel.toUpperCase(),
                    style: TextStyle(
                      color: Color(0xFF63D8F5),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  SizedBox(height: compact ? 6 : 10),
                  for (var index = 0;
                  index < game.players.length;
                  index++)
                    _PlayerPreparationRow(
                      number: index + 1,
                      name: localizedPlayerName(game.players[index].displayName, strings),
                      teamName: _teamNameForPlayer(
                        game,
                        game.players[index].id,
                        strings,
                      ),
                      onManageProfile: onManageProfile == null
                          ? null
                          : () => onManageProfile!(game.players[index].id),
                      hasProfile: game.players[index].playerId != null,
                      commanderCount: game.players[index].commanderIds.length
                          .clamp(1, 2)
                          .toInt(),
                      onCommanderCountChanged: configuration.commanderEnabled
                          ? (count) => onCommanderCountChanged?.call(
                              game.players[index].id,
                              count,
                            )
                          : null,
                      teamIndex: game.teams.indexWhere(
                        (team) => team.containsPlayer(game.players[index].id),
                      ),
                      onTeamChanged: onTeamChanged == null
                          ? null
                          : (teamIndex) => onTeamChanged!(
                              game.players[index].id,
                              teamIndex,
                            ),
                    ),
                  SizedBox(height: compact ? 12 : 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onStart,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          strings.startGame.toUpperCase(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF63D8F5),
                        foregroundColor: const Color(0xFF081522),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: onCancel,
                      child: Text(
                        strings.cancelPreparation.toUpperCase(),
                        style: TextStyle(
                          color: Color(0xFF9CB3C5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _teamNameForPlayer(
    Game game,
    String playerId,
    AppLocalizations strings,
  ) {
    final player = game.players.firstWhere(
          (candidate) => candidate.id == playerId,
    );

    final teamId = player.teamId;
    if (teamId == null) return null;

    for (final team in game.teams) {
      if (team.id == teamId) return localizedTeamName(team.name, strings);
    }

    return null;
  }

  String _formatName(GameFormat format, AppLocalizations strings) {
    switch (format) {
      case GameFormat.commander:
        return 'Commander';
      case GameFormat.duelCommander:
        return 'Duel Commander';
      case GameFormat.twoHeadedGiantCommander:
        return 'Two-Headed Giant Commander';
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
    }
  }
}

class _PreparationValue extends StatelessWidget {
  final String label;
  final String value;

  const _PreparationValue({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF9CB3C5),
              fontSize: 14,
            ),
          ),
        ),
        Text(
          value,
          textAlign: TextAlign.end,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PlayerPreparationRow extends StatelessWidget {
  final int number;
  final String name;
  final String? teamName;
  final VoidCallback? onManageProfile;
  final bool hasProfile;
  final int teamIndex;
  final ValueChanged<int>? onTeamChanged;
  final int commanderCount;
  final ValueChanged<int>? onCommanderCountChanged;

  const _PlayerPreparationRow({
    required this.number,
    required this.name,
    required this.teamName,
    this.onManageProfile,
    this.hasProfile = false,
    this.teamIndex = -1,
    this.onTeamChanged,
    this.commanderCount = 1,
    this.onCommanderCountChanged,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final identity = LayoutBuilder(
      builder: (context, constraints) {
        final profileButton = onManageProfile == null
            ? null
            : TextButton.icon(
          onPressed: onManageProfile,
          icon: Icon(
            hasProfile ? Icons.person : Icons.person_add_alt_1,
            size: 17,
          ),
          label: Text(
            hasProfile ? strings.editProfile : strings.linkProfile,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF63D8F5),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
        );

        final playerInfo = Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF203B53),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                '$number',
                style: const TextStyle(
                  color: Color(0xFF63D8F5),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        );

        if (constraints.maxWidth < 320 && profileButton != null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              playerInfo,
              Align(
                alignment: Alignment.centerRight,
                child: profileButton,
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: playerInfo),
            ?profileButton,
          ],
        );
      },
    );
    final commanderControl = onCommanderCountChanged == null
        ? null
        : DropdownButton<int>(
            value: commanderCount,
            underline: const SizedBox.shrink(),
            isDense: true,
            items: [
              DropdownMenuItem(value: 1, child: Text(strings.commanderCount(1))),
              DropdownMenuItem(value: 2, child: Text(strings.commanderCount(2))),
            ],
            onChanged: (value) {
              if (value != null) onCommanderCountChanged!(value);
            },
          );

    final teamControl = onTeamChanged != null && teamIndex >= 0
        ? DropdownButton<int>(
            value: teamIndex,
            underline: const SizedBox.shrink(),
            isDense: true,
            items: [
              DropdownMenuItem(value: 0, child: Text(strings.teamNumber(1))),
              DropdownMenuItem(value: 1, child: Text(strings.teamNumber(2))),
            ],
            onChanged: (value) {
              if (value != null) onTeamChanged!(value);
            },
          )
        : teamName == null
            ? null
            : Text(
                teamName!,
                style: const TextStyle(
                  color: Color(0xFF9CB3C5),
                  fontSize: 12,
                ),
              );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 360) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                identity,
                if (commanderControl != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: commanderControl,
                  ),
                if (teamControl != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: teamControl,
                  ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: identity),
              ?commanderControl,
              ?teamControl,
            ],
          );
        },
      ),
    );
  }
}
