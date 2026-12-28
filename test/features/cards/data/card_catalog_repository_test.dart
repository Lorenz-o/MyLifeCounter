import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_life_counter/core/database/app_database.dart';
import 'package:my_life_counter/features/cards/data/card_catalog_repository.dart';
import 'package:my_life_counter/features/cards/domain/card_identity.dart';
import 'package:my_life_counter/features/cards/domain/card_printing.dart';

void main() {
  late Directory temp;
  late AppDatabase db;
  late CardCatalogRepository repository;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('mlc_cards_');
    db = await AppDatabase.openForTesting('${temp.path}${Platform.pathSeparator}cards.db');
    repository = CardCatalogRepository(appDatabase: db);
  });
  tearDown(() async {
    await db.close();
    if (await temp.exists()) await temp.delete(recursive: true);
  });

  CardIdentity identity({String name = 'Lightning Bolt'}) => CardIdentity(
    oracleId: 'oracle-bolt', name: name, manaCost: '{R}', typeLine: 'Instant',
    oracleText: 'Lightning Bolt deals 3 damage to any target.',
    colors: const ['R'], colorIdentity: const ['R'],
  );
  CardPrinting printing({
    String id = 'bolt-en', String oracleId = 'oracle-bolt',
    String setCode = 'lea', String setName = 'Limited Edition Alpha',
    String language = 'en', String artist = 'Christopher Rush',
  }) => CardPrinting(
    id: id, oracleId: oracleId, setCode: setCode, setName: setName,
    collectorNumber: '161', language: language, artist: artist,
    releasedAt: DateTime(1993, 8, 5),
    imageUrisJson: '{"normal":"offline/lea/161.jpg"}',
  );

  test('stores one Oracle identity with multiple printings', () async {
    await repository.saveCard(card: identity(), printings: [
      printing(),
      printing(id: 'bolt-it', setCode: 'lea-it', setName: 'Alpha Edition Italiana', language: 'it'),
    ]);
    final card = await repository.findIdentity('oracle-bolt');
    final printings = await repository.loadPrintings('oracle-bolt');
    expect(card, isNotNull);
    expect(card!.name, 'Lightning Bolt');
    expect(card.colors, ['R']);
    expect(card.colorIdentity, ['R']);
    expect(printings, hasLength(2));
    expect(printings.map((item) => item.language).toSet(), {'en', 'it'});
  });

  test('searches by name, artist, set and language', () async {
    await repository.saveCard(card: identity(), printings: [
      printing(),
      printing(id: 'bolt-it', setCode: 'lea-it', setName: 'Alpha Edition Italiana', language: 'it'),
    ]);
    expect((await repository.search(name: 'lightning')).length, 2);
    expect((await repository.search(artist: 'CHRISTOPHER')).length, 2);
    expect((await repository.search(setCode: 'LEA')).single.printing.id, 'bolt-en');
    expect((await repository.search(language: 'IT')).single.printing.id, 'bolt-it');
    expect((await repository.search(query: 'Alpha Edition')).length, 2);
  });

  test('updating identity does not delete printings omitted from the batch', () async {
    await repository.saveCard(card: identity(), printings: [
      printing(),
      printing(id: 'bolt-it', setCode: 'lea-it', setName: 'Alpha Edition Italiana', language: 'it'),
    ]);
    await repository.saveCard(card: identity(name: 'Lightning Bolt updated'), printings: [
      printing(id: 'bolt-fr', setCode: 'lea-fr', setName: 'Alpha Edition French', language: 'fr'),
    ]);
    expect(await repository.loadPrintings('oracle-bolt'), hasLength(3));
  });

  test('updates card identity without duplicating it', () async {
    await repository.saveCard(card: identity(), printings: [printing()]);
    await repository.saveCard(card: identity(name: 'Lightning Bolt updated'), printings: [printing()]);
    expect(await db.database.query('card_identities'), hasLength(1));
    expect((await repository.findIdentity('oracle-bolt'))!.name, 'Lightning Bolt updated');
    expect(await repository.loadPrintings('oracle-bolt'), hasLength(1));
  });

  test('rejects printing without an existing Oracle identity', () async {
    await expectLater(repository.savePrinting(printing(oracleId: 'missing')), throwsA(isA<Exception>()));
  });

  test('rejects a mismatched batch before writing any rows', () async {
    await expectLater(repository.saveCard(
      card: identity(),
      printings: [printing(), printing(id: 'other', oracleId: 'other-oracle')],
    ), throwsArgumentError);
    expect(await db.database.query('card_identities'), isEmpty);
    expect(await db.database.query('card_printings'), isEmpty);
  });

  test('validates pagination boundaries', () async {
    await expectLater(repository.search(limit: 0), throwsArgumentError);
    await expectLater(repository.search(offset: -1), throwsArgumentError);
  });
}
