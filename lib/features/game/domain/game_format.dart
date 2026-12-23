enum GameFormat {
  commander,
  duelCommander,
  standard,
  pioneer,
  modern,
  legacy,
  vintage,
  pauper,
  brawl,
  twoHeadedGiant,
  twoHeadedGiantCommander,
  draft,
  sealed,
  casual,
  custom,
}

extension GameFormatRules on GameFormat {
  bool get isTwoHeadedGiant =>
      this == GameFormat.twoHeadedGiant ||
          this == GameFormat.twoHeadedGiantCommander;

  bool get usesCommanderDamage =>
      this == GameFormat.commander ||
          this == GameFormat.twoHeadedGiantCommander;

  bool get hasCommanderIdentity =>
      this == GameFormat.commander ||
          this == GameFormat.duelCommander ||
          this == GameFormat.twoHeadedGiantCommander ||
          this == GameFormat.brawl;
}
