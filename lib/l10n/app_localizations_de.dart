// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Pawdoku';

  @override
  String get appTagline => 'Katzen-Sudoku';

  @override
  String get play => 'Spielen';

  @override
  String continueLevel(int level) {
    return 'Level $level fortsetzen';
  }

  @override
  String get levels => 'Level';

  @override
  String get settings => 'Einstellungen';

  @override
  String get cleared => 'Geschafft';

  @override
  String get streak => 'Serie';

  @override
  String get wins => 'Siege';

  @override
  String levelLabel(int level) {
    return 'Stufe $level';
  }

  @override
  String scoreLabel(int score) {
    return 'Punkte $score';
  }

  @override
  String get ruleColor => '1 Katze pro Farbe';

  @override
  String get ruleRowCol => '1 Katze pro Spalte und Zeile';

  @override
  String get ruleTouch => 'Katzen dürfen sich nicht berühren';

  @override
  String get tutorialWelcomeTitle => 'Willkommen bei Pawdoku';

  @override
  String get tutorialWelcomeBody =>
      'Platziere Katzen mit einfachen Territoriumsregeln. Ein kurzes Tutorial führt dich über das Brett.';

  @override
  String get tutorialWelcomeCta => 'Zeig mir wie';

  @override
  String get leavePuzzle => 'Puzzle verlassen?';

  @override
  String get leaveProgress => 'Der Fortschritt dieses Versuchs geht verloren.';

  @override
  String get stay => 'Bleiben';

  @override
  String get leave => 'Verlassen';

  @override
  String get gotIt => 'Verstanden!';

  @override
  String get wellDone => 'Gut gemacht!';

  @override
  String get onlyOneCatPer => 'Nur eine Katze pro ';

  @override
  String get color => 'Farbe';

  @override
  String get doubleTap => 'Doppeltippen';

  @override
  String get toPlaceCat => ', um die Katze auf ein Feld zu setzen.';

  @override
  String get tryGlowingCell => 'Probiere es auf dem leuchtenden Feld';

  @override
  String get nice => 'Super! ';

  @override
  String get catsCantSame => 'Katzen dürfen nicht in derselben ';

  @override
  String get sameRowCol => 'Zeile oder Spalte sein';

  @override
  String get tapEmptyExclude =>
      'Tippe auf leere Felder, um sie auszuschließen.';

  @override
  String get noCatsCanBe => 'Keine Katzen dürfen ';

  @override
  String get adjacent => 'nebeneinander';

  @override
  String get toEachOther => ' stehen.';

  @override
  String get tapGlowingExclude =>
      'Tippe auf die leuchtenden Felder, um sie auszuschließen.';

  @override
  String get findThe => 'Finde die ';

  @override
  String get last => 'letzten';

  @override
  String get catsExclaim => ' Katzen!';

  @override
  String get toPlaceACat => ', um eine Katze zu setzen';

  @override
  String catsPlaced(int placed, int total) {
    return '$placed/$total Katzen gesetzt';
  }

  @override
  String get excellentMastered => 'Ausgezeichnet! Du beherrschst die Regeln!';

  @override
  String get startGame => 'Spiel starten';

  @override
  String get outOfFish => 'Keine Fische mehr';

  @override
  String get everyMoveCounts => 'Jeder Zug zählt —\nversuch es noch einmal!';

  @override
  String get tryAgain => 'Nochmal';

  @override
  String get home => 'Start';

  @override
  String get surgical => 'Präzise';

  @override
  String get precisionZero => 'Präzisionslogik mit absolut\nnull Fehlern!';

  @override
  String crackedLevel(int level) {
    return 'Du hast Level $level\nmit Stil geschafft!';
  }

  @override
  String get purrfect => 'Purrfekt!';

  @override
  String get brilliant => 'Brillant!';

  @override
  String get clawtastic => 'Krallastisch!';

  @override
  String get meowvelous => 'Miauwunderbar!';

  @override
  String get replay => 'Nochmal spielen';

  @override
  String get continueBtn => 'Weiter';

  @override
  String get dailyStreak => 'Tägliche Serie';

  @override
  String get currentStreak => 'Aktuelle Serie';

  @override
  String bestStreak(int best) {
    return 'Beste Serie: $best';
  }

  @override
  String get tapTheSun => 'Tippe auf die Sonne und starte deine Serie!';

  @override
  String get chooseLanguage => 'Wähle deine Sprache';

  @override
  String get languageSubtitle =>
      'Du kannst das später in den Einstellungen ändern.';

  @override
  String get confirmLanguage => 'Weiter';

  @override
  String get howToPlay => 'Spielanleitung';

  @override
  String get replayTutorial => 'Anfänger-Tutorial wiederholen';

  @override
  String get howToPlayBody =>
      'Doppeltippen, um eine Katze zu setzen. Einmal tippen, um ein X zu markieren. Du hast 3 Fische — falsche Tipps kosten einen! Nutze Hinweise und Rückgängig über die Buttons unter dem Brett.';

  @override
  String get findTheCats => 'Finde die Katzen';

  @override
  String get cuteAndFun => 'Süß und spaßig';

  @override
  String get language => 'Sprache';

  @override
  String get coachDoubleTap =>
      'Doppeltippe auf ein Feld, um eine Katze zu setzen';

  @override
  String get coachMarkX => 'Einmal tippen, um ein X zu setzen';

  @override
  String get coachNoTouch =>
      'Katzen brauchen Abstand — sie dürfen sich nicht berühren!';

  @override
  String get skip => 'Überspringen';

  @override
  String get back => 'Zurück';

  @override
  String get dayFri => 'FR';

  @override
  String get daySat => 'SA';

  @override
  String get daySun => 'SO';

  @override
  String get dayMon => 'MO';

  @override
  String get dayTue => 'DI';

  @override
  String get dayWed => 'MI';

  @override
  String get dayThu => 'DO';

  @override
  String get paused => 'Pausiert';

  @override
  String get resume => 'Fortsetzen';

  @override
  String get restart => 'Neustart';

  @override
  String get statistics => 'Statistik';

  @override
  String get newBestScore => 'Neuer Highscore!';

  @override
  String get newBestTime => 'Neue Bestzeit!';

  @override
  String timeStat(String time) {
    return 'Zeit $time';
  }

  @override
  String scoreStat(int score) {
    return 'Punkte $score';
  }

  @override
  String get losses => 'Niederlagen';

  @override
  String get perfects => 'Perfekt';

  @override
  String get playTime => 'Spielzeit';

  @override
  String get achievements => 'Erfolge';

  @override
  String get bestScoresTitle => 'Bestenlisten';

  @override
  String get achFirstWin => 'Erster Sieg';

  @override
  String get achFirstWinSub => 'Schließe dein erstes Level ab';

  @override
  String get achPerfect => 'Perfekt';

  @override
  String get achPerfectSub => 'Mit allen Fischen beenden';

  @override
  String get achStreak3 => 'In Form';

  @override
  String get achStreak3Sub => '3-Tage-Serie';

  @override
  String get achStreak7 => 'Schnurr-Woche';

  @override
  String get achStreak7Sub => '7-Tage-Serie';

  @override
  String get achLevels10 => 'Katzen-Kadett';

  @override
  String get achLevels10Sub => '10 Level schaffen';

  @override
  String get achLevels25 => 'Pfoten-Profi';

  @override
  String get achLevels25Sub => '25 Level schaffen';

  @override
  String get achNoHints => 'Reine Logik';

  @override
  String get achNoHintsSub => 'Ohne Hinweise gewinnen';

  @override
  String get locked => 'Gesperrt';

  @override
  String get pause => 'Pausieren';

  @override
  String get share => 'Teilen';

  @override
  String get resumePuzzle => 'Fortsetzen';

  @override
  String get skipForNow => 'Später';

  @override
  String get remindDaily => 'Täglich erinnern';

  @override
  String get muteAll => 'Alles stummschalten';

  @override
  String get musicLabel => 'Musik';

  @override
  String get soundEffects => 'Soundeffekte';

  @override
  String get hapticsLabel => 'Haptisches Feedback';

  @override
  String get highlightRules => 'Regeln hervorheben';

  @override
  String get confirmLeave => 'Vor dem Verlassen bestätigen';

  @override
  String get privacyPolicy => 'Datenschutz';

  @override
  String get support => 'Hilfe';

  @override
  String get streakReminders => 'Streak-Erinnerungen';

  @override
  String get offlinePack => 'Offline-Puzzlepaket';

  @override
  String shareWinText(int level, int score, String time) {
    return 'Ich habe Pawdoku Level $level mit $score Punkten in $time geschafft! Schaffst du mehr?';
  }

  @override
  String get muteAllSubtitle => 'Musik und Effekte stummschalten';

  @override
  String get musicSubtitle => 'Gemütliche Hintergrundmusik';

  @override
  String get sfxSubtitle => 'Tippen, Platzieren, Siege und Fehler';

  @override
  String get hapticsSubtitle => 'Vibration bei Zügen und Fehlern';

  @override
  String get highlightRulesSubtitle => 'Hebt die passende Regelkarte hervor';

  @override
  String get streakRemindersSubtitle => 'Tägliche Erinnerung gegen 19 Uhr';

  @override
  String get undo => 'Rückgängig';

  @override
  String get hint => 'Hinweis';

  @override
  String get watchAdForHint => 'Werbung für Hinweis ansehen';

  @override
  String get watchAdForHintTitle => 'Brauchst du einen Hinweis?';

  @override
  String get watchAdForHintBody =>
      'Sieh dir eine kurze Werbung an, um einen Extra-Hinweis freizuschalten.';

  @override
  String get watchAdForUndo => 'Werbung für Rückgängig ansehen';

  @override
  String get watchAdForUndoTitle => 'Brauchst du Rückgängig?';

  @override
  String get watchAdForUndoBody =>
      'Sieh dir eine kurze Werbung an, um ein Extra-Rückgängig freizuschalten.';

  @override
  String get watchAd => 'Werbung ansehen';

  @override
  String get adNotReady =>
      'Die Werbung ist noch nicht bereit. Bitte versuche es gleich noch einmal.';

  @override
  String get extraHintGranted => 'Extra-Hinweis freigeschaltet!';

  @override
  String get extraUndoGranted => 'Extra-Rückgängig freigeschaltet!';

  @override
  String get cancel => 'Abbrechen';

  @override
  String levelStartMessage(int level) {
    return 'Stufe $level';
  }

  @override
  String get cellCatSemantic => 'Katze platziert. Doppeltippen zum Entfernen.';

  @override
  String get cellBlockedSemantic => 'Als leer markiert. Tippen zum Löschen.';

  @override
  String get cellEmptySemantic =>
      'Leeres Feld. Tippen für X, doppeltippen für Katze.';

  @override
  String get streakNotifTitle => 'Tages-Serie';

  @override
  String get streakNotifBody =>
      'Halte deine Serie — hol dir den Check-in von heute!';

  @override
  String get streakNotifChannel => 'Serien-Erinnerungen';

  @override
  String get continueShortcut => 'Weiter';

  @override
  String get streakShortcut => 'Tages-Serie';

  @override
  String get contactSupport => 'Support per E-Mail';

  @override
  String get gameCenterLeaderboards => 'Bestenlisten';

  @override
  String get gameCenterAchievements => 'Game-Center-Erfolge';

  @override
  String get gameCenterSubtitle =>
      'Vergleiche Punkte mit Freunden über Game Center';

  @override
  String get privacyPolicyBody =>
      'Pawdoku is an offline puzzle game.\n\nData we store on your device\n• Game progress, settings, language, and optional mid-level session saves using on-device storage.\n• Achievement and streak information.\n\nOptional notifications\n• If you enable streak reminders, the app may schedule a local notification on your device. These notifications are created locally and are not sent through our servers. You can turn them off anytime in Settings.\n\nWhat we do not do\n• We do not require an account.\n• We do not sell your data.\n• We do not use advertising or tracking SDKs in this version.\n• We do not collect precise location, contacts, photos, or microphone data.\n\nSharing\n• If you use Share, content you choose is sent through the system share sheet to apps you select.\n• If you contact support by email, your message is handled by your mail provider.\n\nChildren\n• Pawdoku is suitable for general audiences and does not knowingly collect personal information from children.\n\nChanges\n• We may update this policy when the app changes. The in-app policy always reflects the current version.\n\n\n\nOptionales Game Center\n• Bei Anmeldung im Game Center kann Pawdoku Fortschritt synchronisieren, Erfolge freischalten und Bestenlisten aktualisieren. Das Spiel funktioniert offline ohne Anmeldung.\n\nContact\n• Use Support in Settings to reach us by email.';

  @override
  String get loadError => 'Fortschritt konnte nicht geladen werden. Neustart.';

  @override
  String levelsClearedCount(int cleared, int total) {
    return '$cleared von $total geschafft';
  }
}
