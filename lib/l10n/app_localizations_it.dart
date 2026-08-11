// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Pawdoku';

  @override
  String get appTagline => 'Sudoku dei gatti';

  @override
  String get play => 'Gioca';

  @override
  String continueLevel(int level) {
    return 'Continua livello $level';
  }

  @override
  String get levels => 'Livelli';

  @override
  String get settings => 'Impostazioni';

  @override
  String get cleared => 'Completati';

  @override
  String get streak => 'Serie';

  @override
  String get wins => 'Vittorie';

  @override
  String levelLabel(int level) {
    return 'Livello $level';
  }

  @override
  String scoreLabel(int score) {
    return 'Punteggio $score';
  }

  @override
  String get ruleColor => '1 gatto per colore';

  @override
  String get ruleRowCol => '1 gatto per colonna e riga';

  @override
  String get ruleTouch => 'I gatti non possono toccarsi';

  @override
  String get tutorialWelcomeTitle => 'Benvenuto in Pawdoku';

  @override
  String get tutorialWelcomeBody =>
      'Posiziona i gatti con semplici regole di territorio. Un tutorial rapido ti guida sulla scacchiera.';

  @override
  String get tutorialWelcomeCta => 'Mostrami come';

  @override
  String get leavePuzzle => 'Lasciare il puzzle?';

  @override
  String get leaveProgress => 'I progressi di questo tentativo andranno persi.';

  @override
  String get stay => 'Resta';

  @override
  String get leave => 'Esci';

  @override
  String get gotIt => 'Capito!';

  @override
  String get wellDone => 'Ben fatto!';

  @override
  String get onlyOneCatPer => 'Solo un gatto per ';

  @override
  String get color => 'colore';

  @override
  String get doubleTap => 'Doppio tap';

  @override
  String get toPlaceCat => ' per posizionare il gatto su una casella.';

  @override
  String get tryGlowingCell => 'Provalo sulla casella luminosa';

  @override
  String get nice => 'Bene! ';

  @override
  String get catsCantSame => 'I gatti non possono stare sulla ';

  @override
  String get sameRowCol => 'stessa riga o colonna';

  @override
  String get tapEmptyExclude => 'Tocca le caselle vuote per escluderle.';

  @override
  String get noCatsCanBe => 'Nessun gatto può essere ';

  @override
  String get adjacent => 'adiacente';

  @override
  String get toEachOther => ' a un altro.';

  @override
  String get tapGlowingExclude => 'Tocca le caselle luminose per escluderle.';

  @override
  String get findThe => 'Trova gli ';

  @override
  String get last => 'ultimi';

  @override
  String get catsExclaim => ' gatti!';

  @override
  String get toPlaceACat => ' per posizionare un gatto';

  @override
  String catsPlaced(int placed, int total) {
    return '$placed/$total gatti posizionati';
  }

  @override
  String get excellentMastered => 'Eccellente! Hai padroneggiato le regole!';

  @override
  String get startGame => 'Inizia partita';

  @override
  String get outOfFish => 'Pesci esauriti';

  @override
  String get everyMoveCounts => 'Ogni mossa conta —\nriprova!';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get home => 'Inizio';

  @override
  String get surgical => 'Chirurgico';

  @override
  String get precisionZero =>
      'Logica di precisione con\nassolutamente zero errori!';

  @override
  String crackedLevel(int level) {
    return 'Hai superato il livello $level\ncon stile!';
  }

  @override
  String get purrfect => 'Purrfetto!';

  @override
  String get brilliant => 'Brillante!';

  @override
  String get clawtastic => 'Artigliastico!';

  @override
  String get meowvelous => 'Miaovoloso!';

  @override
  String get replay => 'Rigioca';

  @override
  String get continueBtn => 'Continua';

  @override
  String get dailyStreak => 'Serie giornaliera';

  @override
  String get currentStreak => 'Serie attuale';

  @override
  String bestStreak(int best) {
    return 'Miglior serie: $best';
  }

  @override
  String get tapTheSun => 'Tocca il sole e accendi la tua serie!';

  @override
  String get chooseLanguage => 'Scegli la tua lingua';

  @override
  String get languageSubtitle =>
      'Potrai cambiarla più tardi nelle Impostazioni.';

  @override
  String get confirmLanguage => 'Continua';

  @override
  String get howToPlay => 'Come si gioca';

  @override
  String get replayTutorial => 'Rivedi il tutorial per principianti';

  @override
  String get howToPlayBody =>
      'Doppio tap per posizionare un gatto. Un tap per segnare una X. Hai 3 pesci — ogni errore ne costa uno! Usa i suggerimenti e l\'annulla dai pulsanti sotto la scacchiera.';

  @override
  String get findTheCats => 'Trova i gatti';

  @override
  String get cuteAndFun => 'Carino e divertente';

  @override
  String get language => 'Lingua';

  @override
  String get coachDoubleTap =>
      'Doppio tap su una casella per posizionare un gatto';

  @override
  String get coachMarkX => 'Tocca una volta per segnare una X';

  @override
  String get coachNoTouch =>
      'I gatti hanno bisogno di spazio — non possono toccarsi!';

  @override
  String get skip => 'Salta';

  @override
  String get back => 'Indietro';

  @override
  String get dayFri => 'VEN';

  @override
  String get daySat => 'SAB';

  @override
  String get daySun => 'DOM';

  @override
  String get dayMon => 'LUN';

  @override
  String get dayTue => 'MAR';

  @override
  String get dayWed => 'MER';

  @override
  String get dayThu => 'GIO';

  @override
  String get paused => 'In pausa';

  @override
  String get resume => 'Riprendi';

  @override
  String get restart => 'Ricomincia';

  @override
  String get statistics => 'Statistiche';

  @override
  String get newBestScore => 'Nuovo record!';

  @override
  String get newBestTime => 'Nuovo miglior tempo!';

  @override
  String timeStat(String time) {
    return 'Tempo $time';
  }

  @override
  String scoreStat(int score) {
    return 'Punteggio $score';
  }

  @override
  String get losses => 'Sconfitte';

  @override
  String get perfects => 'Perfetti';

  @override
  String get playTime => 'Tempo di gioco';

  @override
  String get achievements => 'Obiettivi';

  @override
  String get bestScoresTitle => 'Migliori punteggi';

  @override
  String get achFirstWin => 'Prima vittoria';

  @override
  String get achFirstWinSub => 'Completa il primo livello';

  @override
  String get achPerfect => 'Perfetto';

  @override
  String get achPerfectSub => 'Finisci con tutti i pesci';

  @override
  String get achStreak3 => 'In forma';

  @override
  String get achStreak3Sub => 'Serie giornaliera di 3 giorni';

  @override
  String get achStreak7 => 'Settimana felina';

  @override
  String get achStreak7Sub => 'Serie giornaliera di 7 giorni';

  @override
  String get achLevels10 => 'Cadetto gatto';

  @override
  String get achLevels10Sub => 'Completa 10 livelli';

  @override
  String get achLevels25 => 'Pro delle zampe';

  @override
  String get achLevels25Sub => 'Completa 25 livelli';

  @override
  String get achNoHints => 'Logica pura';

  @override
  String get achNoHintsSub => 'Vinci senza suggerimenti';

  @override
  String get locked => 'Bloccato';

  @override
  String get pause => 'Pausa';

  @override
  String get share => 'Condividi';

  @override
  String get resumePuzzle => 'Riprendi';

  @override
  String get skipForNow => 'Salta per ora';

  @override
  String get remindDaily => 'Ricordamelo ogni giorno';

  @override
  String get muteAll => 'Silenzia tutto';

  @override
  String get musicLabel => 'Musica';

  @override
  String get soundEffects => 'Effetti sonori';

  @override
  String get hapticsLabel => 'Feedback aptico';

  @override
  String get highlightRules => 'Evidenzia regole';

  @override
  String get confirmLeave => 'Conferma prima di uscire';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get support => 'Supporto';

  @override
  String get streakReminders => 'Promemoria serie';

  @override
  String get offlinePack => 'Pacchetto puzzle offline';

  @override
  String shareWinText(int level, int score, String time) {
    return 'Ho completato il livello $level di Pawdoku con $score punti in $time! Riesci a battermi?';
  }

  @override
  String get muteAllSubtitle => 'Silenzia musica ed effetti';

  @override
  String get musicSubtitle => 'Brani di sottofondo accoglienti';

  @override
  String get sfxSubtitle => 'Tocchi, piazzamenti, vittorie ed errori';

  @override
  String get hapticsSubtitle => 'Vibrazione su mosse ed errori';

  @override
  String get highlightRulesSubtitle => 'Evidenzia la carta regola';

  @override
  String get streakRemindersSubtitle => 'Promemoria quotidiano verso le 19';

  @override
  String get undo => 'Annulla';

  @override
  String get hint => 'Suggerimento';

  @override
  String get watchAdForHint => 'Guarda un annuncio per un suggerimento';

  @override
  String get watchAdForHintTitle => 'Ti serve un suggerimento?';

  @override
  String get watchAdForHintBody =>
      'Guarda un breve annuncio per sbloccare un suggerimento extra in questo puzzle.';

  @override
  String get watchAdForUndo => 'Guarda un annuncio per annullare';

  @override
  String get watchAdForUndoTitle => 'Ti serve annulla?';

  @override
  String get watchAdForUndoBody =>
      'Guarda un breve annuncio per sbloccare un annulla extra in questo puzzle.';

  @override
  String get watchAd => 'Guarda annuncio';

  @override
  String get adNotReady =>
      'L’annuncio non è ancora pronto. Riprova tra un momento.';

  @override
  String get extraHintGranted => 'Suggerimento extra sbloccato!';

  @override
  String get extraUndoGranted => 'Annulla extra sbloccato!';

  @override
  String get cancel => 'Annulla';

  @override
  String levelStartMessage(int level) {
    return 'Livello $level';
  }

  @override
  String get cellCatSemantic => 'Gatto piazzato. Doppio tocco per rimuovere.';

  @override
  String get cellBlockedSemantic => 'Segnato vuoto. Tocca per cancellare.';

  @override
  String get cellEmptySemantic =>
      'Casella vuota. Tocca per X, doppio tocco per gatto.';

  @override
  String get streakNotifTitle => 'Serie giornaliera';

  @override
  String get streakNotifBody =>
      'Mantieni la serie — registra il check-in di oggi!';

  @override
  String get streakNotifChannel => 'Promemoria serie';

  @override
  String get continueShortcut => 'Continua';

  @override
  String get streakShortcut => 'Serie giornaliera';

  @override
  String get contactSupport => 'Email al supporto';

  @override
  String get gameCenterLeaderboards => 'Classifiche';

  @override
  String get gameCenterAchievements => 'Obiettivi Game Center';

  @override
  String get gameCenterSubtitle =>
      'Confronta i punteggi con gli amici tramite Game Center';

  @override
  String get privacyPolicyBody =>
      'Pawdoku is an offline puzzle game.\n\nData we store on your device\n• Game progress, settings, language, and optional mid-level session saves using on-device storage.\n• Achievement and streak information.\n\nOptional notifications\n• If you enable streak reminders, the app may schedule a local notification on your device. These notifications are created locally and are not sent through our servers. You can turn them off anytime in Settings.\n\nWhat we do not do\n• We do not require an account.\n• We do not sell your data.\n• We do not use advertising or tracking SDKs in this version.\n• We do not collect precise location, contacts, photos, or microphone data.\n\nSharing\n• If you use Share, content you choose is sent through the system share sheet to apps you select.\n• If you contact support by email, your message is handled by your mail provider.\n\nChildren\n• Pawdoku is suitable for general audiences and does not knowingly collect personal information from children.\n\nChanges\n• We may update this policy when the app changes. The in-app policy always reflects the current version.\n\n\n\nGame Center facoltativo\n• Se sei connesso a Game Center, Pawdoku può sincronizzare i progressi, sbloccare obiettivi e inviare punteggi. Il gioco funziona offline senza accesso.\n\nContact\n• Use Support in Settings to reach us by email.';

  @override
  String get loadError =>
      'Impossibile caricare i progressi. Si riparte da zero.';

  @override
  String levelsClearedCount(int cleared, int total) {
    return '$cleared di $total completati';
  }
}
