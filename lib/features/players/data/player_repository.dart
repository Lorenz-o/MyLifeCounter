import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../domain/player.dart';

class DuplicatePlayerNameException implements Exception {
  const DuplicatePlayerNameException();
}

class PlayerRepository {
  final AppDatabase appDatabase;

  PlayerRepository({required this.appDatabase});

  Database get _db => appDatabase.database;

  Future<void> save(Player player) async {
    final normalizedName = player.name.trim().toLowerCase();
    final duplicates = await _db.query(
      'players',
      columns: ['id'],
      where: 'LOWER(TRIM(name)) = ? AND id != ?',
      whereArgs: [normalizedName, player.id],
      limit: 1,
    );
    if (duplicates.isNotEmpty) {
      throw const DuplicatePlayerNameException();
    }

    await _db.insert(
      'players',
      {
        'id': player.id,
        'name': player.name.trim(),
        'created_at': player.createdAt.toIso8601String(),
        'avatar_id': player.avatarId,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Player?> findById(String id) async {
    final rows = await _db.query(
      'players',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return _fromRow(rows.first);
  }

  Future<List<Player>> loadAll() async {
    final rows = await _db.query(
      'players',
      orderBy: 'name COLLATE NOCASE ASC',
    );

    return rows.map(_fromRow).toList();
  }

  Future<void> delete(String id) async {
    // Non eliminiamo automaticamente le partite storiche:
    // i riferimenti playerId eventualmente presenti restano negli snapshot.
    await _db.delete(
      'players',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Player _fromRow(Map<String, Object?> row) {
    return Player(
      id: row['id'] as String,
      name: row['name'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
      avatarId: row['avatar_id'] as String?,
    );
  }
}
