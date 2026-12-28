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
    if (oracleId.trim().isEmpty || name.trim().isEmpty || typeLine.trim().isEmpty) {
      throw ArgumentError('Oracle ID, card name and type line are required');
    }
    if (this.colors.any((value) => value.trim().isEmpty) ||
        this.colorIdentity.any((value) => value.trim().isEmpty)) {
      throw ArgumentError('Card colors cannot be empty');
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
