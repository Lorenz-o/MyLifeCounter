import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:my_life_counter/features/cards/data/card_catalog_import_service.dart';
import 'package:my_life_counter/features/cards/data/card_catalog_repository.dart';
import 'package:my_life_counter/features/cards/domain/card_catalog_entry.dart';
import 'package:my_life_counter/features/cards/domain/card_identity.dart';
import 'package:my_life_counter/features/cards/domain/card_printing.dart';

void main() {
  test('streams card objects from a JSON array split across chunks', () async {
    const chunks = [
      '[{"name":"Lightning ',
      'Bolt","nested":{"faces":[{"text":"A closing } brace"}]}},',
      '{"name":"Foudre"}]',
    ];

    final cards = await CardCatalogImportService.decodeCardArray(
      Stream<String>.fromIterable(chunks),
    ).toList();

    expect(cards, hasLength(2));
    expect(cards.first['name'], 'Lightning Bolt');
    expect(cards.last['name'], 'Foudre');
  });

  test('imports localized printings in batches and searches printed names',
      () async {
    final directory = await Directory.systemTemp.createTemp('mlc_import_');
    final database = await AppDatabase.openForTesting(
      '${directory.path}${Platform.pathSeparator}cards.db',
    );
    addTearDown(() async {
      await database.close();
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });
    final repository = CardCatalogRepository(appDatabase: database);
    final identity = CardIdentity(
      oracleId: 'oracle-bolt',
      name: 'Lightning Bolt',
      typeLine: 'Instant',
      manaCost: '{R}',
      oracleText: 'Lightning Bolt deals 3 damage to any target.',
      colors: const ['R'],
      colorIdentity: const ['R'],
    );
    final printing = CardPrinting(
      id: 'bolt-it',
      oracleId: 'oracle-bolt',
      setCode: 'lea',
      setName: 'Limited Edition Alpha',
      collectorNumber: '161',
      language: 'it',
      printedName: 'Fulmine',
      printedTypeLine: 'Istantaneo',
      printedText: 'Fulmine infligge 3 danni a un qualsiasi bersaglio.',
    );

    await repository.importBatch([
      CardCatalogEntry(card: identity, printing: printing),
    ]);

    expect(await repository.countIdentities(), 1);
    expect(await repository.countPrintings(), 1);
    final results = await repository.search(name: 'Fulmine', language: 'it');
    expect(results, hasLength(1));
    expect(results.single.printing.printedName, 'Fulmine');
    expect(results.single.printing.printedText, contains('3 danni'));
  });
}
