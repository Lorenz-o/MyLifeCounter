class CardPrinting {
  CardPrinting({
    required this.id,
    required this.oracleId,
    required this.setCode,
    required this.setName,
    required this.collectorNumber,
    required this.language,
    this.artist,
    this.releasedAt,
    this.imageUrisJson,
    this.isFoil = false,
    this.isEtched = false,
  }) {
    for (final entry in {
      'id': id,
      'oracleId': oracleId,
      'setCode': setCode,
      'setName': setName,
      'collectorNumber': collectorNumber,
      'language': language,
    }.entries) {
      if (entry.value.trim().isEmpty) {
        throw ArgumentError.value(entry.value, entry.key);
      }
    }
    if (imageUrisJson != null && imageUrisJson!.trim().isEmpty) {
      throw ArgumentError.value(imageUrisJson, 'imageUrisJson');
    }
  }

  /// Unique identifier for this exact printing (for example, a Scryfall ID).
  final String id;
  final String oracleId;
  final String setCode;
  final String setName;
  final String collectorNumber;
  final String language;
  final String? artist;
  final DateTime? releasedAt;
  final String? imageUrisJson;
  final bool isFoil;
  final bool isEtched;
}
