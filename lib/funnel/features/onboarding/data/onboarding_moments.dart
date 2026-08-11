import '../../../../core/animation/animation_assets.dart';

/// Animated bridge screen shown between questionnaire steps.
///
/// These replace "Please wait…" freezes: the user watches Pawdoku-themed
/// motion while interstitial cooldown / fill happens in the background.
class OnboardingMoment {
  const OnboardingMoment({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.lottieAsset,
    this.secondaryLottieAsset,
    this.minVisible = const Duration(milliseconds: 2200),
    this.interstitialPlacement,
  });

  final String id;
  final String title;
  final String subtitle;
  final String lottieAsset;
  final String? secondaryLottieAsset;

  /// Continue stays disabled until this elapses (gives ads time to warm).
  final Duration minVisible;

  /// When set, an interstitial is attempted when leaving this moment.
  final String? interstitialPlacement;
}

/// Moments inserted after leaving a question index (before the next step).
abstract final class OnboardingMoments {
  static const boardPreview = OnboardingMoment(
    id: 'board_preview',
    title: 'One cat per color',
    subtitle: 'Each soft region gets exactly one curious cat.',
    lottieAsset: AnimationAssets.onboarding,
    secondaryLottieAsset: AnimationAssets.onboardingCheck,
    interstitialPlacement: 'onboarding_moment_board',
  );

  static const colorRegions = OnboardingMoment(
    id: 'color_regions',
    title: 'Color regions guide you',
    subtitle: 'Painted areas make the board easy to read at a glance.',
    lottieAsset: AnimationAssets.levelStart,
    secondaryLottieAsset: AnimationAssets.confetti,
    minVisible: Duration(milliseconds: 2400),
    interstitialPlacement: 'onboarding_moment_colors',
  );

  static const readyToPlay = OnboardingMoment(
    id: 'ready_to_play',
    title: 'You’re ready to place cats',
    subtitle: 'Short sessions, soft boards, and a streak that feels good.',
    lottieAsset: AnimationAssets.success,
    secondaryLottieAsset: AnimationAssets.confetti,
    minVisible: Duration(milliseconds: 2400),
    interstitialPlacement: 'onboarding_moment_ready',
  );

  /// After experience (0), goal (2), and difficulty (4 / finish).
  static OnboardingMoment? afterIndex(int questionIndex) {
    return switch (questionIndex) {
      0 => boardPreview,
      2 => colorRegions,
      4 => readyToPlay,
      _ => null,
    };
  }

  /// Shown when leaving a boost before the next question.
  static OnboardingMoment afterBoost(String boostQuestionId) {
    return switch (boostQuestionId) {
      'focus' => const OnboardingMoment(
          id: 'vibe_locked',
          title: 'Your vibe is locked in',
          subtitle: 'We will keep tips light, cute, and on-pace for you.',
          lottieAsset: AnimationAssets.reward,
          secondaryLottieAsset: AnimationAssets.confetti,
          minVisible: Duration(milliseconds: 2000),
          interstitialPlacement: 'onboarding_moment_after_focus_boost',
        ),
      'playtime' => const OnboardingMoment(
          id: 'session_fit',
          title: 'Sessions that fit your day',
          subtitle: 'Pop in for a quick board — or settle in for longer.',
          lottieAsset: AnimationAssets.achievement,
          secondaryLottieAsset: AnimationAssets.confetti,
          minVisible: Duration(milliseconds: 2000),
          interstitialPlacement: 'onboarding_moment_after_play_boost',
        ),
      _ => const OnboardingMoment(
          id: 'keep_going',
          title: 'Nice progress',
          subtitle: 'A few more taps and your board is ready.',
          lottieAsset: AnimationAssets.onboardingCheck,
          minVisible: Duration(milliseconds: 1800),
          interstitialPlacement: 'onboarding_moment_boost',
        ),
    };
  }

  static int get bridgeCount => 3 + 2; // afterIndex moments + boost bridges
}
