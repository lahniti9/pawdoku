/// Local achievement definitions unlocked during play / check-in.
class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.titleKey,
    required this.subtitleKey,
  });

  final String id;
  /// ARB getter name hint — UI maps id → localized strings.
  final String titleKey;
  final String subtitleKey;
}

abstract final class AchievementCatalog {
  static const firstWin = 'first_win';
  static const perfectClear = 'perfect_clear';
  static const streak3 = 'streak_3';
  static const streak7 = 'streak_7';
  static const levels10 = 'levels_10';
  static const levels25 = 'levels_25';
  static const noHintsWin = 'no_hints_win';

  static const List<AchievementDef> all = [
    AchievementDef(
      id: firstWin,
      titleKey: 'achFirstWin',
      subtitleKey: 'achFirstWinSub',
    ),
    AchievementDef(
      id: perfectClear,
      titleKey: 'achPerfect',
      subtitleKey: 'achPerfectSub',
    ),
    AchievementDef(
      id: streak3,
      titleKey: 'achStreak3',
      subtitleKey: 'achStreak3Sub',
    ),
    AchievementDef(
      id: streak7,
      titleKey: 'achStreak7',
      subtitleKey: 'achStreak7Sub',
    ),
    AchievementDef(
      id: levels10,
      titleKey: 'achLevels10',
      subtitleKey: 'achLevels10Sub',
    ),
    AchievementDef(
      id: levels25,
      titleKey: 'achLevels25',
      subtitleKey: 'achLevels25Sub',
    ),
    AchievementDef(
      id: noHintsWin,
      titleKey: 'achNoHints',
      subtitleKey: 'achNoHintsSub',
    ),
  ];

  static AchievementDef? byId(String id) {
    for (final a in all) {
      if (a.id == id) return a;
    }
    return null;
  }
}
