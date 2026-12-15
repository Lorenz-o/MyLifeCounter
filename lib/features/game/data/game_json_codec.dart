
import 'dart:convert';

import '../domain/game.dart';
import '../domain/table_configuration.dart';
import 'game_json_codec.dart';

class GameUndoEntry {
  final int actionIndex;
  final Game gameBefore;

  const GameUndoEntry({
    required this.actionIndex,
    required this.gameBefore,
  });

  Map<String, dynamic> toJson(GameJsonCodec codec) {
    return {
      'actionIndex': actionIndex,
      'gameBefore': codec.gameToJson(gameBefore),
    };
  }

  factory GameUndoEntry.fromJson(
      Map<String, dynamic> json,
      GameJsonCodec codec,
      ) {
    final index = json['actionIndex'];

    if (index is! int || index < 0) {
      throw const FormatException('Invalid undo action index');
    }

    final gameJson = json['gameBefore'];

    if (gameJson is! Map) {
      throw const FormatException('Invalid undo game snapshot');
    }

    return GameUndoEntry(
      actionIndex: index,
      gameBefore: codec.gameFromJson(
        Map<String, dynamic>.from(gameJson),
      ),
    );
  }
}

class GameSessionState {
  final TableConfiguration tableConfiguration;
  final List<GameUndoEntry> undoEntries;

  GameSessionState({
    required this.tableConfiguration,
    required List<GameUndoEntry> undoEntries,
  }) : undoEntries = List.unmodifiable(undoEntries);
}

class GameSessionStateCodec {
  final GameJsonCodec gameCodec;

  const GameSessionStateCodec({
    this.gameCodec = const GameJsonCodec(),
  });

  String encode(GameSessionState state) {
    return jsonEncode({
      'version': 1,
      'tableConfiguration': _tableConfigurationToJson(
        state.tableConfiguration,
      ),
      'undoEntries': state.undoEntries
          .map((entry) => entry.toJson(gameCodec))
          .toList(),
    });
  }

  GameSessionState decode(String source) {
    final decoded = jsonDecode(source);

    if (decoded is! Map) {
      throw const FormatException('Invalid game session state');
    }

    final json = Map<String, dynamic>.from(decoded);

    if (json['version'] != 1) {
      throw const FormatException(
        'Unsupported game session state version',
      );
    }

    final tableJson = json['tableConfiguration'];

    if (tableJson is! Map) {
      throw const FormatException(
        'Invalid table configuration',
      );
    }

    final undoJson = json['undoEntries'];

    if (undoJson is! List) {
      throw const FormatException('Invalid undo entries');
    }

    return GameSessionState(
      tableConfiguration: _tableConfigurationFromJson(
        Map<String, dynamic>.from(tableJson),
      ),
      undoEntries: undoJson.map((item) {
        if (item is! Map) {
          throw const FormatException('Invalid undo entry');
        }

        return GameUndoEntry.fromJson(
          Map<String, dynamic>.from(item),
          gameCodec,
        );
      }).toList(),
    );
  }

  Map<String, dynamic> _tableConfigurationToJson(
      TableConfiguration configuration,
      ) {
    return {
      'playerCount': configuration.playerCount,
      'layout': configuration.layout.name,
      'rotatedPlayers': configuration.rotatedPlayers.toList()..sort(),
    };
  }

  TableConfiguration _tableConfigurationFromJson(
      Map<String, dynamic> json,
      ) {
    final playerCount = json['playerCount'];
    final layoutName = json['layout'];
    final rotations = json['rotatedPlayers'];

    if (playerCount is! int ||
        layoutName is! String ||
        rotations is! List ||
        rotations.any((value) => value is! int)) {
      throw const FormatException(
        'Invalid table configuration fields',
      );
    }

    final layout = TableLayoutPreset.values.where(
          (candidate) => candidate.name == layoutName,
    );

    if (layout.isEmpty) {
      throw FormatException('Unknown table layout: $layoutName');
    }

    return TableConfiguration(
      playerCount: playerCount,
      layout: layout.first,
      rotatedPlayers: rotations.cast<int>().toSet(),
    );
  }
}
