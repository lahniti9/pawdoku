/// One onboarding question with Pawdoku display copy baked in.
///
/// Strings here are the source of truth shown in the UI (not RBX kit keys).
class OnboardingQuestion {
  const OnboardingQuestion({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.options,
  });

  final String id;
  final String title;
  final String subtitle;

  /// Option id → label shown on screen.
  final Map<String, String> options;
}

/// Short Pawdoku personalization questionnaire (5 questions).
abstract final class OnboardingQuestionnaire {
  static const List<OnboardingQuestion> questions = [
    OnboardingQuestion(
      id: 'experience',
      title: 'How familiar are you with logic puzzles?',
      subtitle: 'We’ll pace tips and early levels to match you.',
      options: {
        'experience_new': 'Brand new — first time',
        'experience_some': 'I’ve tried a few Sudoku-style games',
        'experience_regular': 'I play puzzles regularly',
        'experience_pro': 'I’m a logic-puzzle pro',
      },
    ),
    OnboardingQuestion(
      id: 'focus',
      title: 'What brings you to Pawdoku?',
      subtitle: 'Pick the vibe that fits you best.',
      options: {
        'focus_relax': 'Relax and unwind',
        'focus_brain': 'Brain training',
        'focus_habit': 'A fun daily habit',
        'focus_cats': 'A cute challenge with cats',
        'focus_hard': 'Beating harder boards',
      },
    ),
    OnboardingQuestion(
      id: 'goal',
      title: 'What’s your main goal right now?',
      subtitle: 'We’ll highlight the right path first.',
      options: {
        'goal_learn': 'Learn the rules clearly',
        'goal_levels': 'Clear levels one by one',
        'goal_streak': 'Build a daily streak',
        'goal_quick': 'Quick sessions on the go',
        'goal_master': 'Master the toughest puzzles',
      },
    ),
    OnboardingQuestion(
      id: 'playtime',
      title: 'How long do you usually play?',
      subtitle: 'Helps us suggest session-friendly levels.',
      options: {
        'play_5': 'About 5 minutes',
        'play_15': '10 – 15 minutes',
        'play_30': '20 – 30 minutes',
        'play_long': 'Longer focus sessions',
        'play_spare': 'Whenever I have a spare moment',
      },
    ),
    OnboardingQuestion(
      id: 'difficulty',
      title: 'Preferred challenge level?',
      subtitle: 'You can always change pace later.',
      options: {
        'diff_easy': 'Easy start',
        'diff_balanced': 'Balanced',
        'diff_hard': 'Bring on hard boards',
        'diff_surprise': 'Surprise me',
      },
    ),
  ];
}
