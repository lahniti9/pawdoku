// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Pawdoku';

  @override
  String get appTagline => 'Sudoku des chats';

  @override
  String get play => 'Jouer';

  @override
  String continueLevel(int level) {
    return 'Continuer le niveau $level';
  }

  @override
  String get levels => 'Niveaux';

  @override
  String get settings => 'Réglages';

  @override
  String get cleared => 'Réussis';

  @override
  String get streak => 'Série';

  @override
  String get wins => 'Victoires';

  @override
  String levelLabel(int level) {
    return 'Niveau $level';
  }

  @override
  String scoreLabel(int score) {
    return 'Score $score';
  }

  @override
  String get ruleColor => '1 chat par couleur';

  @override
  String get ruleRowCol => '1 chat par colonne et ligne';

  @override
  String get ruleTouch => 'Les chats ne peuvent pas se toucher';

  @override
  String get tutorialWelcomeTitle => 'Bienvenue dans Pawdoku';

  @override
  String get tutorialWelcomeBody =>
      'Placez des chats avec des règles de territoire simples. Un tutoriel rapide vous guide sur le plateau.';

  @override
  String get tutorialWelcomeCta => 'Montrez-moi';

  @override
  String get leavePuzzle => 'Quitter le puzzle ?';

  @override
  String get leaveProgress => 'La progression de cette tentative sera perdue.';

  @override
  String get stay => 'Rester';

  @override
  String get leave => 'Quitter';

  @override
  String get gotIt => 'Compris !';

  @override
  String get wellDone => 'Bravo !';

  @override
  String get onlyOneCatPer => 'Un seul chat par ';

  @override
  String get color => 'couleur';

  @override
  String get doubleTap => 'Double appui';

  @override
  String get toPlaceCat => ' pour placer le chat sur une case.';

  @override
  String get tryGlowingCell => 'Essaie sur la case lumineuse';

  @override
  String get nice => 'Bien ! ';

  @override
  String get catsCantSame => 'Les chats ne peuvent pas être sur la ';

  @override
  String get sameRowCol => 'même ligne ou colonne';

  @override
  String get tapEmptyExclude => 'Touche les cases vides pour les exclure.';

  @override
  String get noCatsCanBe => 'Aucun chat ne peut être ';

  @override
  String get adjacent => 'adjacents';

  @override
  String get toEachOther => ' à un autre.';

  @override
  String get tapGlowingExclude =>
      'Touche les cases lumineuses pour les exclure.';

  @override
  String get findThe => 'Trouve les ';

  @override
  String get last => 'derniers';

  @override
  String get catsExclaim => ' chats !';

  @override
  String get toPlaceACat => ' pour placer un chat';

  @override
  String catsPlaced(int placed, int total) {
    return '$placed/$total chats placés';
  }

  @override
  String get excellentMastered => 'Excellent ! Tu as maîtrisé les règles !';

  @override
  String get startGame => 'Commencer';

  @override
  String get outOfFish => 'Plus de poissons';

  @override
  String get everyMoveCounts => 'Chaque coup compte —\nréessaie !';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get home => 'Accueil';

  @override
  String get surgical => 'Chirurgical';

  @override
  String get precisionZero =>
      'Une logique de précision avec\nabsolument zéro erreur !';

  @override
  String crackedLevel(int level) {
    return 'Tu as réussi le niveau $level\navec style !';
  }

  @override
  String get purrfect => 'Purrfait !';

  @override
  String get brilliant => 'Brillant !';

  @override
  String get clawtastic => 'Grifftastique !';

  @override
  String get meowvelous => 'Miaouveilleux !';

  @override
  String get replay => 'Rejouer';

  @override
  String get continueBtn => 'Continuer';

  @override
  String get dailyStreak => 'Série quotidienne';

  @override
  String get currentStreak => 'Série actuelle';

  @override
  String bestStreak(int best) {
    return 'Meilleure série : $best';
  }

  @override
  String get tapTheSun => 'Touche le soleil, allume ta série !';

  @override
  String get chooseLanguage => 'Choisis ta langue';

  @override
  String get languageSubtitle =>
      'Tu pourras la changer plus tard dans les Réglages.';

  @override
  String get confirmLanguage => 'Continuer';

  @override
  String get howToPlay => 'Comment jouer';

  @override
  String get replayTutorial => 'Rejouer le tutoriel débutant';

  @override
  String get howToPlayBody =>
      'Double-tap pour placer un chat. Un tap pour marquer un X. Tu as 3 poissons — une erreur en coûte un ! Utilise les indices et l\'annulation via les boutons sous le plateau.';

  @override
  String get findTheCats => 'Trouve les chats';

  @override
  String get cuteAndFun => 'Mignon et amusant';

  @override
  String get language => 'Langue';

  @override
  String get coachDoubleTap => 'Double-tap sur une case pour placer un chat';

  @override
  String get coachMarkX => 'Touche une fois pour marquer un X';

  @override
  String get coachNoTouch =>
      'Les chats ont besoin d\'espace — ils ne peuvent pas se toucher !';

  @override
  String get skip => 'Passer';

  @override
  String get back => 'Retour';

  @override
  String get dayFri => 'VEN';

  @override
  String get daySat => 'SAM';

  @override
  String get daySun => 'DIM';

  @override
  String get dayMon => 'LUN';

  @override
  String get dayTue => 'MAR';

  @override
  String get dayWed => 'MER';

  @override
  String get dayThu => 'JEU';

  @override
  String get paused => 'Pause';

  @override
  String get resume => 'Reprendre';

  @override
  String get restart => 'Recommencer';

  @override
  String get statistics => 'Statistiques';

  @override
  String get newBestScore => 'Nouveau record !';

  @override
  String get newBestTime => 'Nouveau meilleur temps !';

  @override
  String timeStat(String time) {
    return 'Temps $time';
  }

  @override
  String scoreStat(int score) {
    return 'Score $score';
  }

  @override
  String get losses => 'Défaites';

  @override
  String get perfects => 'Parfaits';

  @override
  String get playTime => 'Temps de jeu';

  @override
  String get achievements => 'Succès';

  @override
  String get bestScoresTitle => 'Meilleurs scores';

  @override
  String get achFirstWin => 'Première victoire';

  @override
  String get achFirstWinSub => 'Termine ton premier niveau';

  @override
  String get achPerfect => 'Parfait';

  @override
  String get achPerfectSub => 'Finis avec tous les poissons';

  @override
  String get achStreak3 => 'Sur une lancée';

  @override
  String get achStreak3Sub => 'Série quotidienne de 3 jours';

  @override
  String get achStreak7 => 'Semaine féline';

  @override
  String get achStreak7Sub => 'Série quotidienne de 7 jours';

  @override
  String get achLevels10 => 'Cadet chat';

  @override
  String get achLevels10Sub => 'Termine 10 niveaux';

  @override
  String get achLevels25 => 'Pro des pattes';

  @override
  String get achLevels25Sub => 'Termine 25 niveaux';

  @override
  String get achNoHints => 'Logique pure';

  @override
  String get achNoHintsSub => 'Gagne sans indices';

  @override
  String get locked => 'Verrouillé';

  @override
  String get pause => 'Pause';

  @override
  String get share => 'Partager';

  @override
  String get resumePuzzle => 'Reprendre';

  @override
  String get skipForNow => 'Plus tard';

  @override
  String get remindDaily => 'Me rappeler chaque jour';

  @override
  String get muteAll => 'Tout couper';

  @override
  String get musicLabel => 'Musique';

  @override
  String get soundEffects => 'Effets sonores';

  @override
  String get hapticsLabel => 'Retours haptiques';

  @override
  String get highlightRules => 'Surligner les règles';

  @override
  String get confirmLeave => 'Confirmer avant de quitter';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get support => 'Assistance';

  @override
  String get streakReminders => 'Rappels de série';

  @override
  String get offlinePack => 'Pack de puzzles hors ligne';

  @override
  String shareWinText(int level, int score, String time) {
    return 'J’ai terminé le niveau $level de Pawdoku avec un score de $score en $time ! Sauras-tu faire mieux ?';
  }

  @override
  String get muteAllSubtitle => 'Coupe la musique et les effets sonores';

  @override
  String get musicSubtitle => 'Musiques d\'ambiance douces';

  @override
  String get sfxSubtitle => 'Touches, placements, victoires et erreurs';

  @override
  String get hapticsSubtitle => 'Vibre lors des coups et des erreurs';

  @override
  String get highlightRulesSubtitle => 'Met en évidence la carte de règle';

  @override
  String get streakRemindersSubtitle => 'Rappel quotidien vers 19 h';

  @override
  String get undo => 'Annuler';

  @override
  String get hint => 'Indice';

  @override
  String get watchAdForHint => 'Voir une pub pour un indice';

  @override
  String get watchAdForHintTitle => 'Besoin d’un indice ?';

  @override
  String get watchAdForHintBody =>
      'Regardez une courte publicité pour débloquer un indice supplémentaire.';

  @override
  String get watchAdForUndo => 'Voir une pub pour annuler';

  @override
  String get watchAdForUndoTitle => 'Besoin d’annuler ?';

  @override
  String get watchAdForUndoBody =>
      'Regardez une courte publicité pour débloquer une annulation supplémentaire.';

  @override
  String get watchAd => 'Voir la pub';

  @override
  String get adNotReady =>
      'La publicité n’est pas encore prête. Réessayez dans un instant.';

  @override
  String get extraHintGranted => 'Indice supplémentaire débloqué !';

  @override
  String get extraUndoGranted => 'Annulation supplémentaire débloquée !';

  @override
  String get cancel => 'Annuler';

  @override
  String levelStartMessage(int level) {
    return 'Niveau $level';
  }

  @override
  String get cellCatSemantic => 'Chat placé. Double appui pour retirer.';

  @override
  String get cellBlockedSemantic => 'Case marquée. Appuie pour effacer.';

  @override
  String get cellEmptySemantic =>
      'Case vide. Appuie pour X, double appui pour un chat.';

  @override
  String get streakNotifTitle => 'Série quotidienne';

  @override
  String get streakNotifBody => 'Garde ta série — valide le check-in du jour !';

  @override
  String get streakNotifChannel => 'Rappels de série';

  @override
  String get continueShortcut => 'Continuer';

  @override
  String get streakShortcut => 'Série quotidienne';

  @override
  String get contactSupport => 'Écrire au support';

  @override
  String get gameCenterLeaderboards => 'Classements';

  @override
  String get gameCenterAchievements => 'Succès Game Center';

  @override
  String get gameCenterSubtitle =>
      'Comparez vos scores avec vos amis via Game Center';

  @override
  String get privacyPolicyBody =>
      'Pawdoku is an offline puzzle game.\n\nData we store on your device\n• Game progress, settings, language, and optional mid-level session saves using on-device storage.\n• Achievement and streak information.\n\nOptional notifications\n• If you enable streak reminders, the app may schedule a local notification on your device. These notifications are created locally and are not sent through our servers. You can turn them off anytime in Settings.\n\nWhat we do not do\n• We do not require an account.\n• We do not sell your data.\n• We do not use advertising or tracking SDKs in this version.\n• We do not collect precise location, contacts, photos, or microphone data.\n\nSharing\n• If you use Share, content you choose is sent through the system share sheet to apps you select.\n• If you contact support by email, your message is handled by your mail provider.\n\nChildren\n• Pawdoku is suitable for general audiences and does not knowingly collect personal information from children.\n\nChanges\n• We may update this policy when the app changes. The in-app policy always reflects the current version.\n\n\n\nGame Center optionnel\n• Si vous êtes connecté à Game Center, Pawdoku peut synchroniser la progression, débloquer des succès et envoyer des scores. Le jeu fonctionne hors ligne sans compte.\n\nContact\n• Use Support in Settings to reach us by email.';

  @override
  String get loadError =>
      'Impossible de charger ta progression. Nouveau départ.';

  @override
  String levelsClearedCount(int cleared, int total) {
    return '$cleared sur $total terminés';
  }
}
