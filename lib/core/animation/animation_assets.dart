/// Game moments that map to Lottie + motion presets.
enum GameAnimEvent {
  launch,
  levelStart,
  success,
  failure,
  reward,
  achievement,
  loading,
  onboarding,
}

/// Bundled Lottie paths (Lottie Simple License / free commercial use).
/// See `assets/lottie/LICENSES.md`.
abstract final class AnimationAssets {
  static const String launch = 'assets/lottie/launch.json';
  static const String loading = 'assets/lottie/loading.json';
  static const String loadingAlt = 'assets/lottie/loading_alt.json';
  static const String levelStart = 'assets/lottie/level_start.json';
  static const String success = 'assets/lottie/success.json';
  static const String confetti = 'assets/lottie/confetti.json';
  static const String failure = 'assets/lottie/failure.json';
  static const String failureBounce = 'assets/lottie/failure_bounce.json';
  static const String reward = 'assets/lottie/reward.json';
  static const String achievement = 'assets/lottie/achievement.json';
  static const String onboarding = 'assets/lottie/onboarding.json';
  static const String onboardingCheck = 'assets/lottie/onboarding_check.json';

  static String primaryFor(GameAnimEvent event) => switch (event) {
        GameAnimEvent.launch => launch,
        GameAnimEvent.levelStart => levelStart,
        GameAnimEvent.success => success,
        GameAnimEvent.failure => failure,
        GameAnimEvent.reward => reward,
        GameAnimEvent.achievement => achievement,
        GameAnimEvent.loading => loading,
        GameAnimEvent.onboarding => onboarding,
      };

  static String? secondaryFor(GameAnimEvent event) => switch (event) {
        GameAnimEvent.success => confetti,
        GameAnimEvent.failure => failureBounce,
        GameAnimEvent.reward => confetti,
        GameAnimEvent.achievement => confetti,
        GameAnimEvent.onboarding => onboardingCheck,
        GameAnimEvent.loading => loadingAlt,
        _ => null,
      };

  static List<String> get all => [
        launch,
        loading,
        loadingAlt,
        levelStart,
        success,
        confetti,
        failure,
        failureBounce,
        reward,
        achievement,
        onboarding,
        onboardingCheck,
      ];
}
