/// App-wide constants for Pawdoku.
abstract final class AppConstants {
  static const String appName = 'Pawdoku';
  static const String appFullName = 'Pawdoku: Cat Logic Puzzle';
  static const String appSubtitle = 'Cute Territory Brain Game';
  static const String appTagline = 'Cute Territory Brain Game';
  static const String bundleId = 'com.ismaillahniti.PawdokuCatLogicPuzzle';
  static const String prefsKey = 'pawdoku_progress_v1';
  static const String settingsKey = 'pawdoku_settings_v1';
  static const String sessionKey = 'pawdoku_session_v1';

  static const int maxHearts = 3;
  static const int maxHints = 4;
  static const int maxUndos = 3;
  static const int totalLevels = 100;

  /// Points awarded when a correct cat is placed (before time bonus).
  static const int baseCatScore = 480;

  /// Single tap places / removes an X. Double tap places a cat.
  static const Duration doubleTapWindow = Duration(milliseconds: 320);

  /// In-app support contact (mailto). Must match App Store Support URL page.
  static const String supportEmail = 'lhnitismail@gmail.com';

  /// App Store Connect → Support URL (must show contact email on the live page).
  static const String supportUrl = 'https://sites.google.com/view/pawdokusuppor/home';

  static const String deepLinkScheme = 'pawdoku';
  static const String quickActionContinue =
      'com.ismaillahniti.PawdokuCatLogicPuzzle.continue';
  static const String quickActionStreak =
      'com.ismaillahniti.PawdokuCatLogicPuzzle.streak';
}
