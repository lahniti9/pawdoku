// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Pawdoku';

  @override
  String get appTagline => '猫の数独ゲーム';

  @override
  String get play => 'プレイ';

  @override
  String continueLevel(int level) {
    return 'レベル$levelを続ける';
  }

  @override
  String get levels => 'レベル';

  @override
  String get settings => '設定';

  @override
  String get cleared => 'クリア';

  @override
  String get streak => '連続';

  @override
  String get wins => '勝利';

  @override
  String levelLabel(int level) {
    return 'レベル $level';
  }

  @override
  String scoreLabel(int score) {
    return 'スコア $score';
  }

  @override
  String get ruleColor => '色ごとに猫1匹';

  @override
  String get ruleRowCol => '縦と横に猫1匹';

  @override
  String get ruleTouch => '猫同士は触れられない';

  @override
  String get tutorialWelcomeTitle => 'Pawdokuへようこそ';

  @override
  String get tutorialWelcomeBody => 'シンプルな縄張りルールで猫を配置しましょう。短いチュートリアルが盤面を案内します。';

  @override
  String get tutorialWelcomeCta => 'やり方を見る';

  @override
  String get leavePuzzle => 'パズルを終了しますか？';

  @override
  String get leaveProgress => 'この挑戦の進捗は失われます。';

  @override
  String get stay => '続ける';

  @override
  String get leave => '終了';

  @override
  String get gotIt => 'わかった！';

  @override
  String get wellDone => 'よくできました！';

  @override
  String get onlyOneCatPer => '猫は1匹だけ、同じ';

  @override
  String get color => '色';

  @override
  String get doubleTap => 'ダブルタップ';

  @override
  String get toPlaceCat => 'でマスに猫を置きます。';

  @override
  String get tryGlowingCell => '光っているマスで試してみよう';

  @override
  String get nice => 'いいね！ ';

  @override
  String get catsCantSame => '猫は同じ';

  @override
  String get sameRowCol => '行や列に置けません';

  @override
  String get tapEmptyExclude => '空のマスをタップして除外しましょう。';

  @override
  String get noCatsCanBe => '猫同士は';

  @override
  String get adjacent => '隣り合って';

  @override
  String get toEachOther => 'はいけません。';

  @override
  String get tapGlowingExclude => '光っているマスをタップして除外しましょう。';

  @override
  String get findThe => '';

  @override
  String get last => '残りの';

  @override
  String get catsExclaim => '猫を見つけよう！';

  @override
  String get toPlaceACat => 'で猫を置く';

  @override
  String catsPlaced(int placed, int total) {
    return '$placed/$total 匹配置済み';
  }

  @override
  String get excellentMastered => '素晴らしい！ルールをマスターしました！';

  @override
  String get startGame => 'ゲーム開始';

  @override
  String get outOfFish => 'お魚がなくなった';

  @override
  String get everyMoveCounts => '一手一手が大切 —\nもう一度挑戦！';

  @override
  String get tryAgain => 'もう一度';

  @override
  String get home => 'ホーム';

  @override
  String get surgical => '精密';

  @override
  String get precisionZero => 'ミスゼロの\n精密ロジック！';

  @override
  String crackedLevel(int level) {
    return 'レベル$levelを\n華麗にクリア！';
  }

  @override
  String get purrfect => 'パーフェクト！';

  @override
  String get brilliant => 'Brilliant！';

  @override
  String get clawtastic => '爪タスティック！';

  @override
  String get meowvelous => 'ミャウベラス！';

  @override
  String get replay => 'もう一度プレイ';

  @override
  String get continueBtn => '続ける';

  @override
  String get dailyStreak => 'デイリー連続';

  @override
  String get currentStreak => '現在の連続';

  @override
  String bestStreak(int best) {
    return '最高連続：$best';
  }

  @override
  String get tapTheSun => '太陽をタップして連続記録を始めよう！';

  @override
  String get chooseLanguage => '言語を選んでください';

  @override
  String get languageSubtitle => '後から設定で変更できます。';

  @override
  String get confirmLanguage => '続ける';

  @override
  String get howToPlay => '遊び方';

  @override
  String get replayTutorial => '初心者チュートリアルを再生';

  @override
  String get howToPlayBody =>
      'ダブルタップで猫を置きます。シングルタップで×を付けます。お魚は3匹 — 間違えると1匹減ります！ヒントとやり直しは盤面下のボタンから。';

  @override
  String get findTheCats => '猫を見つけよう';

  @override
  String get cuteAndFun => 'かわいくて楽しい';

  @override
  String get language => '言語';

  @override
  String get coachDoubleTap => 'タイルをダブルタップして猫を置く';

  @override
  String get coachMarkX => '一度タップして×を付ける';

  @override
  String get coachNoTouch => '猫にはスペースが必要 — 触れ合ってはいけません！';

  @override
  String get skip => 'スキップ';

  @override
  String get back => '戻る';

  @override
  String get dayFri => '金';

  @override
  String get daySat => '土';

  @override
  String get daySun => '日';

  @override
  String get dayMon => '月';

  @override
  String get dayTue => '火';

  @override
  String get dayWed => '水';

  @override
  String get dayThu => '木';

  @override
  String get paused => '一時停止';

  @override
  String get resume => '再開';

  @override
  String get restart => 'やり直す';

  @override
  String get statistics => '統計';

  @override
  String get newBestScore => '自己ベスト更新！';

  @override
  String get newBestTime => '最速タイム更新！';

  @override
  String timeStat(String time) {
    return 'タイム $time';
  }

  @override
  String scoreStat(int score) {
    return 'スコア $score';
  }

  @override
  String get losses => '敗北';

  @override
  String get perfects => 'パーフェクト';

  @override
  String get playTime => 'プレイ時間';

  @override
  String get achievements => '実績';

  @override
  String get bestScoresTitle => 'ベストスコア';

  @override
  String get achFirstWin => '初勝利';

  @override
  String get achFirstWinSub => '初めてレベルをクリア';

  @override
  String get achPerfect => 'パーフェクト';

  @override
  String get achPerfectSub => '魚をすべて残してクリア';

  @override
  String get achStreak3 => '好調';

  @override
  String get achStreak3Sub => '3日連続チェックイン';

  @override
  String get achStreak7 => '1週間のニャン';

  @override
  String get achStreak7Sub => '7日連続チェックイン';

  @override
  String get achLevels10 => 'ねこ見習い';

  @override
  String get achLevels10Sub => '10レベルクリア';

  @override
  String get achLevels25 => '肉球プロ';

  @override
  String get achLevels25Sub => '25レベルクリア';

  @override
  String get achNoHints => '純ロジック';

  @override
  String get achNoHintsSub => 'ヒントなしでクリア';

  @override
  String get locked => '未解除';

  @override
  String get pause => '一時停止';

  @override
  String get share => '共有';

  @override
  String get resumePuzzle => '再開';

  @override
  String get skipForNow => 'あとで';

  @override
  String get remindDaily => '毎日リマインド';

  @override
  String get muteAll => 'すべてミュート';

  @override
  String get musicLabel => '音楽';

  @override
  String get soundEffects => '効果音';

  @override
  String get hapticsLabel => '触覚フィードバック';

  @override
  String get highlightRules => 'ルールを強調';

  @override
  String get confirmLeave => '終了前に確認';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get support => 'サポート';

  @override
  String get streakReminders => 'ストリーク通知';

  @override
  String get offlinePack => 'オフラインパズルパック';

  @override
  String shareWinText(int level, int score, String time) {
    return 'Pawdokuのレベル$levelをスコア$score、タイム$timeでクリア！勝てる？';
  }

  @override
  String get muteAllSubtitle => '音楽と効果音を消音';

  @override
  String get musicSubtitle => 'やさしいループBGM';

  @override
  String get sfxSubtitle => 'タップ・配置・クリア・ミスの音';

  @override
  String get hapticsSubtitle => '操作やミスで振動';

  @override
  String get highlightRulesSubtitle => '関連するルールカードを強調';

  @override
  String get streakRemindersSubtitle => '毎日19時ごろのリマインダー';

  @override
  String get undo => '元に戻す';

  @override
  String get hint => 'ヒント';

  @override
  String get watchAdForHint => '広告を見てヒントを獲得';

  @override
  String get watchAdForHintTitle => 'ヒントが必要ですか？';

  @override
  String get watchAdForHintBody => '短い広告を見て、このパズルの追加ヒントを解除しましょう。';

  @override
  String get watchAdForUndo => '広告を見て一手戻す';

  @override
  String get watchAdForUndoTitle => 'やり直しが必要ですか？';

  @override
  String get watchAdForUndoBody => '短い広告を見て、このパズルの追加アンドゥを解除しましょう。';

  @override
  String get watchAd => '広告を見る';

  @override
  String get adNotReady => '広告の準備ができていません。少ししてからもう一度お試しください。';

  @override
  String get extraHintGranted => '追加ヒントを解除しました！';

  @override
  String get extraUndoGranted => '追加アンドゥを解除しました！';

  @override
  String get cancel => 'キャンセル';

  @override
  String levelStartMessage(int level) {
    return 'レベル $level';
  }

  @override
  String get cellCatSemantic => '猫を配置済み。ダブルタップで削除。';

  @override
  String get cellBlockedSemantic => '空き印。タップで消去。';

  @override
  String get cellEmptySemantic => '空きマス。タップでX、ダブルタップで猫。';

  @override
  String get streakNotifTitle => 'デイリーストリーク';

  @override
  String get streakNotifBody => 'ストリークを続けよう — 今日のチェックインを!';

  @override
  String get streakNotifChannel => 'ストリークリマインダー';

  @override
  String get continueShortcut => '続ける';

  @override
  String get streakShortcut => 'デイリーストリーク';

  @override
  String get contactSupport => 'サポートにメール';

  @override
  String get gameCenterLeaderboards => 'リーダーボード';

  @override
  String get gameCenterAchievements => 'Game Centerの実績';

  @override
  String get gameCenterSubtitle => 'Game Centerで友達とスコアを比較';

  @override
  String get privacyPolicyBody =>
      'Pawdoku is an offline puzzle game.\n\nData we store on your device\n• Game progress, settings, language, and optional mid-level session saves using on-device storage.\n• Achievement and streak information.\n\nOptional notifications\n• If you enable streak reminders, the app may schedule a local notification on your device. These notifications are created locally and are not sent through our servers. You can turn them off anytime in Settings.\n\nWhat we do not do\n• We do not require an account.\n• We do not sell your data.\n• We do not use advertising or tracking SDKs in this version.\n• We do not collect precise location, contacts, photos, or microphone data.\n\nSharing\n• If you use Share, content you choose is sent through the system share sheet to apps you select.\n• If you contact support by email, your message is handled by your mail provider.\n\nChildren\n• Pawdoku is suitable for general audiences and does not knowingly collect personal information from children.\n\nChanges\n• We may update this policy when the app changes. The in-app policy always reflects the current version.\n\n\n\n任意のGame Center\n• Game Centerにサインインしている場合、進捗の同期、実績の解除、リーダーボードへの送信を行います。サインインなしでもオフラインでプレイできます。\n\nContact\n• Use Support in Settings to reach us by email.';

  @override
  String get loadError => '進行状況を読み込めませんでした。最初から開始します。';

  @override
  String levelsClearedCount(int cleared, int total) {
    return '$cleared / $total クリア';
  }
}
