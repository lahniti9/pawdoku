// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Pawdoku';

  @override
  String get appTagline => 'Cute Territory Brain Game';

  @override
  String get play => 'Play';

  @override
  String continueLevel(int level) {
    return 'Continue Level $level';
  }

  @override
  String get levels => 'Levels';

  @override
  String get settings => 'Settings';

  @override
  String get cleared => 'Cleared';

  @override
  String get streak => 'Streak';

  @override
  String get wins => 'Wins';

  @override
  String levelLabel(int level) {
    return 'Level $level';
  }

  @override
  String scoreLabel(int score) {
    return 'Score $score';
  }

  @override
  String get ruleColor => '1 Cat per color';

  @override
  String get ruleRowCol => '1 Cat per column and row';

  @override
  String get ruleTouch => 'Cats cannot touch';

  @override
  String get tutorialWelcomeTitle => 'Welcome to Pawdoku';

  @override
  String get tutorialWelcomeBody =>
      'Place cats with simple territory rules. A quick tutorial will walk you through the board.';

  @override
  String get tutorialWelcomeCta => 'Show me how';

  @override
  String get leavePuzzle => 'Leave puzzle?';

  @override
  String get leaveProgress => 'Progress on this attempt will be lost.';

  @override
  String get stay => 'Stay';

  @override
  String get leave => 'Leave';

  @override
  String get gotIt => 'Got it!';

  @override
  String get wellDone => 'Well done!';

  @override
  String get onlyOneCatPer => 'Only one cat per ';

  @override
  String get color => 'color';

  @override
  String get doubleTap => 'Double-tap';

  @override
  String get toPlaceCat => ' to place the cat on a cell.';

  @override
  String get tryGlowingCell => 'Try it on the glowing cell';

  @override
  String get nice => 'Nice! ';

  @override
  String get catsCantSame => 'Cats can\'t be in the ';

  @override
  String get sameRowCol => 'same row or column';

  @override
  String get tapEmptyExclude => 'Tap empty cells to exclude them.';

  @override
  String get noCatsCanBe => 'No cats can be ';

  @override
  String get adjacent => 'adjacent';

  @override
  String get toEachOther => ' to each other.';

  @override
  String get tapGlowingExclude => 'Tap the glowing cells to exclude them.';

  @override
  String get findThe => 'Find the ';

  @override
  String get last => 'last';

  @override
  String get catsExclaim => ' cats!';

  @override
  String get toPlaceACat => ' to place a cat';

  @override
  String catsPlaced(int placed, int total) {
    return '$placed/$total cats placed';
  }

  @override
  String get excellentMastered => 'Excellent! You\'ve mastered the rules!';

  @override
  String get startGame => 'Start Game';

  @override
  String get outOfFish => 'Out of Fish';

  @override
  String get everyMoveCounts => 'Every move counts —\ntry again!';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get home => 'Home';

  @override
  String get surgical => 'Surgical';

  @override
  String get precisionZero => 'Precision logic with absolutely\nzero mistakes!';

  @override
  String crackedLevel(int level) {
    return 'You cracked Level $level\nwith style!';
  }

  @override
  String get purrfect => 'Purrfect!';

  @override
  String get brilliant => 'Brilliant!';

  @override
  String get clawtastic => 'Clawtastic!';

  @override
  String get meowvelous => 'Meowvelous!';

  @override
  String get replay => 'Replay';

  @override
  String get continueBtn => 'Continue';

  @override
  String get dailyStreak => 'Daily Streak';

  @override
  String get currentStreak => 'Current Streak';

  @override
  String bestStreak(int best) {
    return 'Best Streak: $best';
  }

  @override
  String get tapTheSun => 'Tap the sun, spark your streak!';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get languageSubtitle => 'You can change this later in Settings.';

  @override
  String get confirmLanguage => 'Continue';

  @override
  String get howToPlay => 'How to play';

  @override
  String get replayTutorial => 'Replay beginner tutorial';

  @override
  String get howToPlayBody =>
      'Double-tap to place a cat. Single-tap to mark an X. You have 3 fish — wrong guesses cost one! Use hints and undo from the buttons below the board.';

  @override
  String get findTheCats => 'Find the Cats';

  @override
  String get cuteAndFun => 'Cute and Fun';

  @override
  String get language => 'Language';

  @override
  String get coachDoubleTap => 'Double-tap a tile to place a cat';

  @override
  String get coachMarkX => 'Tap once to mark an X';

  @override
  String get coachNoTouch => 'Cats need space — they cannot touch!';

  @override
  String get skip => 'Skip';

  @override
  String get back => 'Back';

  @override
  String get dayFri => 'FRI';

  @override
  String get daySat => 'SAT';

  @override
  String get daySun => 'SUN';

  @override
  String get dayMon => 'MON';

  @override
  String get dayTue => 'TUE';

  @override
  String get dayWed => 'WED';

  @override
  String get dayThu => 'THU';

  @override
  String get paused => 'Paused';

  @override
  String get resume => 'Resume';

  @override
  String get restart => 'Restart';

  @override
  String get statistics => 'Statistics';

  @override
  String get newBestScore => 'New best score!';

  @override
  String get newBestTime => 'New best time!';

  @override
  String timeStat(String time) {
    return 'Time $time';
  }

  @override
  String scoreStat(int score) {
    return 'Score $score';
  }

  @override
  String get losses => 'Losses';

  @override
  String get perfects => 'Perfects';

  @override
  String get playTime => 'Play time';

  @override
  String get achievements => 'Achievements';

  @override
  String get bestScoresTitle => 'Best scores';

  @override
  String get achFirstWin => 'First Win';

  @override
  String get achFirstWinSub => 'Clear your first level';

  @override
  String get achPerfect => 'Perfect Clear';

  @override
  String get achPerfectSub => 'Finish with all fish remaining';

  @override
  String get achStreak3 => 'On a Roll';

  @override
  String get achStreak3Sub => '3-day daily streak';

  @override
  String get achStreak7 => 'Week of Whiskers';

  @override
  String get achStreak7Sub => '7-day daily streak';

  @override
  String get achLevels10 => 'Cat Cadet';

  @override
  String get achLevels10Sub => 'Clear 10 levels';

  @override
  String get achLevels25 => 'Paw Pro';

  @override
  String get achLevels25Sub => 'Clear 25 levels';

  @override
  String get achNoHints => 'Pure Logic';

  @override
  String get achNoHintsSub => 'Win a level without hints';

  @override
  String get locked => 'Locked';

  @override
  String get pause => 'Pause';

  @override
  String get share => 'Share';

  @override
  String get resumePuzzle => 'Resume';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get remindDaily => 'Remind me daily';

  @override
  String get muteAll => 'Mute all';

  @override
  String get musicLabel => 'Music';

  @override
  String get soundEffects => 'Sound effects';

  @override
  String get hapticsLabel => 'Haptic feedback';

  @override
  String get highlightRules => 'Highlight rules';

  @override
  String get confirmLeave => 'Confirm before leaving';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get support => 'Support';

  @override
  String get streakReminders => 'Streak reminders';

  @override
  String get offlinePack => 'Offline puzzle pack';

  @override
  String shareWinText(int level, int score, String time) {
    return 'I cleared Pawdoku Level $level with score $score in $time! Can you beat me?';
  }

  @override
  String get muteAllSubtitle => 'Silence music and sound effects';

  @override
  String get musicSubtitle => 'Cozy looping background tracks';

  @override
  String get sfxSubtitle => 'Taps, placements, wins, and mistakes';

  @override
  String get hapticsSubtitle => 'Vibrate on moves and mistakes';

  @override
  String get highlightRulesSubtitle => 'Outline the relevant rule card';

  @override
  String get streakRemindersSubtitle => 'Daily nudge around 7 PM';

  @override
  String get undo => 'Undo';

  @override
  String get hint => 'Hint';

  @override
  String get watchAdForHint => 'Watch ad for hint';

  @override
  String get watchAdForHintTitle => 'Need a hint?';

  @override
  String get watchAdForHintBody =>
      'Watch a short ad to unlock one extra hint for this puzzle.';

  @override
  String get watchAdForUndo => 'Watch ad for undo';

  @override
  String get watchAdForUndoTitle => 'Need an undo?';

  @override
  String get watchAdForUndoBody =>
      'Watch a short ad to unlock one extra undo for this puzzle.';

  @override
  String get watchAd => 'Watch ad';

  @override
  String get adNotReady => 'Ad isn’t ready yet. Try again in a moment.';

  @override
  String get extraHintGranted => 'Extra hint unlocked!';

  @override
  String get extraUndoGranted => 'Extra undo unlocked!';

  @override
  String get cancel => 'Cancel';

  @override
  String levelStartMessage(int level) {
    return 'Level $level';
  }

  @override
  String get cellCatSemantic => 'Cat placed. Double tap to remove.';

  @override
  String get cellBlockedSemantic => 'Marked empty. Tap to clear.';

  @override
  String get cellEmptySemantic => 'Empty tile. Tap for X, double tap for cat.';

  @override
  String get streakNotifTitle => 'Daily Streak';

  @override
  String get streakNotifBody =>
      'Keep your streak going — claim today\'s check-in!';

  @override
  String get streakNotifChannel => 'Streak reminders';

  @override
  String get continueShortcut => 'Continue';

  @override
  String get streakShortcut => 'Daily Streak';

  @override
  String get contactSupport => 'Email support';

  @override
  String get gameCenterLeaderboards => 'Leaderboards';

  @override
  String get gameCenterAchievements => 'Game Center Achievements';

  @override
  String get gameCenterSubtitle =>
      'Compare scores with friends via Game Center';

  @override
  String get privacyPolicyBody =>
      'Pawdoku is an offline-first puzzle game that includes optional advertising.\n\nData we store on your device\n• Game progress, settings, language, and optional mid-level session saves using on-device storage.\n• Achievement and streak information.\n\nAdvertising (Google AdMob)\n• Pawdoku shows banner, interstitial, rewarded, and app-open ads via Google AdMob.\n• Google and its partners may collect device identifiers (such as IDFA on iOS when you allow tracking), advertising data, and interaction data to serve and measure ads, including personalized ads where permitted.\n• In regions that require it, we present a consent form (UMP). On iOS you may also see Apple’s App Tracking Transparency prompt.\n• You can change tracking permission in system Settings. Limited or non-personalized ads may still be shown when tracking is declined or consent is not granted.\n• Learn more in Google’s advertising policies and privacy resources: https://policies.google.com/privacy\n\nOptional Game Center\n• If you are signed into Game Center (or Play Games on Android), Pawdoku may sync progress, unlock achievements, and submit leaderboard scores through Apple or Google. You can manage Game Center in system Settings. Play works fully offline without signing in.\n\nOptional notifications\n• If you enable streak reminders, the app may schedule a local notification on your device. These notifications are created locally and are not sent through our servers. You can turn them off anytime in Settings.\n\nWhat we do not do\n• We do not require an account to play.\n• We do not sell your data.\n• We do not collect precise location, contacts, photos, or microphone data.\n\nSharing\n• If you use Share, content you choose is sent through the system share sheet to apps you select.\n• If you contact support by email, your message is handled by your mail provider.\n\nChildren\n• Pawdoku is suitable for general audiences and does not knowingly collect personal information from children beyond what advertising partners may process under applicable law and your choices.\n\nChanges\n• We may update this policy when the app changes. The in-app policy always reflects the current version.\n\nContact\n• Use Support in Settings to reach us by email.';

  @override
  String get loadError => 'Could not load your progress. Starting fresh.';

  @override
  String levelsClearedCount(int cleared, int total) {
    return '$cleared of $total cleared';
  }
}
