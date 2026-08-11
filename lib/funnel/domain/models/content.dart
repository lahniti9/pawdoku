class QuizQuestion {
  const QuizQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
}

abstract final class QuizBank {
  static const List<QuizQuestion> questions = [
    QuizQuestion(
      prompt: 'What is the common nickname for Roblox currency?',
      options: ['Robux', 'Coins', 'Gems', 'Credits'],
      correctIndex: 0,
    ),
    QuizQuestion(
      prompt: 'Which symbol is often used for Robux?',
      options: ['R\$', 'RX', 'RB', 'RL'],
      correctIndex: 0,
    ),
    QuizQuestion(
      prompt: 'What does an illustrative consumer rate of 80 RBX per \$1 mean?',
      options: [
        '\$1 buys about 80 Robux',
        '80 Robux equals \$80',
        'You earn 80 real dollars',
        'A hack generates Robux',
      ],
      correctIndex: 0,
    ),
    QuizQuestion(
      prompt: 'DevEx-style payouts are typically…',
      options: [
        'Lower per Robux than consumer buy rates',
        'Higher than store prices',
        'The same as gift cards',
        'Paid in crypto only',
      ],
      correctIndex: 0,
    ),
    QuizQuestion(
      prompt: 'This app’s balance is…',
      options: [
        'A local simulation only',
        'Real Robux from Roblox',
        'Synced to your Roblox account',
        'Redeemable for cash',
      ],
      correctIndex: 0,
    ),
    QuizQuestion(
      prompt: 'Which feature helps compare official-style purchase tiers?',
      options: ['Bundle Compare', 'Scratch Card', 'Meme Corner', 'Streak Badge'],
      correctIndex: 0,
    ),
    QuizQuestion(
      prompt: 'Lucky wheel free spins reset based on…',
      options: [
        'Your device’s local date',
        'Roblox servers',
        'UTC only',
        'Ad views worldwide',
      ],
      correctIndex: 0,
    ),
    QuizQuestion(
      prompt: 'Budget Planner is best used to…',
      options: [
        'Map a Robux goal to a bundle mix',
        'Generate free Robux',
        'Hack limited items',
        'Bypass regional pricing',
      ],
      correctIndex: 0,
    ),
    QuizQuestion(
      prompt: 'Rate Insights compares…',
      options: [
        'Consumer buy vs DevEx-style cash-out math',
        'Live stock markets',
        'Crypto wallets',
        'Friend leaderboards only',
      ],
      correctIndex: 0,
    ),
    QuizQuestion(
      prompt: 'Is this app affiliated with Roblox Corporation?',
      options: [
        'No — it is an unofficial fan tool',
        'Yes — official partner',
        'Yes — owned by Roblox',
        'Only on Android',
      ],
      correctIndex: 0,
    ),
  ];
}

class MemeCard {
  const MemeCard({
    required this.title,
    required this.punchline,
    required this.emoji,
  });

  final String title;
  final String punchline;
  final String emoji;
}

abstract final class MemeBank {
  static const List<MemeCard> memes = [
    MemeCard(
      title: 'When the limited drops',
      punchline: 'Me refreshing every 0.2 seconds like it helps.',
      emoji: '🛒',
    ),
    MemeCard(
      title: 'Budget vs wishlist',
      punchline: 'Goal: 400 RBX. Cart: 10,000 RBX.',
      emoji: '😅',
    ),
    MemeCard(
      title: 'Trading 101',
      punchline: '“Fair trade?” *offers cardboard hat*',
      emoji: '🎩',
    ),
    MemeCard(
      title: 'Streak energy',
      punchline: 'Opened the app just so the flame doesn’t die.',
      emoji: '🔥',
    ),
    MemeCard(
      title: 'Calculator flex',
      punchline: 'Converted \$9.99 to RBX… still staring at the wishlist.',
      emoji: '🧮',
    ),
    MemeCard(
      title: 'DevEx dreams',
      punchline: 'Illustrative payout ≠ vacation fund. Still fun to compare.',
      emoji: '✈️',
    ),
    MemeCard(
      title: 'Quiz warrior',
      punchline: 'Got 10/10 and somehow still bought the wrong bundle.',
      emoji: '🧠',
    ),
    MemeCard(
      title: 'Spin results',
      punchline: 'Wheel: “+5”. Heart: “+5,000 please.”',
      emoji: '🎡',
    ),
  ];
}

/// Scratch card prize weights (points added to local balance).
abstract final class ScratchPrizes {
  static const List<(int pts, int weight)> table = [
    (5, 30),
    (10, 25),
    (25, 20),
    (50, 12),
    (100, 8),
    (250, 4),
    (500, 1),
  ];
}

abstract final class WheelPrizes {
  static const List<(String label, int pts)> segments = [
    ('5', 5),
    ('10', 10),
    ('25', 25),
    ('50', 50),
    ('100', 100),
    ('15', 15),
    ('75', 75),
    ('Try again', 0),
  ];
}
