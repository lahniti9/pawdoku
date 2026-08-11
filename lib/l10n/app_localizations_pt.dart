// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Pawdoku';

  @override
  String get appTagline => 'Sudoku de gatos';

  @override
  String get play => 'Jogar';

  @override
  String continueLevel(int level) {
    return 'Continuar nível $level';
  }

  @override
  String get levels => 'Níveis';

  @override
  String get settings => 'Configurações';

  @override
  String get cleared => 'Concluídos';

  @override
  String get streak => 'Sequência';

  @override
  String get wins => 'Vitórias';

  @override
  String levelLabel(int level) {
    return 'Nível $level';
  }

  @override
  String scoreLabel(int score) {
    return 'Pontuação $score';
  }

  @override
  String get ruleColor => '1 gato por cor';

  @override
  String get ruleRowCol => '1 gato por coluna e linha';

  @override
  String get ruleTouch => 'Gatos não podem se tocar';

  @override
  String get tutorialWelcomeTitle => 'Bem-vindo ao Pawdoku';

  @override
  String get tutorialWelcomeBody =>
      'Coloque gatos com regras simples de território. Um tutorial rápido vai te guiar pelo tabuleiro.';

  @override
  String get tutorialWelcomeCta => 'Mostre como';

  @override
  String get leavePuzzle => 'Sair do puzzle?';

  @override
  String get leaveProgress => 'O progresso desta tentativa será perdido.';

  @override
  String get stay => 'Ficar';

  @override
  String get leave => 'Sair';

  @override
  String get gotIt => 'Entendi!';

  @override
  String get wellDone => 'Muito bem!';

  @override
  String get onlyOneCatPer => 'Apenas um gato por ';

  @override
  String get color => 'cor';

  @override
  String get doubleTap => 'Toque duplo';

  @override
  String get toPlaceCat => ' para colocar o gato em uma célula.';

  @override
  String get tryGlowingCell => 'Tente na célula brilhante';

  @override
  String get nice => 'Legal! ';

  @override
  String get catsCantSame => 'Gatos não podem estar na ';

  @override
  String get sameRowCol => 'mesma linha ou coluna';

  @override
  String get tapEmptyExclude => 'Toque nas células vazias para excluí-las.';

  @override
  String get noCatsCanBe => 'Nenhum gato pode ficar ';

  @override
  String get adjacent => 'adjacente';

  @override
  String get toEachOther => ' a outro.';

  @override
  String get tapGlowingExclude =>
      'Toque nas células brilhantes para excluí-las.';

  @override
  String get findThe => 'Encontre os ';

  @override
  String get last => 'últimos';

  @override
  String get catsExclaim => ' gatos!';

  @override
  String get toPlaceACat => ' para colocar um gato';

  @override
  String catsPlaced(int placed, int total) {
    return '$placed/$total gatos colocados';
  }

  @override
  String get excellentMastered => 'Excelente! Você dominou as regras!';

  @override
  String get startGame => 'Começar jogo';

  @override
  String get outOfFish => 'Sem peixes';

  @override
  String get everyMoveCounts => 'Cada jogada conta —\ntente de novo!';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get home => 'Início';

  @override
  String get surgical => 'Cirúrgico';

  @override
  String get precisionZero =>
      'Lógica de precisão com\nabsolutamente zero erros!';

  @override
  String crackedLevel(int level) {
    return 'Você concluiu o nível $level\ncom estilo!';
  }

  @override
  String get purrfect => 'Purrfeito!';

  @override
  String get brilliant => 'Brilhante!';

  @override
  String get clawtastic => 'Garrástico!';

  @override
  String get meowvelous => 'Miauvilhoso!';

  @override
  String get replay => 'Jogar de novo';

  @override
  String get continueBtn => 'Continuar';

  @override
  String get dailyStreak => 'Sequência diária';

  @override
  String get currentStreak => 'Sequência atual';

  @override
  String bestStreak(int best) {
    return 'Melhor sequência: $best';
  }

  @override
  String get tapTheSun => 'Toque no sol e acenda sua sequência!';

  @override
  String get chooseLanguage => 'Escolha seu idioma';

  @override
  String get languageSubtitle =>
      'Você pode mudar isso depois em Configurações.';

  @override
  String get confirmLanguage => 'Continuar';

  @override
  String get howToPlay => 'Como jogar';

  @override
  String get replayTutorial => 'Repetir tutorial para iniciantes';

  @override
  String get howToPlayBody =>
      'Toque duplo para colocar um gato. Toque simples para marcar um X. Você tem 3 peixes — palpites errados custam um! Use dicas e desfazer pelos botões abaixo do tabuleiro.';

  @override
  String get findTheCats => 'Encontre os gatos';

  @override
  String get cuteAndFun => 'Fofo e divertido';

  @override
  String get language => 'Idioma';

  @override
  String get coachDoubleTap =>
      'Toque duas vezes em uma casa para colocar um gato';

  @override
  String get coachMarkX => 'Toque uma vez para marcar um X';

  @override
  String get coachNoTouch =>
      'Gatos precisam de espaço — eles não podem se tocar!';

  @override
  String get skip => 'Pular';

  @override
  String get back => 'Voltar';

  @override
  String get dayFri => 'SEX';

  @override
  String get daySat => 'SÁB';

  @override
  String get daySun => 'DOM';

  @override
  String get dayMon => 'SEG';

  @override
  String get dayTue => 'TER';

  @override
  String get dayWed => 'QUA';

  @override
  String get dayThu => 'QUI';

  @override
  String get paused => 'Pausado';

  @override
  String get resume => 'Continuar';

  @override
  String get restart => 'Reiniciar';

  @override
  String get statistics => 'Estatísticas';

  @override
  String get newBestScore => 'Novo recorde!';

  @override
  String get newBestTime => 'Novo melhor tempo!';

  @override
  String timeStat(String time) {
    return 'Tempo $time';
  }

  @override
  String scoreStat(int score) {
    return 'Pontos $score';
  }

  @override
  String get losses => 'Derrotas';

  @override
  String get perfects => 'Perfeitos';

  @override
  String get playTime => 'Tempo de jogo';

  @override
  String get achievements => 'Conquistas';

  @override
  String get bestScoresTitle => 'Melhores pontuações';

  @override
  String get achFirstWin => 'Primeira vitória';

  @override
  String get achFirstWinSub => 'Conclua o primeiro nível';

  @override
  String get achPerfect => 'Perfeito';

  @override
  String get achPerfectSub => 'Termine com todos os peixes';

  @override
  String get achStreak3 => 'Em sequência';

  @override
  String get achStreak3Sub => 'Sequência diária de 3 dias';

  @override
  String get achStreak7 => 'Semana felina';

  @override
  String get achStreak7Sub => 'Sequência diária de 7 dias';

  @override
  String get achLevels10 => 'Cadete felino';

  @override
  String get achLevels10Sub => 'Conclua 10 níveis';

  @override
  String get achLevels25 => 'Pro das patas';

  @override
  String get achLevels25Sub => 'Conclua 25 níveis';

  @override
  String get achNoHints => 'Lógica pura';

  @override
  String get achNoHintsSub => 'Vença sem dicas';

  @override
  String get locked => 'Bloqueado';

  @override
  String get pause => 'Pausar';

  @override
  String get share => 'Partilhar';

  @override
  String get resumePuzzle => 'Retomar';

  @override
  String get skipForNow => 'Agora não';

  @override
  String get remindDaily => 'Lembrar-me diariamente';

  @override
  String get muteAll => 'Silenciar tudo';

  @override
  String get musicLabel => 'Música';

  @override
  String get soundEffects => 'Efeitos sonoros';

  @override
  String get hapticsLabel => 'Feedback háptico';

  @override
  String get highlightRules => 'Destacar regras';

  @override
  String get confirmLeave => 'Confirmar antes de sair';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get support => 'Suporte';

  @override
  String get streakReminders => 'Lembretes de sequência';

  @override
  String get offlinePack => 'Pacote de puzzles offline';

  @override
  String shareWinText(int level, int score, String time) {
    return 'Concluí o nível $level do Pawdoku com $score pontos em $time! Consegues bater-me?';
  }

  @override
  String get muteAllSubtitle => 'Silencia música e efeitos sonoros';

  @override
  String get musicSubtitle => 'Trilhas de fundo aconchegantes';

  @override
  String get sfxSubtitle => 'Toques, colocações, vitórias e erros';

  @override
  String get hapticsSubtitle => 'Vibração em jogadas e erros';

  @override
  String get highlightRulesSubtitle => 'Destaca o cartão da regra relevante';

  @override
  String get streakRemindersSubtitle => 'Lembrete diário por volta das 19h';

  @override
  String get undo => 'Desfazer';

  @override
  String get hint => 'Dica';

  @override
  String get watchAdForHint => 'Ver anúncio para dica';

  @override
  String get watchAdForHintTitle => 'Precisa de uma dica?';

  @override
  String get watchAdForHintBody =>
      'Assista a um anúncio curto para desbloquear uma dica extra neste puzzle.';

  @override
  String get watchAdForUndo => 'Ver anúncio para desfazer';

  @override
  String get watchAdForUndoTitle => 'Precisa desfazer?';

  @override
  String get watchAdForUndoBody =>
      'Assista a um anúncio curto para desbloquear um desfazer extra neste puzzle.';

  @override
  String get watchAd => 'Ver anúncio';

  @override
  String get adNotReady =>
      'O anúncio ainda não está pronto. Tente novamente em breve.';

  @override
  String get extraHintGranted => 'Dica extra desbloqueada!';

  @override
  String get extraUndoGranted => 'Desfazer extra desbloqueado!';

  @override
  String get cancel => 'Cancelar';

  @override
  String levelStartMessage(int level) {
    return 'Nível $level';
  }

  @override
  String get cellCatSemantic => 'Gato colocado. Toque duplo para remover.';

  @override
  String get cellBlockedSemantic => 'Marcado vazio. Toque para limpar.';

  @override
  String get cellEmptySemantic =>
      'Casa vazia. Toque para X, toque duplo para gato.';

  @override
  String get streakNotifTitle => 'Sequência diária';

  @override
  String get streakNotifBody =>
      'Mantenha sua sequência — registre o check-in de hoje!';

  @override
  String get streakNotifChannel => 'Lembretes de sequência';

  @override
  String get continueShortcut => 'Continuar';

  @override
  String get streakShortcut => 'Sequência diária';

  @override
  String get contactSupport => 'Enviar e-mail ao suporte';

  @override
  String get gameCenterLeaderboards => 'Placares';

  @override
  String get gameCenterAchievements => 'Conquistas do Game Center';

  @override
  String get gameCenterSubtitle =>
      'Compare pontuações com amigos no Game Center';

  @override
  String get privacyPolicyBody =>
      'Pawdoku is an offline puzzle game.\n\nData we store on your device\n• Game progress, settings, language, and optional mid-level session saves using on-device storage.\n• Achievement and streak information.\n\nOptional notifications\n• If you enable streak reminders, the app may schedule a local notification on your device. These notifications are created locally and are not sent through our servers. You can turn them off anytime in Settings.\n\nWhat we do not do\n• We do not require an account.\n• We do not sell your data.\n• We do not use advertising or tracking SDKs in this version.\n• We do not collect precise location, contacts, photos, or microphone data.\n\nSharing\n• If you use Share, content you choose is sent through the system share sheet to apps you select.\n• If you contact support by email, your message is handled by your mail provider.\n\nChildren\n• Pawdoku is suitable for general audiences and does not knowingly collect personal information from children.\n\nChanges\n• We may update this policy when the app changes. The in-app policy always reflects the current version.\n\n\n\nGame Center opcional\n• Se você estiver no Game Center, o Pawdoku pode sincronizar o progresso, desbloquear conquistas e enviar placares. O jogo funciona offline sem login.\n\nContact\n• Use Support in Settings to reach us by email.';

  @override
  String get loadError =>
      'Não foi possível carregar seu progresso. Começando do zero.';

  @override
  String levelsClearedCount(int cleared, int total) {
    return '$cleared de $total concluídos';
  }
}
