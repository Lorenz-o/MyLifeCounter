class Player {
  final String id;
  final String name;
  final DateTime createdAt;
  final String? avatarId;

  Player({
    required this.id,
    required this.name,
    required this.createdAt,
    this.avatarId,
  }) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Player ID cannot be empty');
    }

    if (name.trim().isEmpty) {
      throw ArgumentError.value(name, 'name', 'Player name cannot be empty');
    }
  }

  Player copyWith({String? name, DateTime? createdAt, String? avatarId}) {
    return Player(
      id: id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      avatarId: avatarId ?? this.avatarId,
    );
  }
}
