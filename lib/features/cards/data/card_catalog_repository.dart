import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../../../core/database/app_database.dart';
import '../domain/card_catalog_entry.dart';
import '../domain/card_identity.dart';
import '../domain/card_printing.dart';

class CardCatalogRepository {
  CardCatalogRepository({required this.appDatabase});
  final AppDatabase appDatabase;
  Database get _db => appDatabase.database;

  Map<String, Object?> _identityValues(CardIdentity card) => {
    'oracle_id': card.oracleId, 'name': card.name.trim(),
    'mana_cost': card.manaCost, 'type_line': card.typeLine,
    'oracle_text': card.oracleText, 'colors_json': jsonEncode(card.colors),
    'color_identity_json': jsonEncode(card.colorIdentity),
  };

  Map<String, Object?> _printingValues(CardPrinting printing) => {
    'id': printing.id, 'oracle_id': printing.oracleId,
    'set_code': printing.setCode.toLowerCase(), 'set_name': printing.setName,
    'collector_number': printing.collectorNumber,
    'language': printing.language.toLowerCase(), 'artist': printing.artist,
    'released_at': printing.releasedAt?.toIso8601String(),
    'image_uris_json': printing.imageUrisJson,
    'printed_name': printing.printedName,
    'printed_type_line': printing.printedTypeLine,
    'printed_text': printing.printedText,
    'is_foil': printing.isFoil ? 1 : 0, 'is_etched': printing.isEtched ? 1 : 0,
  };

  Future<void> _upsertIdentity(DatabaseExecutor executor, CardIdentity card) async {
    final values = _identityValues(card);
    await executor.rawInsert('''
      INSERT INTO card_identities
      (oracle_id, name, mana_cost, type_line, oracle_text, colors_json, color_identity_json)
      VALUES (?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(oracle_id) DO UPDATE SET
        name=excluded.name, mana_cost=excluded.mana_cost,
        type_line=excluded.type_line, oracle_text=excluded.oracle_text,
        colors_json=excluded.colors_json, color_identity_json=excluded.color_identity_json
    ''', values.values.toList());
  }

  Future<void> saveIdentity(CardIdentity card) async {
    await _upsertIdentity(_db, card);
  }

