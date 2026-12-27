
import 'dart:convert';

import '../domain/game.dart';
import '../domain/game_action.dart';
import '../domain/game_configuration.dart';
import '../domain/game_exit.dart';
import '../domain/game_format.dart';
import '../domain/game_player.dart';
import '../domain/game_status.dart';
import '../domain/game_team.dart';

class GameJsonCodec {
  const GameJsonCodec();

  // ---------------------------------------------------------------------------
  // GAME
  // ---------------------------------------------------------------------------

  String encodeGame(Game game) {
    return jsonEncode(gameToJson(game));
  }

  Game decodeGame(String source) {
    return gameFromJson(
      _asMap(jsonDecode(source), 'game'),
    );
  }

  Map<String, dynamic> gameToJson(Game game) {
    return {
      'id': game.id,
      'format': game.format.name,
      'configuration': _configurationToJson(game.configuration),
      'players': game.players.map(_playerToJson).toList(),
      'teams': game.teams.map(_teamToJson).toList(),
      'exitEvents': game.exitEvents.map(_exitToJson).toList(),
      'createdAt': game.createdAt.toIso8601String(),
      'startedAt': game.startedAt?.toIso8601String(),
      'finishedAt': game.finishedAt?.toIso8601String(),
      'status': game.status.name,
      'placements': game.placements,
      'teamPlacements': game.teamPlacements,
    };
  }

