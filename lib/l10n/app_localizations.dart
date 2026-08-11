import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('tr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Pawdoku'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Cute Territory Brain Game'**
  String get appTagline;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @continueLevel.
  ///
  /// In en, this message translates to:
  /// **'Continue Level {level}'**
  String continueLevel(int level);

  /// No description provided for @levels.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get levels;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @cleared.
  ///
  /// In en, this message translates to:
  /// **'Cleared'**
  String get cleared;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streak;

  /// No description provided for @wins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get wins;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelLabel(int level);

  /// No description provided for @scoreLabel.
  ///
  /// In en, this message translates to:
  /// **'Score {score}'**
  String scoreLabel(int score);

  /// No description provided for @ruleColor.
  ///
  /// In en, this message translates to:
  /// **'1 Cat per color'**
  String get ruleColor;

  /// No description provided for @ruleRowCol.
  ///
  /// In en, this message translates to:
  /// **'1 Cat per column and row'**
  String get ruleRowCol;

  /// No description provided for @ruleTouch.
  ///
  /// In en, this message translates to:
  /// **'Cats cannot touch'**
  String get ruleTouch;

  /// No description provided for @tutorialWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Pawdoku'**
  String get tutorialWelcomeTitle;

  /// No description provided for @tutorialWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Place cats with simple territory rules. A quick tutorial will walk you through the board.'**
  String get tutorialWelcomeBody;

  /// No description provided for @tutorialWelcomeCta.
  ///
  /// In en, this message translates to:
  /// **'Show me how'**
  String get tutorialWelcomeCta;

  /// No description provided for @leavePuzzle.
  ///
  /// In en, this message translates to:
  /// **'Leave puzzle?'**
  String get leavePuzzle;

  /// No description provided for @leaveProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress on this attempt will be lost.'**
  String get leaveProgress;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it!'**
  String get gotIt;

  /// No description provided for @wellDone.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get wellDone;

  /// No description provided for @onlyOneCatPer.
  ///
  /// In en, this message translates to:
  /// **'Only one cat per '**
  String get onlyOneCatPer;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'color'**
  String get color;

  /// No description provided for @doubleTap.
  ///
  /// In en, this message translates to:
  /// **'Double-tap'**
  String get doubleTap;

  /// No description provided for @toPlaceCat.
  ///
  /// In en, this message translates to:
  /// **' to place the cat on a cell.'**
  String get toPlaceCat;

  /// No description provided for @tryGlowingCell.
  ///
  /// In en, this message translates to:
  /// **'Try it on the glowing cell'**
  String get tryGlowingCell;

  /// No description provided for @nice.
  ///
  /// In en, this message translates to:
  /// **'Nice! '**
  String get nice;

  /// No description provided for @catsCantSame.
  ///
  /// In en, this message translates to:
  /// **'Cats can\'t be in the '**
  String get catsCantSame;

  /// No description provided for @sameRowCol.
  ///
  /// In en, this message translates to:
  /// **'same row or column'**
  String get sameRowCol;

  /// No description provided for @tapEmptyExclude.
  ///
  /// In en, this message translates to:
  /// **'Tap empty cells to exclude them.'**
  String get tapEmptyExclude;

  /// No description provided for @noCatsCanBe.
  ///
  /// In en, this message translates to:
  /// **'No cats can be '**
  String get noCatsCanBe;

  /// No description provided for @adjacent.
  ///
  /// In en, this message translates to:
  /// **'adjacent'**
  String get adjacent;

  /// No description provided for @toEachOther.
  ///
  /// In en, this message translates to:
  /// **' to each other.'**
  String get toEachOther;

  /// No description provided for @tapGlowingExclude.
  ///
  /// In en, this message translates to:
  /// **'Tap the glowing cells to exclude them.'**
  String get tapGlowingExclude;

  /// No description provided for @findThe.
  ///
  /// In en, this message translates to:
  /// **'Find the '**
  String get findThe;

  /// No description provided for @last.
  ///
  /// In en, this message translates to:
  /// **'last'**
  String get last;

  /// No description provided for @catsExclaim.
  ///
  /// In en, this message translates to:
  /// **' cats!'**
  String get catsExclaim;

  /// No description provided for @toPlaceACat.
  ///
  /// In en, this message translates to:
  /// **' to place a cat'**
  String get toPlaceACat;

  /// No description provided for @catsPlaced.
  ///
  /// In en, this message translates to:
  /// **'{placed}/{total} cats placed'**
  String catsPlaced(int placed, int total);

  /// No description provided for @excellentMastered.
  ///
  /// In en, this message translates to:
  /// **'Excellent! You\'ve mastered the rules!'**
  String get excellentMastered;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start Game'**
  String get startGame;

  /// No description provided for @outOfFish.
  ///
  /// In en, this message translates to:
  /// **'Out of Fish'**
  String get outOfFish;

  /// No description provided for @everyMoveCounts.
  ///
  /// In en, this message translates to:
  /// **'Every move counts —\ntry again!'**
  String get everyMoveCounts;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @surgical.
  ///
  /// In en, this message translates to:
  /// **'Surgical'**
  String get surgical;

  /// No description provided for @precisionZero.
  ///
  /// In en, this message translates to:
  /// **'Precision logic with absolutely\nzero mistakes!'**
  String get precisionZero;

  /// No description provided for @crackedLevel.
  ///
  /// In en, this message translates to:
  /// **'You cracked Level {level}\nwith style!'**
  String crackedLevel(int level);

  /// No description provided for @purrfect.
  ///
  /// In en, this message translates to:
  /// **'Purrfect!'**
  String get purrfect;

  /// No description provided for @brilliant.
  ///
  /// In en, this message translates to:
  /// **'Brilliant!'**
  String get brilliant;

  /// No description provided for @clawtastic.
  ///
  /// In en, this message translates to:
  /// **'Clawtastic!'**
  String get clawtastic;

  /// No description provided for @meowvelous.
  ///
  /// In en, this message translates to:
  /// **'Meowvelous!'**
  String get meowvelous;

  /// No description provided for @replay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replay;

  /// No description provided for @continueBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueBtn;

  /// No description provided for @dailyStreak.
  ///
  /// In en, this message translates to:
  /// **'Daily Streak'**
  String get dailyStreak;

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current Streak'**
  String get currentStreak;

  /// No description provided for @bestStreak.
  ///
  /// In en, this message translates to:
  /// **'Best Streak: {best}'**
  String bestStreak(int best);

  /// No description provided for @tapTheSun.
  ///
  /// In en, this message translates to:
  /// **'Tap the sun, spark your streak!'**
  String get tapTheSun;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings.'**
  String get languageSubtitle;

  /// No description provided for @confirmLanguage.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get confirmLanguage;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToPlay;

  /// No description provided for @replayTutorial.
  ///
  /// In en, this message translates to:
  /// **'Replay beginner tutorial'**
  String get replayTutorial;

  /// No description provided for @howToPlayBody.
  ///
  /// In en, this message translates to:
  /// **'Double-tap to place a cat. Single-tap to mark an X. You have 3 fish — wrong guesses cost one! Use hints and undo from the buttons below the board.'**
  String get howToPlayBody;

  /// No description provided for @findTheCats.
  ///
  /// In en, this message translates to:
  /// **'Find the Cats'**
  String get findTheCats;

  /// No description provided for @cuteAndFun.
  ///
  /// In en, this message translates to:
  /// **'Cute and Fun'**
  String get cuteAndFun;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @coachDoubleTap.
  ///
  /// In en, this message translates to:
  /// **'Double-tap a tile to place a cat'**
  String get coachDoubleTap;

  /// No description provided for @coachMarkX.
  ///
  /// In en, this message translates to:
  /// **'Tap once to mark an X'**
  String get coachMarkX;

  /// No description provided for @coachNoTouch.
  ///
  /// In en, this message translates to:
  /// **'Cats need space — they cannot touch!'**
  String get coachNoTouch;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @dayFri.
  ///
  /// In en, this message translates to:
  /// **'FRI'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In en, this message translates to:
  /// **'SAT'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In en, this message translates to:
  /// **'SUN'**
  String get daySun;

  /// No description provided for @dayMon.
  ///
  /// In en, this message translates to:
  /// **'MON'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In en, this message translates to:
  /// **'TUE'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In en, this message translates to:
  /// **'WED'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In en, this message translates to:
  /// **'THU'**
  String get dayThu;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @newBestScore.
  ///
  /// In en, this message translates to:
  /// **'New best score!'**
  String get newBestScore;

  /// No description provided for @newBestTime.
  ///
  /// In en, this message translates to:
  /// **'New best time!'**
  String get newBestTime;

  /// No description provided for @timeStat.
  ///
  /// In en, this message translates to:
  /// **'Time {time}'**
  String timeStat(String time);

  /// No description provided for @scoreStat.
  ///
  /// In en, this message translates to:
  /// **'Score {score}'**
  String scoreStat(int score);

  /// No description provided for @losses.
  ///
  /// In en, this message translates to:
  /// **'Losses'**
  String get losses;

  /// No description provided for @perfects.
  ///
  /// In en, this message translates to:
  /// **'Perfects'**
  String get perfects;

  /// No description provided for @playTime.
  ///
  /// In en, this message translates to:
  /// **'Play time'**
  String get playTime;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @bestScoresTitle.
  ///
  /// In en, this message translates to:
  /// **'Best scores'**
  String get bestScoresTitle;

  /// No description provided for @achFirstWin.
  ///
  /// In en, this message translates to:
  /// **'First Win'**
  String get achFirstWin;

  /// No description provided for @achFirstWinSub.
  ///
  /// In en, this message translates to:
  /// **'Clear your first level'**
  String get achFirstWinSub;

  /// No description provided for @achPerfect.
  ///
  /// In en, this message translates to:
  /// **'Perfect Clear'**
  String get achPerfect;

  /// No description provided for @achPerfectSub.
  ///
  /// In en, this message translates to:
  /// **'Finish with all fish remaining'**
  String get achPerfectSub;

  /// No description provided for @achStreak3.
  ///
  /// In en, this message translates to:
  /// **'On a Roll'**
  String get achStreak3;

  /// No description provided for @achStreak3Sub.
  ///
  /// In en, this message translates to:
  /// **'3-day daily streak'**
  String get achStreak3Sub;

  /// No description provided for @achStreak7.
  ///
  /// In en, this message translates to:
  /// **'Week of Whiskers'**
  String get achStreak7;

  /// No description provided for @achStreak7Sub.
  ///
  /// In en, this message translates to:
  /// **'7-day daily streak'**
  String get achStreak7Sub;

  /// No description provided for @achLevels10.
  ///
  /// In en, this message translates to:
  /// **'Cat Cadet'**
  String get achLevels10;

  /// No description provided for @achLevels10Sub.
  ///
  /// In en, this message translates to:
  /// **'Clear 10 levels'**
  String get achLevels10Sub;

  /// No description provided for @achLevels25.
  ///
  /// In en, this message translates to:
  /// **'Paw Pro'**
  String get achLevels25;

  /// No description provided for @achLevels25Sub.
  ///
  /// In en, this message translates to:
  /// **'Clear 25 levels'**
  String get achLevels25Sub;

  /// No description provided for @achNoHints.
  ///
  /// In en, this message translates to:
  /// **'Pure Logic'**
  String get achNoHints;

  /// No description provided for @achNoHintsSub.
  ///
  /// In en, this message translates to:
  /// **'Win a level without hints'**
  String get achNoHintsSub;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get locked;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @resumePuzzle.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumePuzzle;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @remindDaily.
  ///
  /// In en, this message translates to:
  /// **'Remind me daily'**
  String get remindDaily;

  /// No description provided for @muteAll.
  ///
  /// In en, this message translates to:
  /// **'Mute all'**
  String get muteAll;

  /// No description provided for @musicLabel.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get musicLabel;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get soundEffects;

  /// No description provided for @hapticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get hapticsLabel;

  /// No description provided for @highlightRules.
  ///
  /// In en, this message translates to:
  /// **'Highlight rules'**
  String get highlightRules;

  /// No description provided for @confirmLeave.
  ///
  /// In en, this message translates to:
  /// **'Confirm before leaving'**
  String get confirmLeave;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @streakReminders.
  ///
  /// In en, this message translates to:
  /// **'Streak reminders'**
  String get streakReminders;

  /// No description provided for @offlinePack.
  ///
  /// In en, this message translates to:
  /// **'Offline puzzle pack'**
  String get offlinePack;

  /// No description provided for @shareWinText.
  ///
  /// In en, this message translates to:
  /// **'I cleared Pawdoku Level {level} with score {score} in {time}! Can you beat me?'**
  String shareWinText(int level, int score, String time);

  /// No description provided for @muteAllSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Silence music and sound effects'**
  String get muteAllSubtitle;

  /// No description provided for @musicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cozy looping background tracks'**
  String get musicSubtitle;

  /// No description provided for @sfxSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Taps, placements, wins, and mistakes'**
  String get sfxSubtitle;

  /// No description provided for @hapticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Vibrate on moves and mistakes'**
  String get hapticsSubtitle;

  /// No description provided for @highlightRulesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Outline the relevant rule card'**
  String get highlightRulesSubtitle;

  /// No description provided for @streakRemindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily nudge around 7 PM'**
  String get streakRemindersSubtitle;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @watchAdForHint.
  ///
  /// In en, this message translates to:
  /// **'Watch ad for hint'**
  String get watchAdForHint;

  /// No description provided for @watchAdForHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Need a hint?'**
  String get watchAdForHintTitle;

  /// No description provided for @watchAdForHintBody.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad to unlock one extra hint for this puzzle.'**
  String get watchAdForHintBody;

  /// No description provided for @watchAdForUndo.
  ///
  /// In en, this message translates to:
  /// **'Watch ad for undo'**
  String get watchAdForUndo;

  /// No description provided for @watchAdForUndoTitle.
  ///
  /// In en, this message translates to:
  /// **'Need an undo?'**
  String get watchAdForUndoTitle;

  /// No description provided for @watchAdForUndoBody.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad to unlock one extra undo for this puzzle.'**
  String get watchAdForUndoBody;

  /// No description provided for @watchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch ad'**
  String get watchAd;

  /// No description provided for @adNotReady.
  ///
  /// In en, this message translates to:
  /// **'Ad isn’t ready yet. Try again in a moment.'**
  String get adNotReady;

  /// No description provided for @extraHintGranted.
  ///
  /// In en, this message translates to:
  /// **'Extra hint unlocked!'**
  String get extraHintGranted;

  /// No description provided for @extraUndoGranted.
  ///
  /// In en, this message translates to:
  /// **'Extra undo unlocked!'**
  String get extraUndoGranted;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @levelStartMessage.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelStartMessage(int level);

  /// No description provided for @cellCatSemantic.
  ///
  /// In en, this message translates to:
  /// **'Cat placed. Double tap to remove.'**
  String get cellCatSemantic;

  /// No description provided for @cellBlockedSemantic.
  ///
  /// In en, this message translates to:
  /// **'Marked empty. Tap to clear.'**
  String get cellBlockedSemantic;

  /// No description provided for @cellEmptySemantic.
  ///
  /// In en, this message translates to:
  /// **'Empty tile. Tap for X, double tap for cat.'**
  String get cellEmptySemantic;

  /// No description provided for @streakNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Streak'**
  String get streakNotifTitle;

  /// No description provided for @streakNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Keep your streak going — claim today\'s check-in!'**
  String get streakNotifBody;

  /// No description provided for @streakNotifChannel.
  ///
  /// In en, this message translates to:
  /// **'Streak reminders'**
  String get streakNotifChannel;

  /// No description provided for @continueShortcut.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueShortcut;

  /// No description provided for @streakShortcut.
  ///
  /// In en, this message translates to:
  /// **'Daily Streak'**
  String get streakShortcut;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Email support'**
  String get contactSupport;

  /// No description provided for @gameCenterLeaderboards.
  ///
  /// In en, this message translates to:
  /// **'Leaderboards'**
  String get gameCenterLeaderboards;

  /// No description provided for @gameCenterAchievements.
  ///
  /// In en, this message translates to:
  /// **'Game Center Achievements'**
  String get gameCenterAchievements;

  /// No description provided for @gameCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compare scores with friends via Game Center'**
  String get gameCenterSubtitle;

  /// No description provided for @privacyPolicyBody.
  ///
  /// In en, this message translates to:
  /// **'Pawdoku is an offline-first puzzle game that includes optional advertising.\n\nData we store on your device\n• Game progress, settings, language, and optional mid-level session saves using on-device storage.\n• Achievement and streak information.\n\nAdvertising (Google AdMob)\n• Pawdoku shows banner, interstitial, rewarded, and app-open ads via Google AdMob.\n• Google and its partners may collect device identifiers (such as IDFA on iOS when you allow tracking), advertising data, and interaction data to serve and measure ads, including personalized ads where permitted.\n• In regions that require it, we present a consent form (UMP). On iOS you may also see Apple’s App Tracking Transparency prompt.\n• You can change tracking permission in system Settings. Limited or non-personalized ads may still be shown when tracking is declined or consent is not granted.\n• Learn more in Google’s advertising policies and privacy resources: https://policies.google.com/privacy\n\nOptional Game Center\n• If you are signed into Game Center (or Play Games on Android), Pawdoku may sync progress, unlock achievements, and submit leaderboard scores through Apple or Google. You can manage Game Center in system Settings. Play works fully offline without signing in.\n\nOptional notifications\n• If you enable streak reminders, the app may schedule a local notification on your device. These notifications are created locally and are not sent through our servers. You can turn them off anytime in Settings.\n\nWhat we do not do\n• We do not require an account to play.\n• We do not sell your data.\n• We do not collect precise location, contacts, photos, or microphone data.\n\nSharing\n• If you use Share, content you choose is sent through the system share sheet to apps you select.\n• If you contact support by email, your message is handled by your mail provider.\n\nChildren\n• Pawdoku is suitable for general audiences and does not knowingly collect personal information from children beyond what advertising partners may process under applicable law and your choices.\n\nChanges\n• We may update this policy when the app changes. The in-app policy always reflects the current version.\n\nContact\n• Use Support in Settings to reach us by email.'**
  String get privacyPolicyBody;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your progress. Starting fresh.'**
  String get loadError;

  /// No description provided for @levelsClearedCount.
  ///
  /// In en, this message translates to:
  /// **'{cleared} of {total} cleared'**
  String levelsClearedCount(int cleared, int total);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'ko',
    'pt',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
