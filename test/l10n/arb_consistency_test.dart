import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const languages = ['de', 'en', 'es', 'fr', 'it', 'pt'];

  Map<String, dynamic> loadArb(String language) {
    final file = File('lib/l10n/app_$language.arb');
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }

  Set<String> translationKeys(Map<String, dynamic> arb) => arb.keys
      .where((key) => !key.startsWith('@'))
      .toSet();

  Map<String, Set<String>> placeholderNames(Map<String, dynamic> arb) {
    final result = <String, Set<String>>{};
    for (final entry in arb.entries) {
      if (!entry.key.startsWith('@') || entry.value is! Map) continue;
      final metadata = entry.value as Map<String, dynamic>;
      final placeholders = metadata['placeholders'];
      if (placeholders is Map) {
        result[entry.key.substring(1)] = placeholders.keys.cast<String>().toSet();
      }
    }
    return result;
  }

  test('all supported languages contain the same translation keys', () {
    final englishKeys = translationKeys(loadArb('en'));

    for (final language in languages) {
      expect(
        translationKeys(loadArb(language)),
        equals(englishKeys),
        reason: 'ARB key coverage differs for $language.',
      );
    }
  });

  test('all supported languages define the same placeholder names', () {
    final englishPlaceholders = placeholderNames(loadArb('en'));

    for (final language in languages) {
      expect(
        placeholderNames(loadArb(language)),
        equals(englishPlaceholders),
        reason: 'ARB placeholder metadata differs for $language.',
      );
    }
  });

  test('all translation values are non-empty strings', () {
    for (final language in languages) {
      final arb = loadArb(language);
      for (final key in translationKeys(arb)) {
        expect(
          arb[key],
          isA<String>().having((value) => value.trim(), 'non-empty value', isNotEmpty),
          reason: 'Missing or empty translation: $language/$key',
        );
      }
    }
  });
}
