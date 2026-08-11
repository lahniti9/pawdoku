// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'Pawdoku';

  @override
  String get appTagline => '고양이 스도쿠 게임';

  @override
  String get play => '플레이';

  @override
  String continueLevel(int level) {
    return '레벨 $level 이어하기';
  }

  @override
  String get levels => '레벨';

  @override
  String get settings => '설정';

  @override
  String get cleared => '클리어';

  @override
  String get streak => '연속';

  @override
  String get wins => '승리';

  @override
  String levelLabel(int level) {
    return '레벨 $level';
  }

  @override
  String scoreLabel(int score) {
    return '점수 $score';
  }

  @override
  String get ruleColor => '색상당 고양이 1마리';

  @override
  String get ruleRowCol => '가로·세로당 고양이 1마리';

  @override
  String get ruleTouch => '고양이는 서로 닿을 수 없음';

  @override
  String get tutorialWelcomeTitle => 'Pawdoku에 오신 것을 환영해요';

  @override
  String get tutorialWelcomeBody =>
      '간단한 영역 규칙으로 고양이를 배치하세요. 짧은 튜토리얼이 보드를 안내합니다.';

  @override
  String get tutorialWelcomeCta => '방법 보기';

  @override
  String get leavePuzzle => '퍼즐을 나갈까요?';

  @override
  String get leaveProgress => '이번 시도의 진행 상황이 사라집니다.';

  @override
  String get stay => '머물기';

  @override
  String get leave => '나가기';

  @override
  String get gotIt => '알겠어요!';

  @override
  String get wellDone => '잘했어요!';

  @override
  String get onlyOneCatPer => '같은 ';

  @override
  String get color => '색';

  @override
  String get doubleTap => '두 번 탭';

  @override
  String get toPlaceCat => '하면 칸에 고양이를 놓을 수 있어요.';

  @override
  String get tryGlowingCell => '빛나는 칸에서 해보세요';

  @override
  String get nice => '좋아요! ';

  @override
  String get catsCantSame => '고양이는 같은 ';

  @override
  String get sameRowCol => '행이나 열에 있을 수 없어요';

  @override
  String get tapEmptyExclude => '빈 칸을 탭해서 제외하세요.';

  @override
  String get noCatsCanBe => '고양이는 서로 ';

  @override
  String get adjacent => '인접';

  @override
  String get toEachOther => '할 수 없어요.';

  @override
  String get tapGlowingExclude => '빛나는 칸을 탭해서 제외하세요.';

  @override
  String get findThe => '';

  @override
  String get last => '마지막';

  @override
  String get catsExclaim => ' 고양이를 찾으세요!';

  @override
  String get toPlaceACat => '해서 고양이를 놓으세요';

  @override
  String catsPlaced(int placed, int total) {
    return '$placed/$total마리 배치됨';
  }

  @override
  String get excellentMastered => '훌륭해요! 규칙을 완벽히 익혔어요!';

  @override
  String get startGame => '게임 시작';

  @override
  String get outOfFish => '물고기가 없어요';

  @override
  String get everyMoveCounts => '모든 수가 중요해요 —\n다시 도전해 보세요!';

  @override
  String get tryAgain => '다시 하기';

  @override
  String get home => '홈';

  @override
  String get surgical => '정밀';

  @override
  String get precisionZero => '실수 제로의\n정밀한 논리!';

  @override
  String crackedLevel(int level) {
    return '레벨 $level을(를)\n멋지게 클리어!';
  }

  @override
  String get purrfect => '퍼펙트!';

  @override
  String get brilliant => '브릴리언트!';

  @override
  String get clawtastic => '발톱타스틱!';

  @override
  String get meowvelous => '야옹벨러스!';

  @override
  String get replay => '다시 플레이';

  @override
  String get continueBtn => '계속';

  @override
  String get dailyStreak => '일일 연속';

  @override
  String get currentStreak => '현재 연속';

  @override
  String bestStreak(int best) {
    return '최고 연속: $best';
  }

  @override
  String get tapTheSun => '태양을 탭하고 연속 기록을 시작하세요!';

  @override
  String get chooseLanguage => '언어를 선택하세요';

  @override
  String get languageSubtitle => '나중에 설정에서 변경할 수 있어요.';

  @override
  String get confirmLanguage => '계속';

  @override
  String get howToPlay => '플레이 방법';

  @override
  String get replayTutorial => '초보자 튜토리얼 다시 보기';

  @override
  String get howToPlayBody =>
      '두 번 탭하여 고양이를 놓으세요. 한 번 탭하여 X를 표시하세요. 물고기는 3마리 — 틀린 추측마다 하나씩 줄어들어요! 보드 아래 버튼으로 힌트와 실행 취소를 사용하세요.';

  @override
  String get findTheCats => '고양이를 찾아요';

  @override
  String get cuteAndFun => '귀엽고 재미있어요';

  @override
  String get language => '언어';

  @override
  String get coachDoubleTap => '타일을 두 번 탭하여 고양이를 놓으세요';

  @override
  String get coachMarkX => '한 번 탭하여 X를 표시하세요';

  @override
  String get coachNoTouch => '고양이는 공간이 필요해요 — 서로 닿을 수 없어요!';

  @override
  String get skip => '건너뛰기';

  @override
  String get back => '뒤로';

  @override
  String get dayFri => '금';

  @override
  String get daySat => '토';

  @override
  String get daySun => '일';

  @override
  String get dayMon => '월';

  @override
  String get dayTue => '화';

  @override
  String get dayWed => '수';

  @override
  String get dayThu => '목';

  @override
  String get paused => '일시정지';

  @override
  String get resume => '계속하기';

  @override
  String get restart => '다시 시작';

  @override
  String get statistics => '통계';

  @override
  String get newBestScore => '신기록!';

  @override
  String get newBestTime => '최고 기록 갱신!';

  @override
  String timeStat(String time) {
    return '시간 $time';
  }

  @override
  String scoreStat(int score) {
    return '점수 $score';
  }

  @override
  String get losses => '패배';

  @override
  String get perfects => '퍼펙트';

  @override
  String get playTime => '플레이 시간';

  @override
  String get achievements => '업적';

  @override
  String get bestScoresTitle => '최고 점수';

  @override
  String get achFirstWin => '첫 승리';

  @override
  String get achFirstWinSub => '첫 레벨 클리어';

  @override
  String get achPerfect => '퍼펙트';

  @override
  String get achPerfectSub => '물고기를 모두 남기고 클리어';

  @override
  String get achStreak3 => '연속 상승';

  @override
  String get achStreak3Sub => '3일 연속 출석';

  @override
  String get achStreak7 => '일주일의 냥';

  @override
  String get achStreak7Sub => '7일 연속 출석';

  @override
  String get achLevels10 => '고양이 사관생';

  @override
  String get achLevels10Sub => '10레벨 클리어';

  @override
  String get achLevels25 => '발바닥 프로';

  @override
  String get achLevels25Sub => '25레벨 클리어';

  @override
  String get achNoHints => '순수 논리';

  @override
  String get achNoHintsSub => '힌트 없이 승리';

  @override
  String get locked => '잠김';

  @override
  String get pause => '일시정지';

  @override
  String get share => '공유';

  @override
  String get resumePuzzle => '이어하기';

  @override
  String get skipForNow => '나중에';

  @override
  String get remindDaily => '매일 알림';

  @override
  String get muteAll => '모두 음소거';

  @override
  String get musicLabel => '음악';

  @override
  String get soundEffects => '효과음';

  @override
  String get hapticsLabel => '햅틱 피드백';

  @override
  String get highlightRules => '규칙 강조';

  @override
  String get confirmLeave => '나가기 전 확인';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String get support => '고객지원';

  @override
  String get streakReminders => '연속 출석 알림';

  @override
  String get offlinePack => '오프라인 퍼즐 팩';

  @override
  String shareWinText(int level, int score, String time) {
    return 'Pawdoku 레벨 $level을 점수 $score, 시간 $time으로 클리어했어요! 이길 수 있나요?';
  }

  @override
  String get muteAllSubtitle => '음악과 효과음 음소거';

  @override
  String get musicSubtitle => '아늑한 배경 음악';

  @override
  String get sfxSubtitle => '탭, 배치, 승리, 실수 사운드';

  @override
  String get hapticsSubtitle => '수와 실수 시 진동';

  @override
  String get highlightRulesSubtitle => '관련 규칙 카드 강조';

  @override
  String get streakRemindersSubtitle => '매일 오후 7시경 알림';

  @override
  String get undo => '실행 취소';

  @override
  String get hint => '힌트';

  @override
  String get watchAdForHint => '광고 보고 힌트 받기';

  @override
  String get watchAdForHintTitle => '힌트가 필요하신가요?';

  @override
  String get watchAdForHintBody => '짧은 광고를 시청하면 이 퍼즐의 추가 힌트가 잠금 해제됩니다.';

  @override
  String get watchAdForUndo => '광고 보고 실행 취소';

  @override
  String get watchAdForUndoTitle => '실행 취소가 필요하신가요?';

  @override
  String get watchAdForUndoBody => '짧은 광고를 시청하면 이 퍼즐의 추가 실행 취소가 잠금 해제됩니다.';

  @override
  String get watchAd => '광고 보기';

  @override
  String get adNotReady => '광고가 아직 준비되지 않았습니다. 잠시 후 다시 시도하세요.';

  @override
  String get extraHintGranted => '추가 힌트가 잠금 해제되었습니다!';

  @override
  String get extraUndoGranted => '추가 실행 취소가 잠금 해제되었습니다!';

  @override
  String get cancel => '취소';

  @override
  String levelStartMessage(int level) {
    return '레벨 $level';
  }

  @override
  String get cellCatSemantic => '고양이 배치됨. 두 번 탭하여 제거.';

  @override
  String get cellBlockedSemantic => '빈칸 표시. 탭하여 지우기.';

  @override
  String get cellEmptySemantic => '빈 칸. 탭하면 X, 두 번 탭하면 고양이.';

  @override
  String get streakNotifTitle => '일일 연속';

  @override
  String get streakNotifBody => '연속을 이어가세요 — 오늘의 체크인을 하세요!';

  @override
  String get streakNotifChannel => '연속 알림';

  @override
  String get continueShortcut => '이어하기';

  @override
  String get streakShortcut => '일일 연속';

  @override
  String get contactSupport => '지원팀에 이메일';

  @override
  String get gameCenterLeaderboards => '리더보드';

  @override
  String get gameCenterAchievements => 'Game Center 업적';

  @override
  String get gameCenterSubtitle => 'Game Center로 친구와 점수를 비교하세요';

  @override
  String get privacyPolicyBody =>
      'Pawdoku is an offline puzzle game.\n\nData we store on your device\n• Game progress, settings, language, and optional mid-level session saves using on-device storage.\n• Achievement and streak information.\n\nOptional notifications\n• If you enable streak reminders, the app may schedule a local notification on your device. These notifications are created locally and are not sent through our servers. You can turn them off anytime in Settings.\n\nWhat we do not do\n• We do not require an account.\n• We do not sell your data.\n• We do not use advertising or tracking SDKs in this version.\n• We do not collect precise location, contacts, photos, or microphone data.\n\nSharing\n• If you use Share, content you choose is sent through the system share sheet to apps you select.\n• If you contact support by email, your message is handled by your mail provider.\n\nChildren\n• Pawdoku is suitable for general audiences and does not knowingly collect personal information from children.\n\nChanges\n• We may update this policy when the app changes. The in-app policy always reflects the current version.\n\n\n\n선택적 Game Center\n• Game Center에 로그인되어 있으면 진행 동기화, 업적 해제, 리더보드 점수 제출이 가능합니다. 로그인 없이도 오프라인으로 플레이할 수 있습니다.\n\nContact\n• Use Support in Settings to reach us by email.';

  @override
  String get loadError => '진행 상황을 불러오지 못했습니다. 처음부터 시작합니다.';

  @override
  String levelsClearedCount(int cleared, int total) {
    return '$cleared / $total 클리어';
  }
}
