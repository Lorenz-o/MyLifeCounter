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
    this.printedName,
    this.printedTypeLine,
    this.printedText,
    this.isFoil = false,
    this.isEtched = false,
  }) {
    final values = [id, oracleId, setCode, setName, collectorNumber, language];
    if (values.any((value) => value.trim().isEmpty)) {
      throw ArgumentError('Printing identifiers, set, number and language are required');
    }
  }

  final String id;
  final String oracleId;
  final String setCode;
  final String setName;
  final String collectorNumber;
  final String language;
  final String? artist;
  final DateTime? releasedAt;
  final String? imageUrisJson;
  final String? printedName;
  final String? printedTypeLine;
  final String? printedText;
  final bool isFoil;
  final bool isEtched;
}
