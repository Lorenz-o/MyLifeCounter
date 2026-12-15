enum TableLayoutPreset {
  oneColumn(1),
  twoColumns(2),
  threeColumns(3);

  const TableLayoutPreset(this.columns);

  final int columns;
}

class TableConfiguration {
  static const int minPlayers = 2;
  static const int maxPlayers = 6;

  final int playerCount;
  final TableLayoutPreset layout;
  final Set<int> rotatedPlayers;

  TableConfiguration({
    required this.playerCount,
    this.layout = TableLayoutPreset.twoColumns,
    Set<int> rotatedPlayers = const {},
  }) : rotatedPlayers = Set.unmodifiable(rotatedPlayers) {
    if (playerCount < minPlayers || playerCount > maxPlayers) {
      throw ArgumentError.value(
        playerCount,
        'playerCount',
        'Player count must be between $minPlayers and $maxPlayers.',
      );
    }

    if (rotatedPlayers.any((index) => index < 0 || index >= playerCount)) {
      throw ArgumentError.value(
        rotatedPlayers,
        'rotatedPlayers',
        'Rotation indices must reference existing players.',
      );
    }
  }

  int get columns => layout.columns;

  int get rows => (playerCount / columns).ceil();

  bool isPlayerRotated(int playerIndex) {
    _validatePlayerIndex(playerIndex);
    return rotatedPlayers.contains(playerIndex);
  }

  TableConfiguration togglePlayerRotation(int playerIndex) {
    _validatePlayerIndex(playerIndex);

    final updated = Set<int>.from(rotatedPlayers);

    if (!updated.add(playerIndex)) {
      updated.remove(playerIndex);
    }

    return copyWith(rotatedPlayers: updated);
  }

  TableConfiguration copyWith({
    int? playerCount,
    TableLayoutPreset? layout,
    Set<int>? rotatedPlayers,
  }) {
    return TableConfiguration(
      playerCount: playerCount ?? this.playerCount,
      layout: layout ?? this.layout,
      rotatedPlayers: rotatedPlayers ?? this.rotatedPlayers,
    );
  }

  void _validatePlayerIndex(int index) {
    if (index < 0 || index >= playerCount) {
      throw RangeError.index(index, List.filled(playerCount, null));
    }
  }
}
