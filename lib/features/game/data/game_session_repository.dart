
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/game.dart';
import '../domain/game_action.dart';
import '../domain/table_configuration.dart';
import 'game_json_codec.dart';
import 'game_session_state_codec.dart';

class StoredGameSession {
  final Game game;
  final List<GameAction> actions;
  final TableConfiguration tableConfiguration;
  final List<GameUndoEntry> undoEntries;

  StoredGameSession({
    required this.game,
    required List<GameAction> actions,
    required this.tableConfiguration,
    required List<GameUndoEntry> undoEntries,
  }) : actions = List.unmodifiable(actions),
        undoEntries = List.unmodifiable(undoEntries);
}

class GameSessionRepository {
  final AppDatabase appDatabase;
  final GameJsonCodec codec;
  final GameSessionStateCodec stateCodec;

  GameSessionRepository({
    required this.appDatabase,
    this.codec = const GameJsonCodec(),
    this.stateCodec = const GameSessionStateCodec(),
  });

  Database get _db => appDatabase.database;

  Future<void> save({
    required Game game,
    required List<GameAction> actions,
    required TableConfiguration tableConfiguration,
    required List<GameUndoEntry> undoEntries,
  }) async {
    final now = DateTime.now().toIso8601String();

    final state = GameSessionState(
      tableConfiguration: tableConfiguration,
      undoEntries: undoEntries,
    );

    await _db.transaction((transaction) async {
      await transaction.insert(
        'game_sessions',
        {
          'id': game.id,
          'status': game.status.name,
          'format': game.format.name,
          'game_json': codec.encodeGame(game),
          'actions_json': codec.encodeActions(actions),
          'undo_json': stateCodec.encode(state),
          'created_at': game.createdAt.toIso8601String(),
          'updated_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<StoredGameSession?> loadSession(String gameId) async {
    final rows = await _db.query(
      'game_sessions',
      where: 'id = ?',
      whereArgs: [gameId],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    final row = rows.first;

    final game = codec.decodeGame(
      row['game_json'] as String,
    );

    final state = stateCodec.decode(
      row['undo_json'] as String,
    );

    if (state.tableConfiguration.playerCount != game.players.length) {
      throw const FormatException(
        'Saved table configuration does not match game players',
      );
    }

    return StoredGameSession(
      game: game,
      actions: codec.decodeActions(
        row['actions_json'] as String,
      ),
      tableConfiguration: state.tableConfiguration,
      undoEntries: state.undoEntries,
    );
  }

  /// Elimina le sessioni non concluse all'avvio dell'app.
  /// Una partita interrotta dalla chiusura dell'app non viene ripresa.
  Future<void> clearActiveSessions() async {
    await _db.delete(
      'game_sessions',
      where: 'status IN (?, ?)',
      whereArgs: ['preparing', 'inProgress'],
    );
  }

  /// Carica la sessione più recente che può essere ripresa.
  /// Sono recuperabili sia le partite in preparazione sia quelle avviate.
  Future<StoredGameSession?> loadActiveSession() async {
    final rows = await _db.query(
      'game_sessions',
      where: 'status IN (?, ?)',
      whereArgs: ['preparing', 'inProgress'],
      orderBy: 'updated_at DESC',
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return loadSession(rows.first['id'] as String);
  }

  Future<List<Game>> loadHistory({int limit = 100}) async {
    if (limit <= 0) {
      throw ArgumentError.value(limit, 'limit');
    }

    final rows = await _db.query(
      'game_sessions',
      where: 'status IN (?, ?, ?)',
      whereArgs: [
        'completed',
        'abandoned',
        'cancelled',
      ],
      orderBy: 'created_at DESC',
      limit: limit,
    );

    return rows.map((row) {
      return codec.decodeGame(row['game_json'] as String);
    }).toList();
  }

  Future<void> deleteSession(String gameId) async {
    await _db.delete(
      'game_sessions',
      where: 'id = ?',
      whereArgs: [gameId],
    );
  }

  Future<List<Game>> loadAllCompletedGames() async {
    final rows = await _db.query(
      'game_sessions',
      where: 'status = ?',
      whereArgs: ['completed'],
      orderBy: 'updated_at DESC',
    );

    return rows.map((row) {
      return codec.decodeGame(row['game_json'] as String);
    }).toList();
  }
  Future<void> close() => appDatabase.close();
}