  Game gameFromJson(Map<String, dynamic> json) {
    return Game(
      id: _string(json, 'id'),
      format: _enumValue(
        GameFormat.values,
        json['format'],
        'format',
      ),
      configuration: _configurationFromJson(
        _asMap(json['configuration'], 'configuration'),
      ),
      players: _asList(json['players'], 'players')
          .map(
            (item) => _playerFromJson(
          _asMap(item, 'player'),
        ),
      )
          .toList(),
      teams: _asList(json['teams'], 'teams')
          .map(
            (item) => _teamFromJson(
          _asMap(item, 'team'),
        ),
      )
          .toList(),
      exitEvents: _asList(json['exitEvents'], 'exitEvents')
          .map(
            (item) => _exitFromJson(
          _asMap(item, 'exit event'),
        ),
      )
          .toList(),
      createdAt: _date(json['createdAt'], 'createdAt')!,
      startedAt: _date(json['startedAt'], 'startedAt'),
      finishedAt: _date(json['finishedAt'], 'finishedAt'),
      status: _enumValue(
        GameStatus.values,
        json['status'],
        'status',
      ),
      placements: _intMap(json['placements'], 'placements'),
      teamPlacements: _intMap(
        json['teamPlacements'],
        'teamPlacements',
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // ACTIONS
  // ---------------------------------------------------------------------------

  String encodeAction(GameAction action) {
    return jsonEncode(_actionToJson(action));
  }

  GameAction decodeAction(String source) {
    return _actionFromJson(
      _asMap(jsonDecode(source), 'action'),
    );
  }

  String encodeActions(List<GameAction> actions) {
    return jsonEncode(
      actions.map(_actionToJson).toList(),
    );
  }

  List<GameAction> decodeActions(String source) {
    final decoded = jsonDecode(source);

    return _asList(decoded, 'actions')
        .map(
          (item) => _actionFromJson(
        _asMap(item, 'action'),
      ),
    )
        .toList();
  }

  // ---------------------------------------------------------------------------
  // CONFIGURATION
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _configurationToJson(
      GameConfiguration configuration,
      ) {
    return {
      'startingLife': configuration.startingLife,
      'minPlayers': configuration.minPlayers,
      'maxPlayers': configuration.maxPlayers,
      'teamMode': configuration.teamMode,
      'sharedTeamLife': configuration.sharedTeamLife,
      'commanderEnabled': configuration.commanderEnabled,
      'customRules': configuration.customRules,
    };
  }

  GameConfiguration _configurationFromJson(
      Map<String, dynamic> json,
      ) {
    return GameConfiguration(
      startingLife: _int(json, 'startingLife'),
      minPlayers: _int(json, 'minPlayers'),
      maxPlayers: _int(json, 'maxPlayers'),
      teamMode: _bool(json, 'teamMode'),
      sharedTeamLife: _bool(json, 'sharedTeamLife'),
      commanderEnabled: _bool(json, 'commanderEnabled'),
      customRules: _stringList(
        json['customRules'],
        'customRules',
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // PLAYER
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _playerToJson(GamePlayer player) {
    return {
      'id': player.id,
      'playerId': player.playerId,
      'displayName': player.displayName,
      'life': player.life,
      'startingLife': player.startingLife,
      'commanderIds': player.commanderIds,
      'commanderDamageReceived': player.commanderDamageReceived,
      'poisonCounters': player.poisonCounters,
      'teamId': player.teamId,
      'usesSharedTeamPoison': player.usesSharedTeamPoison,
      'usesSharedTeamCommanderDamage': player.usesSharedTeamCommanderDamage,
      'isWithdrawn': player.isWithdrawn,
      'withdrawnAt': player.withdrawnAt?.toIso8601String(),
      'eliminationReason': player.eliminationReason?.name,
    };
  }

  GamePlayer _playerFromJson(Map<String, dynamic> json) {
    final reason = json['eliminationReason'];

    return GamePlayer(
      id: _string(json, 'id'),
      playerId: json['playerId'] as String?,
      displayName: _string(json, 'displayName'),
      life: _int(json, 'life'),
      startingLife: _int(json, 'startingLife'),
      commanderIds: _stringList(
        json['commanderIds'],
        'commanderIds',
      ),
      commanderDamageReceived: _intMap(
        json['commanderDamageReceived'],
        'commanderDamageReceived',
      ),
      poisonCounters: _int(json, 'poisonCounters'),
      teamId: json['teamId'] as String?,
      usesSharedTeamPoison: _bool(json, 'usesSharedTeamPoison'),
      usesSharedTeamCommanderDamage:
          json['usesSharedTeamCommanderDamage'] == null
          ? false
          : _bool(json, 'usesSharedTeamCommanderDamage'),
      isWithdrawn: _bool(json, 'isWithdrawn'),
      withdrawnAt: _date(
        json['withdrawnAt'],
        'withdrawnAt',
      ),
      eliminationReason: reason == null
          ? null
          : _enumValue(
        EliminationReason.values,
        reason,
        'eliminationReason',
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TEAM
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _teamToJson(GameTeam team) {
    return {
      'id': team.id,
      'name': team.name,
      'playerIds': team.playerIds,
      'startingLife': team.startingLife,
      'life': team.life,
    };
  }

  GameTeam _teamFromJson(Map<String, dynamic> json) {
    return GameTeam(
      id: _string(json, 'id'),
      name: _string(json, 'name'),
      playerIds: _stringList(
        json['playerIds'],
        'playerIds',
      ),
      startingLife: _int(json, 'startingLife'),
      life: _int(json, 'life'),
    );
  }

  // ---------------------------------------------------------------------------
  // EXIT EVENTS
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _exitToJson(GameExit event) {
    return {
      'playerId': event.playerId,
      'teamId': event.teamId,
      'occurredAt': event.occurredAt.toIso8601String(),
      'type': event.type.name,
      'reason': event.reason?.name,
    };
  }

  GameExit _exitFromJson(Map<String, dynamic> json) {
    final reason = json['reason'];

    return GameExit(
      playerId: _string(json, 'playerId'),
      teamId: json['teamId'] as String?,
      occurredAt: _date(
        json['occurredAt'],
        'occurredAt',
      )!,
      type: _enumValue(
        GameExitType.values,
        json['type'],
        'type',
      ),
      reason: reason == null
          ? null
          : _enumValue(
        EliminationReason.values,
        reason,
        'reason',
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SINGLE ACTION
  // ---------------------------------------------------------------------------

  Map<String, dynamic> _actionToJson(GameAction action) {
    return {
      'id': action.id,
      'type': action.type.name,
      'playerId': action.playerId,
      'playerName': action.playerName,
      'sourceId': action.sourceId,
      'amount': action.amount,
      'occurredAt': action.occurredAt.toIso8601String(),
      'undoneAt': action.undoneAt?.toIso8601String(),
    };
  }

  GameAction _actionFromJson(Map<String, dynamic> json) {
    return GameAction(
      id: _string(json, 'id'),
      type: _enumValue(
        GameActionType.values,
        json['type'],
        'type',
      ),
      playerId: _string(json, 'playerId'),
      playerName: _string(json, 'playerName'),
      sourceId: json['sourceId'] as String?,
      amount: _int(json, 'amount'),
      occurredAt: _date(
        json['occurredAt'],
        'occurredAt',
      )!,
      undoneAt: _date(
        json['undoneAt'],
        'undoneAt',
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // JSON VALIDATION HELPERS
  // ---------------------------------------------------------------------------

  static Map<String, dynamic> _asMap(
      dynamic value,
      String field,
      ) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return value.map(
            (key, value) => MapEntry(
          key.toString(),
          value,
        ),
      );
    }

    throw FormatException('Invalid JSON object: $field');
  }

  static List<dynamic> _asList(
      dynamic value,
      String field,
      ) {
    if (value is List) {
      return value;
    }

    throw FormatException('Invalid JSON array: $field');
  }

  static String _string(
      Map<String, dynamic> json,
      String key,
      ) {
    final value = json[key];

    if (value is String) {
      return value;
    }

    throw FormatException('Invalid string field: $key');
  }

  static int _int(
      Map<String, dynamic> json,
      String key,
      ) {
    final value = json[key];

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    throw FormatException('Invalid integer field: $key');
  }

  static bool _bool(
      Map<String, dynamic> json,
      String key,
      ) {
    final value = json[key];

    if (value is bool) {
      return value;
    }

    throw FormatException('Invalid boolean field: $key');
  }

  static List<String> _stringList(
      dynamic value,
      String field,
      ) {
    return _asList(value, field).map((item) {
      if (item is String) {
        return item;
      }

      throw FormatException(
        'Invalid string in array: $field',
      );
    }).toList();
  }

  static Map<String, int> _intMap(
      dynamic value,
      String field,
      ) {
    final map = _asMap(value, field);

    return map.map((key, value) {
      if (value is! num) {
        throw FormatException(
          'Invalid integer map value: $field.$key',
        );
      }

      return MapEntry(key, value.toInt());
    });
  }

  static DateTime? _date(
      dynamic value,
      String field,
      ) {
    if (value == null) {
      return null;
    }

    if (value is String) {
      return DateTime.parse(value);
    }

    throw FormatException('Invalid date field: $field');
  }

  static T _enumValue<T extends Enum>(
      List<T> values,
      dynamic value,
      String field,
      ) {
    if (value is! String) {
      throw FormatException('Invalid enum field: $field');
    }

    for (final candidate in values) {
      if (candidate.name == value) {
        return candidate;
      }
    }

    throw FormatException(
      'Unknown enum value for $field: $value',
    );
  }
}