  Future<void> savePrinting(CardPrinting printing) async {
    await _db.insert('card_printings', _printingValues(printing),
      conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> saveCard({required CardIdentity card, required List<CardPrinting> printings}) async {
    if (printings.any((printing) => printing.oracleId != card.oracleId)) {
      throw ArgumentError('Every printing must belong to the supplied Oracle identity');
    }
    await _db.transaction((transaction) async {
      await _upsertIdentity(transaction, card);
      for (final printing in printings) {
        await transaction.insert('card_printings', _printingValues(printing),
          conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<void> importBatch(List<CardCatalogEntry> entries) async {
    if (entries.isEmpty) return;
    await _db.transaction((transaction) async {
      final batch = transaction.batch();
      for (final entry in entries) {
        if (entry.card.oracleId != entry.printing.oracleId) {
          throw ArgumentError('Card identity and printing Oracle IDs must match');
        }
        final identity = _identityValues(entry.card);
        batch.rawInsert('''
          INSERT INTO card_identities
          (oracle_id, name, mana_cost, type_line, oracle_text, colors_json, color_identity_json)
          VALUES (?, ?, ?, ?, ?, ?, ?)
          ON CONFLICT(oracle_id) DO UPDATE SET
            name=excluded.name, mana_cost=excluded.mana_cost,
            type_line=excluded.type_line, oracle_text=excluded.oracle_text,
            colors_json=excluded.colors_json, color_identity_json=excluded.color_identity_json
        ''', identity.values.toList());
        batch.insert('card_printings', _printingValues(entry.printing),
          conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    });
  }

  Future<int> countIdentities() async {
    final rows = await _db.rawQuery('SELECT COUNT(*) AS count FROM card_identities');
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<int> countPrintings() async {
    final rows = await _db.rawQuery('SELECT COUNT(*) AS count FROM card_printings');
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<List<CardCatalogEntry>> search({
    String? query, String? name, String? artist, String? setCode,
    String? language, int limit = 50, int offset = 0,
  }) async {
    if (limit < 1 || limit > 500) throw ArgumentError.value(limit, 'limit');
    if (offset < 0) throw ArgumentError.value(offset, 'offset');
    final clauses = <String>[];
    final args = <Object?>[];
    final normalizedName = name?.trim();
    if (normalizedName != null && normalizedName.isNotEmpty) {
      clauses.add('(ci.name LIKE ? COLLATE NOCASE OR cp.printed_name LIKE ? COLLATE NOCASE)');
      args.addAll(['%$normalizedName%', '%$normalizedName%']);
    }
    void addLike(String column, String? value) {
      final normalized = value?.trim();
      if (normalized != null && normalized.isNotEmpty) {
        clauses.add('$column LIKE ? COLLATE NOCASE');
        args.add('%$normalized%');
      }
    }
    addLike('cp.artist', artist);
    final set = setCode?.trim().toLowerCase();
    if (set != null && set.isNotEmpty) {
      clauses.add('cp.set_code = ? COLLATE NOCASE');
      args.add(set);
    }
    addLike('cp.language', language);
    final q = query?.trim();
    if (q != null && q.isNotEmpty) {
      final terms = q.split(RegExp(r'\s+')).where((term) => term.isNotEmpty);
      for (final term in terms) {
        clauses.add('(ci.name LIKE ? COLLATE NOCASE OR cp.printed_name LIKE ? COLLATE NOCASE OR cp.artist LIKE ? COLLATE NOCASE OR cp.set_name LIKE ? COLLATE NOCASE OR cp.set_code LIKE ? COLLATE NOCASE OR cp.printed_text LIKE ? COLLATE NOCASE OR cp.printed_type_line LIKE ? COLLATE NOCASE)');
        final pattern = '%$term%';
        args.addAll(List<Object?>.filled(7, pattern));
      }
    }
    final where = clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}';
    final rows = await _db.rawQuery('''
      SELECT ci.oracle_id, ci.name, ci.mana_cost, ci.type_line, ci.oracle_text,
        ci.colors_json, ci.color_identity_json, cp.id AS printing_id,
        cp.set_code, cp.set_name, cp.collector_number, cp.language, cp.artist,
        cp.released_at, cp.image_uris_json, cp.printed_name, cp.printed_type_line,
        cp.printed_text, cp.is_foil, cp.is_etched
      FROM card_printings cp INNER JOIN card_identities ci ON ci.oracle_id=cp.oracle_id
      $where ORDER BY ci.name COLLATE NOCASE, cp.set_code, cp.collector_number
      LIMIT ? OFFSET ?
    ''', [...args, limit, offset]);
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<CardIdentity?> findIdentity(String oracleId) async {
    final rows = await _db.query('card_identities', where: 'oracle_id = ?', whereArgs: [oracleId], limit: 1);
    return rows.isEmpty ? null : _identityFromRow(rows.single);
  }

  Future<List<CardPrinting>> loadPrintings(String oracleId) async {
    final rows = await _db.query('card_printings', where: 'oracle_id = ?', whereArgs: [oracleId],
      orderBy: 'set_code, collector_number');
    return rows.map(_printingFromRow).toList(growable: false);
  }

  CardCatalogEntry _fromRow(Map<String, Object?> row) => CardCatalogEntry(
    card: _identityFromRow(row),
    printing: CardPrinting(
      id: row['printing_id'] as String, oracleId: row['oracle_id'] as String,
      setCode: row['set_code'] as String, setName: row['set_name'] as String,
      collectorNumber: row['collector_number'] as String, language: row['language'] as String,
      artist: row['artist'] as String?, releasedAt: row['released_at'] == null ? null : DateTime.parse(row['released_at'] as String),
      imageUrisJson: row['image_uris_json'] as String?,
      printedName: row['printed_name'] as String?,
      printedTypeLine: row['printed_type_line'] as String?,
      printedText: row['printed_text'] as String?,
      isFoil: row['is_foil'] == 1, isEtched: row['is_etched'] == 1,
    ),
  );

  CardIdentity _identityFromRow(Map<String, Object?> row) => CardIdentity(
    oracleId: row['oracle_id'] as String, name: row['name'] as String,
    manaCost: row['mana_cost'] as String?, typeLine: row['type_line'] as String,
    oracleText: row['oracle_text'] as String,
    colors: (jsonDecode(row['colors_json'] as String) as List).cast<String>(),
    colorIdentity: (jsonDecode(row['color_identity_json'] as String) as List).cast<String>(),
  );

  CardPrinting _printingFromRow(Map<String, Object?> row) => CardPrinting(
    id: row['id'] as String, oracleId: row['oracle_id'] as String,
    setCode: row['set_code'] as String, setName: row['set_name'] as String,
    collectorNumber: row['collector_number'] as String, language: row['language'] as String,
    artist: row['artist'] as String?, releasedAt: row['released_at'] == null ? null : DateTime.parse(row['released_at'] as String),
    imageUrisJson: row['image_uris_json'] as String?,
    printedName: row['printed_name'] as String?,
    printedTypeLine: row['printed_type_line'] as String?,
    printedText: row['printed_text'] as String?,
    isFoil: row['is_foil'] == 1, isEtched: row['is_etched'] == 1,
  );
}
