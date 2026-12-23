import 'package:my_life_counter/features/game/domain/game_format.dart';

class GameConfiguration {
  static const int minSupportedPlayers = 2;
  static const int maxSupportedPlayers = 6;

  final int startingLife;
  final int minPlayers;
  final int maxPlayers;
  final bool teamMode;
  final bool sharedTeamLife;
  final bool commanderEnabled;
  final List<String> customRules;

  GameConfiguration({
    required this.startingLife,
    required this.minPlayers,
    required this.maxPlayers,
    this.teamMode = false,
    this.sharedTeamLife = false,
    this.commanderEnabled = false,
    List<String> customRules = const [],
  }) : customRules = List.unmodifiable(customRules) {
    if (startingLife <= 0) {
      throw ArgumentError.value(
        startingLife,
        'startingLife',
        'Starting life must be positive',
      );
    }

    if (minPlayers < minSupportedPlayers || minPlayers > maxSupportedPlayers) {
      throw ArgumentError.value(minPlayers, 'minPlayers');
    }

    if (maxPlayers < minPlayers || maxPlayers > maxSupportedPlayers) {
      throw ArgumentError.value(maxPlayers, 'maxPlayers');
    }

    if (sharedTeamLife && !teamMode) {
      throw ArgumentError('Shared team life requires team mode');
    }

    if (customRules.any((rule) => rule.trim().isEmpty)) {
      throw ArgumentError('Custom rules cannot contain empty entries');
    }
  }

  factory GameConfiguration.defaultsFor(GameFormat format) {
    switch (format) {
      case GameFormat.commander:
        return GameConfiguration(
          startingLife: 40,
          minPlayers: 2,
          maxPlayers: 6,
          commanderEnabled: true,
        );

      case GameFormat.standard:
      case GameFormat.pioneer:
      case GameFormat.modern:
      case GameFormat.legacy:
      case GameFormat.vintage:
      case GameFormat.pauper:
      case GameFormat.draft:
      case GameFormat.sealed:
        return GameConfiguration(
          startingLife: 20,
          minPlayers: 2,
          maxPlayers: 2,
        );

      case GameFormat.brawl:
        return GameConfiguration(
          startingLife: 25,
          minPlayers: 2,
          maxPlayers: 2,
          commanderEnabled: true,
        );

      case GameFormat.twoHeadedGiant:
        return GameConfiguration(
          startingLife: 30,
          minPlayers: 4,
          maxPlayers: 4,
          teamMode: true,
          sharedTeamLife: true,
        );

      case GameFormat.twoHeadedGiantCommander:
        return GameConfiguration(
          startingLife: 60,
          minPlayers: 4,
          maxPlayers: 4,
          teamMode: true,
          sharedTeamLife: true,
          commanderEnabled: true,
        );

      case GameFormat.casual:
      case GameFormat.custom:
        return GameConfiguration(
          startingLife: 20,
          minPlayers: 2,
          maxPlayers: 6,
        );
      case GameFormat.duelCommander:
        return GameConfiguration(
          startingLife: 20,
          minPlayers: 2,
          maxPlayers: 2,
          commanderEnabled: true,
        );
    }
  }

  static const Set<GameFormat> officialFormats = {
    GameFormat.commander,
    GameFormat.standard,
    GameFormat.pioneer,
    GameFormat.modern,
    GameFormat.legacy,
    GameFormat.vintage,
    GameFormat.pauper,
    GameFormat.brawl,
    GameFormat.twoHeadedGiant,
    GameFormat.draft,
    GameFormat.sealed,
    GameFormat.duelCommander,
    GameFormat.twoHeadedGiantCommander,
  };

  bool supportsPlayerCount(int count) {
    return count >= minPlayers && count <= maxPlayers;
  }

  GameConfiguration copyWith({
    int? startingLife,
    int? minPlayers,
    int? maxPlayers,
    bool? teamMode,
    bool? sharedTeamLife,
    bool? commanderEnabled,
    List<String>? customRules,
  }) {
    return GameConfiguration(
      startingLife: startingLife ?? this.startingLife,
      minPlayers: minPlayers ?? this.minPlayers,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      teamMode: teamMode ?? this.teamMode,
      sharedTeamLife: sharedTeamLife ?? this.sharedTeamLife,
      commanderEnabled: commanderEnabled ?? this.commanderEnabled,
      customRules: customRules ?? this.customRules,
    );
  }
}
