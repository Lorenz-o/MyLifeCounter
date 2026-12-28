import 'dart:convert';
import 'dart:io';

import '../domain/card_catalog_entry.dart';
import '../domain/card_identity.dart';
import '../domain/card_printing.dart';
import 'card_catalog_repository.dart';

class CardCatalogImportProgress {
  const CardCatalogImportProgress({
    required this.importedPrintings,
    required this.skippedCards,
  });

  final int importedPrintings;
  final int skippedCards;
}

class CardCatalogImportService {
  CardCatalogImportService({required this.repository, HttpClient? httpClient})
      : _httpClient = httpClient ?? HttpClient();

  final CardCatalogRepository repository;
  final HttpClient _httpClient;

  Future<CardCatalogImportProgress> importAllCards({
    required void Function(CardCatalogImportProgress progress) onProgress,
  }) async {
    try {
      final metadataRequest = await _httpClient.getUrl(
        Uri.parse('https://api.scryfall.com/bulk-data'),
      );
      _setHeaders(metadataRequest);
      final metadataResponse = await metadataRequest.close();
      if (metadataResponse.statusCode != HttpStatus.ok) {
        throw HttpException(
          'Scryfall bulk-data returned HTTP ${metadataResponse.statusCode}',
        );
      }
      final metadataText = await metadataResponse.transform(utf8.decoder).join();
      final metadata = jsonDecode(metadataText) as Map<String, dynamic>;
      final data = (metadata['data'] as List).cast<Map<String, dynamic>>();
      final allCards = data.firstWhere(
        (item) => item['type'] == 'all_cards',
        orElse: () => throw const FormatException(
          'Scryfall All Cards bulk export is unavailable',
        ),
      );
      final downloadUri = Uri.parse(allCards['download_uri'] as String);
      final downloadRequest = await _httpClient.getUrl(downloadUri);
      _setHeaders(downloadRequest);
      final downloadResponse = await downloadRequest.close();
      if (downloadResponse.statusCode != HttpStatus.ok) {
        throw HttpException(
          'Scryfall card download returned HTTP ${downloadResponse.statusCode}',
        );
      }

      var imported = 0;
      var skipped = 0;
      var batch = <CardCatalogEntry>[];
      await for (final rawCard in decodeCardArray(
        downloadResponse.transform(utf8.decoder),
      )) {
        final entry = _toEntry(rawCard);
        if (entry == null) {
          skipped++;
          continue;
        }
        batch.add(entry);
        if (batch.length >= 200) {
          await repository.importBatch(batch);
          imported += batch.length;
          batch = <CardCatalogEntry>[];
          onProgress(CardCatalogImportProgress(
            importedPrintings: imported,
            skippedCards: skipped,
          ));
        }
      }
      if (batch.isNotEmpty) {
        await repository.importBatch(batch);
        imported += batch.length;
      }
      final result = CardCatalogImportProgress(
        importedPrintings: imported,
        skippedCards: skipped,
      );
      onProgress(result);
      return result;
    } finally {
      _httpClient.close(force: true);
    }
  }

  void _setHeaders(HttpClientRequest request) {
    request.headers.set(
      HttpHeaders.userAgentHeader,
      'MyLifeCounter/1.0 (MTG card catalog import)',
    );
    request.headers.set(
      HttpHeaders.acceptHeader,
      'application/json;q=0.9,*/*;q=0.8',
    );
  }

  static CardCatalogEntry? _toEntry(Map<String, dynamic> raw) {
    final oracleId = raw['oracle_id'] as String?;
    final id = raw['id'] as String?;
    final name = raw['name'] as String?;
    final setCode = raw['set'] as String?;
    final setName = raw['set_name'] as String?;
    final collectorNumber = raw['collector_number']?.toString();
    if ([oracleId, id, name, setCode, setName, collectorNumber]
        .any((value) => value == null || value.trim().isEmpty)) {
      return null;
    }

    final faces = (raw['card_faces'] as List<dynamic>?) ?? const [];
    String faceText(String key) => faces
        .whereType<Map<String, dynamic>>()
        .map((face) => face[key] as String? ?? '')
        .where((value) => value.isNotEmpty)
        .join('\n');
    final typeLine = raw['type_line'] as String? ??
        faceText('type_line');
    if (typeLine.isEmpty) return null;
    final manaCost = raw['mana_cost'] as String? ?? faceText('mana_cost');
    final oracleText = raw['oracle_text'] as String? ?? faceText('oracle_text');
    final colors = (raw['colors'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList();
    final colorIdentity = (raw['color_identity'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList();
    final imageUris = raw['image_uris'] ??
        (faces.isNotEmpty ? faces.first['image_uris'] : null);
    final finishes = (raw['finishes'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toSet();
    final releasedAt = DateTime.tryParse(raw['released_at'] as String? ?? '');

    final identity = CardIdentity(
      oracleId: oracleId!,
      name: name!,
      manaCost: manaCost,
      typeLine: typeLine,
      oracleText: oracleText,
      colors: colors,
      colorIdentity: colorIdentity,
    );
    final printing = CardPrinting(
      id: id!,
      oracleId: oracleId,
      setCode: setCode!,
      setName: setName!,
      collectorNumber: collectorNumber!,
      language: raw['lang'] as String? ?? 'en',
      artist: raw['artist'] as String?,
      releasedAt: releasedAt,
      imageUrisJson: imageUris is Map ? jsonEncode(imageUris) : null,
      printedName: raw['printed_name'] as String?,
      printedTypeLine: raw['printed_type_line'] as String?,
      printedText: raw['printed_text'] as String?,
      isFoil: finishes.contains('foil'),
      isEtched: finishes.contains('etched'),
    );
    return CardCatalogEntry(card: identity, printing: printing);
  }

  static Stream<Map<String, dynamic>> decodeCardArray(
    Stream<String> chunks,
  ) async* {
    var depth = 0;
    var inString = false;
    var escaped = false;
    var started = false;
    var finished = false;
    var buffer = StringBuffer();

    await for (final chunk in chunks) {
      for (var index = 0; index < chunk.length; index++) {
        final char = chunk[index];
        if (!started) {
          if (char == '[') started = true;
          continue;
        }
        if (finished) return;
        if (depth == 0) {
          if (char == '{') {
            depth = 1;
            buffer = StringBuffer()..write(char);
          } else if (char == ']') {
            finished = true;
            return;
          }
          continue;
        }

        buffer.write(char);
        if (inString) {
          if (escaped) {
            escaped = false;
          } else if (char == '\\') {
            escaped = true;
          } else if (char == '"') {
            inString = false;
          }
        } else if (char == '"') {
          inString = true;
        } else if (char == '{' || char == '[') {
          depth++;
        } else if (char == '}' || char == ']') {
          depth--;
          if (depth == 0) {
            final decoded = jsonDecode(buffer.toString());
            if (decoded is Map<String, dynamic>) yield decoded;
            buffer = StringBuffer();
          }
        }
      }
    }
    if (!started || depth != 0 || !finished) {
      throw const FormatException('Scryfall bulk JSON array is incomplete');
    }
  }
}
