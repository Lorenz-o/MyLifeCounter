import 'dart:convert';
import 'dart:typed_data';

import 'app_database.dart';

/// Manual JSON transfer for user-owned data. The card catalogue is intentionally
/// excluded because it can be downloaded again and is not part of user data.
class DatabaseTransferService {
  static const int formatVersion = 1;

  final AppDatabase appDatabase;

  DatabaseTransferService({required this.appDatabase});

  Future<Uint8List> exportJson() async {
    final payload = await appDatabase.database.transaction((txn) async {
      final players = await txn.query('players');
      final sessions = await txn.query('game_sessions');
      return <String, Object?>{
        'format': 'my_life_counter_backup',
        'version': formatVersion,
        'exportedAt': DateTime.now().toUtc().toIso8601String(),
        'players': players,
        'gameSessions': sessions,
      };
    });
    return Uint8List.fromList(utf8.encode(
      const JsonEncoder.withIndent('  ').convert(payload),
    ));
  }

  Future<void> importJson(Uint8List bytes) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw const FormatException('invalidBackupFile');
    }
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != 'my_life_counter_backup' ||
        decoded['version'] != formatVersion) {
      throw const FormatException('unsupportedBackupFile');
    }

    final players = _readRows(
      decoded['players'],
      required: const {'id', 'name', 'created_at'},
      nullable: const {'avatar_id'},
    );
    final sessions = _readRows(
      decoded['gameSessions'],
      required: const {
        'id', 'status', 'format', 'game_json', 'actions_json', 'undo_json',
        'created_at', 'updated_at',
      },
    );

    await appDatabase.database.transaction((txn) async {
      await txn.delete('game_sessions');
      await txn.delete('players');
      for (final row in players) {
        await txn.insert('players', row);
      }
      for (final row in sessions) {
        await txn.insert('game_sessions', row);
      }
    });
  }

  List<Map<String, Object?>> _readRows(
    Object? value, {
    required Set<String> required,
    Set<String> nullable = const {},
  }) {
    final allowed = required.union(nullable);
    if (value is! List) throw const FormatException('invalidBackupFile');

    return value.map((item) {
      if (item is! Map) throw const FormatException('invalidBackupFile');
      final row = <String, Object?>{};
      for (final entry in item.entries) {
        final key = entry.key;
        final fieldValue = entry.value;
        if (key is! String || !allowed.contains(key)) {
          throw const FormatException('invalidBackupFile');
        }
        if (fieldValue is! String &&
            !(nullable.contains(key) && fieldValue == null)) {
          throw const FormatException('invalidBackupFile');
        }
        row[key] = fieldValue;
      }
      if (!row.keys.toSet().containsAll(required) ||
          row['id'] is! String ||
          (row['id'] as String).trim().isEmpty) {
        throw const FormatException('invalidBackupFile');
      }
      return row;
    }).toList();
  }
}
