import 'package:flutter/material.dart';

/// Positive reinforcement screen shown after a questionnaire answer.
class OnboardingBoost {
  const OnboardingBoost({
    required this.afterQuestionId,
    required this.heroIcon,
    required this.title,
    required this.subtitle,
    required this.perks,
  });

  /// Shown after the user answers this question id.
  final String afterQuestionId;
  final IconData heroIcon;
  final String title;
  final String subtitle;
  final List<OnboardingBoostPerk> perks;
}

class OnboardingBoostPerk {
  const OnboardingBoostPerk({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

/// Celebration moments between questionnaire steps.
abstract final class OnboardingBoosts {
  static const List<OnboardingBoost> all = [
    OnboardingBoost(
      afterQuestionId: 'focus',
      heroIcon: Icons.pets_rounded,
      title: 'Perfect — we’ll match that vibe',
      subtitle: 'Pawdoku adapts tips and flow around what you enjoy.',
      perks: [
        OnboardingBoostPerk(
          icon: Icons.auto_awesome_rounded,
          title: 'Made for you',
          body: 'Guidance stays light or deep based on your answers.',
        ),
        OnboardingBoostPerk(
          icon: Icons.grid_view_rounded,
          title: 'Clear boards',
          body: 'Color regions and cat rules stay easy to read.',
        ),
        OnboardingBoostPerk(
          icon: Icons.favorite_rounded,
          title: 'Feel-good progress',
          body: 'Every cleared board builds momentum.',
        ),
      ],
    ),
    OnboardingBoost(
      afterQuestionId: 'playtime',
      heroIcon: Icons.timer_rounded,
      title: 'Nice — you’ve got a play rhythm',
      subtitle: 'Short or long, Pawdoku fits around your day.',
      perks: [
        OnboardingBoostPerk(
          icon: Icons.psychology_rounded,
          title: 'Smart sessions',
          body: 'Levels that respect your time and focus.',
        ),
        OnboardingBoostPerk(
          icon: Icons.local_fire_department_rounded,
          title: 'Daily streaks',
          body: 'Come back for a quick win and keep the fire going.',
        ),
        OnboardingBoostPerk(
          icon: Icons.emoji_events_rounded,
          title: 'Level by level',
          body: 'Climb the cat boards at your own pace.',
        ),
      ],
    ),
  ];

  static OnboardingBoost? afterQuestion(String questionId) {
    for (final boost in all) {
      if (boost.afterQuestionId == questionId) return boost;
    }
    return null;
  }
}
