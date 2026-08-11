// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Pawdoku';

  @override
  String get appTagline => 'Kedi Sudoku Oyunu';

  @override
  String get play => 'Oyna';

  @override
  String continueLevel(int level) {
    return 'Seviye $level\'e devam et';
  }

  @override
  String get levels => 'Seviyeler';

  @override
  String get settings => 'Ayarlar';

  @override
  String get cleared => 'Tamamlanan';

  @override
  String get streak => 'Seri';

  @override
  String get wins => 'Galibiyet';

  @override
  String levelLabel(int level) {
    return 'Seviye $level';
  }

  @override
  String scoreLabel(int score) {
    return 'Skor $score';
  }

  @override
  String get ruleColor => 'Her renkte 1 kedi';

  @override
  String get ruleRowCol => 'Her sütun ve satırda 1 kedi';

  @override
  String get ruleTouch => 'Kediler birbirine değemez';

  @override
  String get tutorialWelcomeTitle => 'Pawdoku\'ya hoş geldin';

  @override
  String get tutorialWelcomeBody =>
      'Basit bölge kurallarıyla kedileri yerleştir. Kısa bir eğitim tahtayı gösterecek.';

  @override
  String get tutorialWelcomeCta => 'Nasıl olduğunu göster';

  @override
  String get leavePuzzle => 'Bulmacadan çıkılsın mı?';

  @override
  String get leaveProgress => 'Bu denemedeki ilerleme kaybolacak.';

  @override
  String get stay => 'Kal';

  @override
  String get leave => 'Çık';

  @override
  String get gotIt => 'Anladım!';

  @override
  String get wellDone => 'Aferin!';

  @override
  String get onlyOneCatPer => 'Her ';

  @override
  String get color => 'renkte';

  @override
  String get doubleTap => 'Çift dokunuş';

  @override
  String get toPlaceCat => ' ile hücreye kedi yerleştir.';

  @override
  String get tryGlowingCell => 'Parlayan hücrede dene';

  @override
  String get nice => 'Harika! ';

  @override
  String get catsCantSame => 'Kediler aynı ';

  @override
  String get sameRowCol => 'satır veya sütunda olamaz';

  @override
  String get tapEmptyExclude => 'Boş hücrelere dokunarak onları hariç tut.';

  @override
  String get noCatsCanBe => 'Kediler birbirine ';

  @override
  String get adjacent => 'bitişik';

  @override
  String get toEachOther => ' olamaz.';

  @override
  String get tapGlowingExclude =>
      'Parlayan hücrelere dokunarak onları hariç tut.';

  @override
  String get findThe => 'Son ';

  @override
  String get last => 'kedileri';

  @override
  String get catsExclaim => ' bul!';

  @override
  String get toPlaceACat => ' ile kedi yerleştir';

  @override
  String catsPlaced(int placed, int total) {
    return '$placed/$total kedi yerleştirildi';
  }

  @override
  String get excellentMastered => 'Mükemmel! Kuralları öğrendin!';

  @override
  String get startGame => 'Oyunu Başlat';

  @override
  String get outOfFish => 'Balık Kalmadı';

  @override
  String get everyMoveCounts => 'Her hamle önemli —\ntekrar dene!';

  @override
  String get tryAgain => 'Tekrar Dene';

  @override
  String get home => 'Ana Sayfa';

  @override
  String get surgical => 'Hassas';

  @override
  String get precisionZero => 'Kesinlikle sıfır hatayla\nhassas mantık!';

  @override
  String crackedLevel(int level) {
    return 'Seviye $level\'i\nşık bir şekilde geçtin!';
  }

  @override
  String get purrfect => 'Purrfekt!';

  @override
  String get brilliant => 'Muhteşem!';

  @override
  String get clawtastic => 'Pençetastik!';

  @override
  String get meowvelous => 'Miyavkaleli!';

  @override
  String get replay => 'Tekrar Oyna';

  @override
  String get continueBtn => 'Devam';

  @override
  String get dailyStreak => 'Günlük Seri';

  @override
  String get currentStreak => 'Mevcut Seri';

  @override
  String bestStreak(int best) {
    return 'En İyi Seri: $best';
  }

  @override
  String get tapTheSun => 'Güneşe dokun, serini başlat!';

  @override
  String get chooseLanguage => 'Dilini seç';

  @override
  String get languageSubtitle =>
      'Bunu daha sonra Ayarlar\'dan değiştirebilirsin.';

  @override
  String get confirmLanguage => 'Devam';

  @override
  String get howToPlay => 'Nasıl oynanır';

  @override
  String get replayTutorial => 'Başlangıç eğitimini tekrarla';

  @override
  String get howToPlayBody =>
      'Kedi yerleştirmek için çift dokun. X işaretlemek için bir kez dokun. 3 balığın var — yanlış tahminler bir balığa mal olur! İpuçları ve geri al için tahtanın altındaki düğmeleri kullan.';

  @override
  String get findTheCats => 'Kedileri Bul';

  @override
  String get cuteAndFun => 'Sevimli ve Eğlenceli';

  @override
  String get language => 'Dil';

  @override
  String get coachDoubleTap => 'Kedi yerleştirmek için bir kareye çift dokun';

  @override
  String get coachMarkX => 'X işaretlemek için bir kez dokun';

  @override
  String get coachNoTouch =>
      'Kedilerin alana ihtiyacı var — birbirine değemezler!';

  @override
  String get skip => 'Atla';

  @override
  String get back => 'Geri';

  @override
  String get dayFri => 'CUM';

  @override
  String get daySat => 'CMT';

  @override
  String get daySun => 'PAZ';

  @override
  String get dayMon => 'PZT';

  @override
  String get dayTue => 'SAL';

  @override
  String get dayWed => 'ÇAR';

  @override
  String get dayThu => 'PER';

  @override
  String get paused => 'Duraklatıldı';

  @override
  String get resume => 'Devam';

  @override
  String get restart => 'Yeniden başlat';

  @override
  String get statistics => 'İstatistikler';

  @override
  String get newBestScore => 'Yeni rekor!';

  @override
  String get newBestTime => 'Yeni en iyi süre!';

  @override
  String timeStat(String time) {
    return 'Süre $time';
  }

  @override
  String scoreStat(int score) {
    return 'Skor $score';
  }

  @override
  String get losses => 'Yenilgi';

  @override
  String get perfects => 'Mükemmel';

  @override
  String get playTime => 'Oyun süresi';

  @override
  String get achievements => 'Başarımlar';

  @override
  String get bestScoresTitle => 'En iyi skorlar';

  @override
  String get achFirstWin => 'İlk zafer';

  @override
  String get achFirstWinSub => 'İlk seviyeyi bitir';

  @override
  String get achPerfect => 'Mükemmel';

  @override
  String get achPerfectSub => 'Tüm balıklarla bitir';

  @override
  String get achStreak3 => 'Formda';

  @override
  String get achStreak3Sub => '3 günlük seri';

  @override
  String get achStreak7 => 'Kedi haftası';

  @override
  String get achStreak7Sub => '7 günlük seri';

  @override
  String get achLevels10 => 'Kedi acemisi';

  @override
  String get achLevels10Sub => '10 seviye bitir';

  @override
  String get achLevels25 => 'Pati profesyoneli';

  @override
  String get achLevels25Sub => '25 seviye bitir';

  @override
  String get achNoHints => 'Saf mantık';

  @override
  String get achNoHintsSub => 'İpucu olmadan kazan';

  @override
  String get locked => 'Kilitli';

  @override
  String get pause => 'Duraklat';

  @override
  String get share => 'Paylaş';

  @override
  String get resumePuzzle => 'Devam et';

  @override
  String get skipForNow => 'Şimdilik geç';

  @override
  String get remindDaily => 'Her gün hatırlat';

  @override
  String get muteAll => 'Tümünü sessize al';

  @override
  String get musicLabel => 'Müzik';

  @override
  String get soundEffects => 'Ses efektleri';

  @override
  String get hapticsLabel => 'Dokunsal geri bildirim';

  @override
  String get highlightRules => 'Kuralları vurgula';

  @override
  String get confirmLeave => 'Çıkmadan önce onayla';

  @override
  String get privacyPolicy => 'Gizlilik Politikası';

  @override
  String get support => 'Destek';

  @override
  String get streakReminders => 'Seri hatırlatmaları';

  @override
  String get offlinePack => 'Çevrimdışı bulmaca paketi';

  @override
  String shareWinText(int level, int score, String time) {
    return 'Pawdoku Seviye $level\'i $score puan ve $time ile tamamladım! Beni geçebilir misin?';
  }

  @override
  String get muteAllSubtitle => 'Müziği ve efektleri sessize al';

  @override
  String get musicSubtitle => 'Sıcak döngü arka plan müzikleri';

  @override
  String get sfxSubtitle => 'Dokunuş, yerleştirme, galibiyet ve hata sesleri';

  @override
  String get hapticsSubtitle => 'Hamle ve hatalarda titreşim';

  @override
  String get highlightRulesSubtitle => 'İlgili kural kartını vurgula';

  @override
  String get streakRemindersSubtitle => 'Her gün saat 19 civarı hatırlatma';

  @override
  String get undo => 'Geri al';

  @override
  String get hint => 'İpucu';

  @override
  String get watchAdForHint => 'İpucu için reklam izle';

  @override
  String get watchAdForHintTitle => 'İpucuna mı ihtiyacın var?';

  @override
  String get watchAdForHintBody =>
      'Bu bulmaca için ekstra bir ipucu açmak üzere kısa bir reklam izle.';

  @override
  String get watchAdForUndo => 'Geri almak için reklam izle';

  @override
  String get watchAdForUndoTitle => 'Geri almaya mı ihtiyacın var?';

  @override
  String get watchAdForUndoBody =>
      'Bu bulmaca için ekstra bir geri alma açmak üzere kısa bir reklam izle.';

  @override
  String get watchAd => 'Reklamı izle';

  @override
  String get adNotReady => 'Reklam henüz hazır değil. Biraz sonra tekrar dene.';

  @override
  String get extraHintGranted => 'Ekstra ipucu açıldı!';

  @override
  String get extraUndoGranted => 'Ekstra geri alma açıldı!';

  @override
  String get cancel => 'İptal';

  @override
  String levelStartMessage(int level) {
    return 'Seviye $level';
  }

  @override
  String get cellCatSemantic =>
      'Kedi yerleştirildi. Kaldırmak için çift dokun.';

  @override
  String get cellBlockedSemantic => 'Boş işaretli. Temizlemek için dokun.';

  @override
  String get cellEmptySemantic =>
      'Boş kare. X için dokun, kedi için çift dokun.';

  @override
  String get streakNotifTitle => 'Günlük seri';

  @override
  String get streakNotifBody => 'Serini koru — bugünün check-in\'ini al!';

  @override
  String get streakNotifChannel => 'Seri hatırlatmaları';

  @override
  String get continueShortcut => 'Devam';

  @override
  String get streakShortcut => 'Günlük seri';

  @override
  String get contactSupport => 'Desteke e-posta';

  @override
  String get gameCenterLeaderboards => 'Liderlik tabloları';

  @override
  String get gameCenterAchievements => 'Game Center başarımları';

  @override
  String get gameCenterSubtitle =>
      'Game Center ile arkadaşlarınla skorları karşılaştır';

  @override
  String get privacyPolicyBody =>
      'Pawdoku is an offline puzzle game.\n\nData we store on your device\n• Game progress, settings, language, and optional mid-level session saves using on-device storage.\n• Achievement and streak information.\n\nOptional notifications\n• If you enable streak reminders, the app may schedule a local notification on your device. These notifications are created locally and are not sent through our servers. You can turn them off anytime in Settings.\n\nWhat we do not do\n• We do not require an account.\n• We do not sell your data.\n• We do not use advertising or tracking SDKs in this version.\n• We do not collect precise location, contacts, photos, or microphone data.\n\nSharing\n• If you use Share, content you choose is sent through the system share sheet to apps you select.\n• If you contact support by email, your message is handled by your mail provider.\n\nChildren\n• Pawdoku is suitable for general audiences and does not knowingly collect personal information from children.\n\nChanges\n• We may update this policy when the app changes. The in-app policy always reflects the current version.\n\n\n\nİsteğe bağlı Game Center\n• Game Center’da oturum açtıysanız Pawdoku ilerlemeyi senkronize edebilir, başarımları açabilir ve skor gönderebilir. Giriş olmadan da çevrimdışı oynanır.\n\nContact\n• Use Support in Settings to reach us by email.';

  @override
  String get loadError => 'İlerleme yüklenemedi. Sıfırdan başlanıyor.';

  @override
  String levelsClearedCount(int cleared, int total) {
    return '$cleared / $total tamamlandı';
  }
}
