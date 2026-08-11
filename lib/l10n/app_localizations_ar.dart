// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Pawdoku';

  @override
  String get appTagline => 'لعبة سودوكو القطط';

  @override
  String get play => 'العب';

  @override
  String continueLevel(int level) {
    return 'متابعة المستوى $level';
  }

  @override
  String get levels => 'المستويات';

  @override
  String get settings => 'الإعدادات';

  @override
  String get cleared => 'مكتمل';

  @override
  String get streak => 'التتابع';

  @override
  String get wins => 'الفوز';

  @override
  String levelLabel(int level) {
    return 'المستوى $level';
  }

  @override
  String scoreLabel(int score) {
    return 'النقاط $score';
  }

  @override
  String get ruleColor => 'قطة واحدة لكل لون';

  @override
  String get ruleRowCol => 'قطة واحدة لكل عمود وصف';

  @override
  String get ruleTouch => 'لا يجوز للقطط أن تلامس بعضها';

  @override
  String get tutorialWelcomeTitle => 'مرحبًا بك في Pawdoku';

  @override
  String get tutorialWelcomeBody =>
      'ضع القطط بقواعد مناطق بسيطة. درس قصير سيرشدك على اللوحة.';

  @override
  String get tutorialWelcomeCta => 'أرني كيف';

  @override
  String get leavePuzzle => 'مغادرة اللغز؟';

  @override
  String get leaveProgress => 'سيتم فقدان تقدم هذه المحاولة.';

  @override
  String get stay => 'البقاء';

  @override
  String get leave => 'مغادرة';

  @override
  String get gotIt => 'حسنًا!';

  @override
  String get wellDone => 'أحسنت!';

  @override
  String get onlyOneCatPer => 'قطة واحدة فقط لكل ';

  @override
  String get color => 'لون';

  @override
  String get doubleTap => 'انقر مرتين';

  @override
  String get toPlaceCat => ' لوضع القطة في خلية.';

  @override
  String get tryGlowingCell => 'جرّبها على الخلية المضيئة';

  @override
  String get nice => 'رائع! ';

  @override
  String get catsCantSame => 'لا يمكن للقطط أن تكون في ';

  @override
  String get sameRowCol => 'نفس الصف أو العمود';

  @override
  String get tapEmptyExclude => 'انقر على الخلايا الفارغة لاستبعادها.';

  @override
  String get noCatsCanBe => 'لا يمكن للقطط أن تكون ';

  @override
  String get adjacent => 'متجاورة';

  @override
  String get toEachOther => ' مع بعضها.';

  @override
  String get tapGlowingExclude => 'انقر على الخلايا المضيئة لاستبعادها.';

  @override
  String get findThe => 'اعثر على ';

  @override
  String get last => 'آخر';

  @override
  String get catsExclaim => ' قطط!';

  @override
  String get toPlaceACat => ' لوضع قطة';

  @override
  String catsPlaced(int placed, int total) {
    return 'تم وضع $placed/$total قطط';
  }

  @override
  String get excellentMastered => 'ممتاز! لقد أتقنت القواعد!';

  @override
  String get startGame => 'ابدأ اللعبة';

  @override
  String get outOfFish => 'نفدت الأسماك';

  @override
  String get everyMoveCounts => 'كل حركة مهمة —\nحاول مرة أخرى!';

  @override
  String get tryAgain => 'حاول مجددًا';

  @override
  String get home => 'الرئيسية';

  @override
  String get surgical => 'دقيق';

  @override
  String get precisionZero => 'منطق دقيق بلا\nأي أخطاء على الإطلاق!';

  @override
  String crackedLevel(int level) {
    return 'لقد اجتزت المستوى $level\nبأسلوب رائع!';
  }

  @override
  String get purrfect => 'مثالي!';

  @override
  String get brilliant => 'رائع!';

  @override
  String get clawtastic => 'مخلب مذهل!';

  @override
  String get meowvelous => 'مياو رائع!';

  @override
  String get replay => 'إعادة';

  @override
  String get continueBtn => 'متابعة';

  @override
  String get dailyStreak => 'التتابع اليومي';

  @override
  String get currentStreak => 'التتابع الحالي';

  @override
  String bestStreak(int best) {
    return 'أفضل تتابع: $best';
  }

  @override
  String get tapTheSun => 'انقر على الشمس وأشعل تتابعك!';

  @override
  String get chooseLanguage => 'اختر لغتك';

  @override
  String get languageSubtitle => 'يمكنك تغيير ذلك لاحقًا في الإعدادات.';

  @override
  String get confirmLanguage => 'متابعة';

  @override
  String get howToPlay => 'طريقة اللعب';

  @override
  String get replayTutorial => 'إعادة درس المبتدئين';

  @override
  String get howToPlayBody =>
      'انقر مرتين لوضع قطة. انقر مرة واحدة لوضع علامة X. لديك 3 أسماك — التخمين الخاطئ يكلفك واحدة! استخدم التلميحات والتراجع من الأزرار أسفل اللوحة.';

  @override
  String get findTheCats => 'اعثر على القطط';

  @override
  String get cuteAndFun => 'لطيف وممتع';

  @override
  String get language => 'اللغة';

  @override
  String get coachDoubleTap => 'انقر مرتين على بلاطة لوضع قطة';

  @override
  String get coachMarkX => 'انقر مرة واحدة لوضع علامة X';

  @override
  String get coachNoTouch => 'القطط تحتاج مساحة — لا يجوز أن تلامس بعضها!';

  @override
  String get skip => 'تخطي';

  @override
  String get back => 'رجوع';

  @override
  String get dayFri => 'جم';

  @override
  String get daySat => 'سب';

  @override
  String get daySun => 'أحد';

  @override
  String get dayMon => 'اثن';

  @override
  String get dayTue => 'ثلث';

  @override
  String get dayWed => 'أرب';

  @override
  String get dayThu => 'خمي';

  @override
  String get paused => 'متوقف';

  @override
  String get resume => 'متابعة';

  @override
  String get restart => 'إعادة';

  @override
  String get statistics => 'الإحصائيات';

  @override
  String get newBestScore => 'رقم قياسي جديد!';

  @override
  String get newBestTime => 'أفضل وقت جديد!';

  @override
  String timeStat(String time) {
    return 'الوقت $time';
  }

  @override
  String scoreStat(int score) {
    return 'النقاط $score';
  }

  @override
  String get losses => 'الخسائر';

  @override
  String get perfects => 'مثالي';

  @override
  String get playTime => 'وقت اللعب';

  @override
  String get achievements => 'الإنجازات';

  @override
  String get bestScoresTitle => 'أفضل النقاط';

  @override
  String get achFirstWin => 'أول فوز';

  @override
  String get achFirstWinSub => 'أكمل أول مستوى';

  @override
  String get achPerfect => 'مثالي';

  @override
  String get achPerfectSub => 'أنهِ مع كل الأسماك';

  @override
  String get achStreak3 => 'على الطريق';

  @override
  String get achStreak3Sub => 'تتابع يومي لـ 3 أيام';

  @override
  String get achStreak7 => 'أسبوع القطط';

  @override
  String get achStreak7Sub => 'تتابع يومي لـ 7 أيام';

  @override
  String get achLevels10 => 'متدرب القطط';

  @override
  String get achLevels10Sub => 'أكمل 10 مستويات';

  @override
  String get achLevels25 => 'محترف المخالب';

  @override
  String get achLevels25Sub => 'أكمل 25 مستوى';

  @override
  String get achNoHints => 'منطق خالص';

  @override
  String get achNoHintsSub => 'افز بدون تلميحات';

  @override
  String get locked => 'مقفل';

  @override
  String get pause => 'إيقاف';

  @override
  String get share => 'مشاركة';

  @override
  String get resumePuzzle => 'متابعة';

  @override
  String get skipForNow => 'تخطي الآن';

  @override
  String get remindDaily => 'ذكّرني يوميًا';

  @override
  String get muteAll => 'كتم الكل';

  @override
  String get musicLabel => 'الموسيقى';

  @override
  String get soundEffects => 'المؤثرات الصوتية';

  @override
  String get hapticsLabel => 'اهتزاز اللمس';

  @override
  String get highlightRules => 'تمييز القواعد';

  @override
  String get confirmLeave => 'تأكيد قبل المغادرة';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get support => 'الدعم';

  @override
  String get streakReminders => 'تذكيرات السلسلة';

  @override
  String get offlinePack => 'حزمة ألغاز دون اتصال';

  @override
  String shareWinText(int level, int score, String time) {
    return 'أكملت المستوى $level في Pawdoku بنتيجة $score خلال $time! هل يمكنك التفوق عليّ؟';
  }

  @override
  String get muteAllSubtitle => 'كتم الموسيقى والمؤثرات';

  @override
  String get musicSubtitle => 'موسيقى خلفية مريحة';

  @override
  String get sfxSubtitle => 'أصوات اللمس والوضع والفوز والأخطاء';

  @override
  String get hapticsSubtitle => 'اهتزاز عند الحركات والأخطاء';

  @override
  String get highlightRulesSubtitle => 'تمييز بطاقة القاعدة ذات الصلة';

  @override
  String get streakRemindersSubtitle => 'تذكير يومي حوالي الساعة 7 مساءً';

  @override
  String get undo => 'تراجع';

  @override
  String get hint => 'تلميح';

  @override
  String get watchAdForHint => 'شاهد إعلانًا للحصول على تلميح';

  @override
  String get watchAdForHintTitle => 'هل تحتاج تلميحًا؟';

  @override
  String get watchAdForHintBody =>
      'شاهد إعلانًا قصيرًا لفتح تلميح إضافي لهذا اللغز.';

  @override
  String get watchAdForUndo => 'شاهد إعلانًا للتراجع';

  @override
  String get watchAdForUndoTitle => 'هل تحتاج إلى التراجع؟';

  @override
  String get watchAdForUndoBody =>
      'شاهد إعلانًا قصيرًا لفتح تراجع إضافي لهذا اللغز.';

  @override
  String get watchAd => 'شاهد الإعلان';

  @override
  String get adNotReady => 'الإعلان غير جاهز بعد. حاول مرة أخرى بعد لحظات.';

  @override
  String get extraHintGranted => 'تم فتح تلميح إضافي!';

  @override
  String get extraUndoGranted => 'تم فتح تراجع إضافي!';

  @override
  String get cancel => 'إلغاء';

  @override
  String levelStartMessage(int level) {
    return 'المستوى $level';
  }

  @override
  String get cellCatSemantic => 'قطة موضوعة. انقر مرتين للإزالة.';

  @override
  String get cellBlockedSemantic => 'معلّمة فارغة. انقر للمسح.';

  @override
  String get cellEmptySemantic => 'خلية فارغة. انقر لـ X وانقر مرتين للقطة.';

  @override
  String get streakNotifTitle => 'التتابع اليومي';

  @override
  String get streakNotifBody => 'حافظ على تتابعك — سجّل تسجيل اليوم!';

  @override
  String get streakNotifChannel => 'تذكيرات التتابع';

  @override
  String get continueShortcut => 'متابعة';

  @override
  String get streakShortcut => 'التتابع اليومي';

  @override
  String get contactSupport => 'مراسلة الدعم';

  @override
  String get gameCenterLeaderboards => 'لوحات المتصدرين';

  @override
  String get gameCenterAchievements => 'إنجازات Game Center';

  @override
  String get gameCenterSubtitle => 'قارن النتائج مع الأصدقاء عبر Game Center';

  @override
  String get privacyPolicyBody =>
      'Pawdoku is an offline puzzle game.\n\nData we store on your device\n• Game progress, settings, language, and optional mid-level session saves using on-device storage.\n• Achievement and streak information.\n\nOptional notifications\n• If you enable streak reminders, the app may schedule a local notification on your device. These notifications are created locally and are not sent through our servers. You can turn them off anytime in Settings.\n\nWhat we do not do\n• We do not require an account.\n• We do not sell your data.\n• We do not use advertising or tracking SDKs in this version.\n• We do not collect precise location, contacts, photos, or microphone data.\n\nSharing\n• If you use Share, content you choose is sent through the system share sheet to apps you select.\n• If you contact support by email, your message is handled by your mail provider.\n\nChildren\n• Pawdoku is suitable for general audiences and does not knowingly collect personal information from children.\n\nChanges\n• We may update this policy when the app changes. The in-app policy always reflects the current version.\n\n\n\nGame Center اختياري\n• إذا سجّلت الدخول إلى Game Center، قد يزامن Pawdoku التقدّم ويفتح الإنجازات ويرسل النتائج. اللعبة تعمل دون اتصال وبدون تسجيل دخول.\n\nContact\n• Use Support in Settings to reach us by email.';

  @override
  String get loadError => 'تعذّر تحميل تقدمك. البدء من جديد.';

  @override
  String levelsClearedCount(int cleared, int total) {
    return '$cleared من $total مكتمل';
  }
}
