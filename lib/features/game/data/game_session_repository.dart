
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/game.dart';
import '../domain/game_action.dart';
import 'game_json_codec.dart';

class StoredGameSession {
  final Game game;
  final List<GameAction> actions;
  final String undoJson;

  StoredGameSession({
    required this.game,
    required List<GameAction> actions,
    required this.undoJson,
  }) : actions = List.unmodifiable(actions);
}

class GameSessionRepository {
  final AppDatabase appDatabase;
  final GameJsonCodec codec;

  GameSessionRepository({
    required this.appDatabase,
    this.codec = const GameJsonCodec(),
  });

  Database get _db => appDatabase.database;

  // ---------------------------------------------------------------------------
  // SAVE
  // ---------------------------------------------------------------------------

  Future<void> save({
    required Game game,
    required List<GameAction> actions,
    required String undoJson,
  }) async {
    final now = DateTime.now().toIso8601String();

    await _db.insert(
      'game_sessions',
      {
        'id': game.id,
        'status': game.status.name,
        'format': game.format.name,
        'game_json': codec.encodeGame(game),
        'actions_json': codec.encodeActions(actions),
        'undo_json': undoJson,
        'created_at': game.createdAt.toIso8601String(),
        'updated_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------------------------------------------------------------------------
  // LOAD ONE SESSION
  // ---------------------------------------------------------------------------

  Future<StoredGameSession?> loadSession(String gameId) async {
    final rows = await _db.query(
      'game_sessions',
      where: 'id = ?',
      whereArgs: [gameId],
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    final row = rows.first;

    return StoredGameSession(
      game: codec.decodeGame(
        row['game_json'] as String,
      ),
      actions: codec.decodeActions(
        row['actions_json'] as String,
      ),
      undoJson: row['undo_json'] as String,
    );
  }

  // ---------------------------------------------------------------------------
  // LOAD ACTIVE SESSION
  // ---------------------------------------------------------------------------

  Future<StoredGameSession?> loadActiveSession() async {
    final rows = await _db.query(
      'game_sessions',
      where: 'status = ?',
      whereArgs: ['inProgress'],
      orderBy: 'updated_at DESC',
      limit: 1,
    );

    if (rows.isEmpty) {
      return null;
    }

    return loadSession(
      rows.first['id'] as String,
    );
  }

  // ---------------------------------------------------------------------------
  // LOAD HISTORY
  // ---------------------------------------------------------------------------

  Future<List<Game>> loadHistory({
    int limit = 100,
  }) async {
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
      return codec.decodeGame(
        row['game_json'] as String,
      );
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // DELETE
  // ---------------------------------------------------------------------------

  Future<void> deleteSession(String gameId) async {
    await _db.delete(
      'game_sessions',
      where: 'id = ?',
      whereArgs: [gameId],
    );
  }

  // ---------------------------------------------------------------------------
  // CLOSE
  // ---------------------------------------------------------------------------

  Future<void> close() {
    return appDatabase.close();
  }
}
