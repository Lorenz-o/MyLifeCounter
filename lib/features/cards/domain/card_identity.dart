class CardIdentity {
  CardIdentity({
    required this.oracleId,
    required this.name,
    this.manaCost,
    required this.typeLine,
    this.oracleText = '',
    List<String> colors = const [],
    List<String> colorIdentity = const [],
  }) : colors = List.unmodifiable(colors),
       colorIdentity = List.unmodifiable(colorIdentity) {
    if (oracleId.trim().isEmpty || oracleId != oracleId.trim()) {
      throw ArgumentError.value(oracleId, 'oracleId');
    }
    if (name.trim().isEmpty) {
      throw ArgumentError.value(name, 'name');
    }
    if (typeLine.trim().isEmpty) {
      throw ArgumentError.value(typeLine, 'typeLine');
    }
    if (this.colors.any((color) => color.trim().isEmpty) ||
        this.colorIdentity.any((color) => color.trim().isEmpty)) {
      throw ArgumentError('Card colors cannot contain empty values');
    }
  }

  final String oracleId;
  final String name;
  final String? manaCost;
  final String typeLine;
  final String oracleText;
  final List<String> colors;
  final List<String> colorIdentity;
}
