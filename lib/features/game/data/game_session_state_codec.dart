
import 'dart:convert';

import '../domain/game.dart';
import '../domain/table_configuration.dart';
import 'game_json_codec.dart';

/// Rappresenta uno snapshot del gioco precedente a un'azione,
/// necessario per ripristinare lo stato tramite Undo.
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
    final actionIndex = json['actionIndex'];
    final gameJson = json['gameBefore'];

    if (actionIndex is! int || actionIndex < 0) {
      throw const FormatException(
        'Invalid undo action index',
      );
    }

    if (gameJson is! Map) {
      throw const FormatException(
        'Invalid undo game snapshot',
      );
    }

    return GameUndoEntry(
      actionIndex: actionIndex,
      gameBefore: codec.gameFromJson(
        Map<String, dynamic>.from(gameJson),
      ),
    );
  }
}

/// Stato aggiuntivo della sessione non contenuto nel modello Game.
///
/// Comprende la disposizione del tavolo e gli snapshot necessari
/// per ripristinare la cronologia Undo.
class GameSessionState {
  final TableConfiguration tableConfiguration;
  final List<GameUndoEntry> undoEntries;

  GameSessionState({
    required this.tableConfiguration,
    required List<GameUndoEntry> undoEntries,
  }) : undoEntries = List.unmodifiable(undoEntries);
}

/// Serializza e deserializza lo stato aggiuntivo della sessione.
class GameSessionStateCodec {
  final GameJsonCodec gameCodec;

  const GameSessionStateCodec({
    this.gameCodec = const GameJsonCodec(),
  });

  static const int currentVersion = 1;

  String encode(GameSessionState state) {
    return jsonEncode({
      'version': currentVersion,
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
      throw const FormatException(
        'Invalid game session state',
      );
    }

    final json = Map<String, dynamic>.from(decoded);

    if (json['version'] != currentVersion) {
      throw FormatException(
        'Unsupported game session state version: '
            '${json['version']}',
      );
    }

    final tableJson = json['tableConfiguration'];
    final undoJson = json['undoEntries'];

    if (tableJson is! Map) {
      throw const FormatException(
        'Invalid table configuration',
      );
    }

    if (undoJson is! List) {
      throw const FormatException(
        'Invalid undo entries',
      );
    }

    return GameSessionState(
      tableConfiguration: _tableConfigurationFromJson(
        Map<String, dynamic>.from(tableJson),
      ),
      undoEntries: undoJson.map((item) {
        if (item is! Map) {
          throw const FormatException(
            'Invalid undo entry',
          );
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
    final rotations = configuration.rotatedPlayers.toList()
      ..sort();

    return {
      'playerCount': configuration.playerCount,
      'layout': configuration.layout.name,
      'rotatedPlayers': rotations,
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

    final matchingLayouts = TableLayoutPreset.values.where(
          (layout) => layout.name == layoutName,
    );

    if (matchingLayouts.isEmpty) {
      throw FormatException(
        'Unknown table layout: $layoutName',
      );
    }

    return TableConfiguration(
      playerCount: playerCount,
      layout: matchingLayouts.first,
      rotatedPlayers: rotations.cast<int>().toSet(),
    );
  }
}

