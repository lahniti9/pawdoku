import '../achievements/achievement_catalog.dart';

/// App Store Connect / Play Games IDs for Game Center integration.
///
/// Create matching achievements & leaderboards in App Store Connect →
/// your app → Game Center before shipping. IDs must match exactly.
abstract final class GameCenterIds {
  static const saveName = 'pawdoku_progress';

  static const leaderboardTotalWins = 'pawdoku_total_wins';
  static const leaderboardBestScore = 'pawdoku_best_score';

  static const Map<String, String> achievementIds = {
    AchievementCatalog.firstWin: 'pawdoku_first_win',
    AchievementCatalog.perfectClear: 'pawdoku_perfect_clear',
    AchievementCatalog.streak3: 'pawdoku_streak_3',
    AchievementCatalog.streak7: 'pawdoku_streak_7',
    AchievementCatalog.levels10: 'pawdoku_levels_10',
    AchievementCatalog.levels25: 'pawdoku_levels_25',
    AchievementCatalog.noHintsWin: 'pawdoku_no_hints_win',
  };

  static String? achievementIdFor(String localId) => achievementIds[localId];
}
