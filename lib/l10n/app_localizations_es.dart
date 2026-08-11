// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Pawdoku';

  @override
  String get appTagline => 'Sudoku de gatos';

  @override
  String get play => 'Jugar';

  @override
  String continueLevel(int level) {
    return 'Continuar nivel $level';
  }

  @override
  String get levels => 'Niveles';

  @override
  String get settings => 'Ajustes';

  @override
  String get cleared => 'Completados';

  @override
  String get streak => 'Racha';

  @override
  String get wins => 'Victorias';

  @override
  String levelLabel(int level) {
    return 'Nivel $level';
  }

  @override
  String scoreLabel(int score) {
    return 'Puntuación $score';
  }

  @override
  String get ruleColor => '1 gato por color';

  @override
  String get ruleRowCol => '1 gato por columna y fila';

  @override
  String get ruleTouch => 'Los gatos no pueden tocarse';

  @override
  String get tutorialWelcomeTitle => 'Bienvenido a Pawdoku';

  @override
  String get tutorialWelcomeBody =>
      'Coloca gatos con reglas de territorio simples. Un tutorial rápido te guiará por el tablero.';

  @override
  String get tutorialWelcomeCta => 'Muéstrame cómo';

  @override
  String get leavePuzzle => '¿Salir del puzzle?';

  @override
  String get leaveProgress => 'Se perderá el progreso de este intento.';

  @override
  String get stay => 'Quedarse';

  @override
  String get leave => 'Salir';

  @override
  String get gotIt => '¡Entendido!';

  @override
  String get wellDone => '¡Bien hecho!';

  @override
  String get onlyOneCatPer => 'Solo un gato por ';

  @override
  String get color => 'color';

  @override
  String get doubleTap => 'Doble toque';

  @override
  String get toPlaceCat => ' para colocar el gato en una casilla.';

  @override
  String get tryGlowingCell => 'Pruébalo en la casilla brillante';

  @override
  String get nice => '¡Bien! ';

  @override
  String get catsCantSame => 'Los gatos no pueden estar en la ';

  @override
  String get sameRowCol => 'misma fila o columna';

  @override
  String get tapEmptyExclude => 'Toca las casillas vacías para excluirlas.';

  @override
  String get noCatsCanBe => 'Ningún gato puede estar ';

  @override
  String get adjacent => 'adyacente';

  @override
  String get toEachOther => ' a otro.';

  @override
  String get tapGlowingExclude =>
      'Toca las casillas brillantes para excluirlas.';

  @override
  String get findThe => '¡Encuentra los ';

  @override
  String get last => 'últimos';

  @override
  String get catsExclaim => ' gatos!';

  @override
  String get toPlaceACat => ' para colocar un gato';

  @override
  String catsPlaced(int placed, int total) {
    return '$placed/$total gatos colocados';
  }

  @override
  String get excellentMastered => '¡Excelente! ¡Has dominado las reglas!';

  @override
  String get startGame => 'Empezar partida';

  @override
  String get outOfFish => 'Sin peces';

  @override
  String get everyMoveCounts =>
      'Cada movimiento cuenta —\n¡inténtalo de nuevo!';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get home => 'Inicio';

  @override
  String get surgical => 'Quirúrgico';

  @override
  String get precisionZero => '¡Lógica de precisión con\ncero errores!';

  @override
  String crackedLevel(int level) {
    return '¡Has superado el nivel $level\ncon estilo!';
  }

  @override
  String get purrfect => '¡Purrfecto!';

  @override
  String get brilliant => '¡Brillante!';

  @override
  String get clawtastic => '¡Zarpástico!';

  @override
  String get meowvelous => '¡Miauvilloso!';

  @override
  String get replay => 'Repetir';

  @override
  String get continueBtn => 'Continuar';

  @override
  String get dailyStreak => 'Racha diaria';

  @override
  String get currentStreak => 'Racha actual';

  @override
  String bestStreak(int best) {
    return 'Mejor racha: $best';
  }

  @override
  String get tapTheSun => '¡Toca el sol y enciende tu racha!';

  @override
  String get chooseLanguage => 'Elige tu idioma';

  @override
  String get languageSubtitle => 'Puedes cambiarlo más tarde en Ajustes.';

  @override
  String get confirmLanguage => 'Continuar';

  @override
  String get howToPlay => 'Cómo jugar';

  @override
  String get replayTutorial => 'Repetir tutorial para principiantes';

  @override
  String get howToPlayBody =>
      'Doble toque para colocar un gato. Un toque para marcar una X. Tienes 3 peces: ¡cada fallo cuesta uno! Usa las pistas y deshacer desde los botones debajo del tablero.';

  @override
  String get findTheCats => 'Encuentra los gatos';

  @override
  String get cuteAndFun => 'Bonito y divertido';

  @override
  String get language => 'Idioma';

  @override
  String get coachDoubleTap =>
      'Doble toque en una casilla para colocar un gato';

  @override
  String get coachMarkX => 'Toca una vez para marcar una X';

  @override
  String get coachNoTouch => '¡Los gatos necesitan espacio: no pueden tocarse!';

  @override
  String get skip => 'Omitir';

  @override
  String get back => 'Atrás';

  @override
  String get dayFri => 'VIE';

  @override
  String get daySat => 'SÁB';

  @override
  String get daySun => 'DOM';

  @override
  String get dayMon => 'LUN';

  @override
  String get dayTue => 'MAR';

  @override
  String get dayWed => 'MIÉ';

  @override
  String get dayThu => 'JUE';

  @override
  String get paused => 'Pausa';

  @override
  String get resume => 'Reanudar';

  @override
  String get restart => 'Reiniciar';

  @override
  String get statistics => 'Estadísticas';

  @override
  String get newBestScore => '¡Nuevo récord!';

  @override
  String get newBestTime => '¡Nuevo mejor tiempo!';

  @override
  String timeStat(String time) {
    return 'Tiempo $time';
  }

  @override
  String scoreStat(int score) {
    return 'Puntos $score';
  }

  @override
  String get losses => 'Derrotas';

  @override
  String get perfects => 'Perfectos';

  @override
  String get playTime => 'Tiempo de juego';

  @override
  String get achievements => 'Logros';

  @override
  String get bestScoresTitle => 'Mejores puntuaciones';

  @override
  String get achFirstWin => 'Primera victoria';

  @override
  String get achFirstWinSub => 'Completa tu primer nivel';

  @override
  String get achPerfect => 'Perfecto';

  @override
  String get achPerfectSub => 'Termina con todos los peces';

  @override
  String get achStreak3 => 'En racha';

  @override
  String get achStreak3Sub => 'Racha diaria de 3 días';

  @override
  String get achStreak7 => 'Semana felina';

  @override
  String get achStreak7Sub => 'Racha diaria de 7 días';

  @override
  String get achLevels10 => 'Cadete gatuno';

  @override
  String get achLevels10Sub => 'Completa 10 niveles';

  @override
  String get achLevels25 => 'Pro de patas';

  @override
  String get achLevels25Sub => 'Completa 25 niveles';

  @override
  String get achNoHints => 'Lógica pura';

  @override
  String get achNoHintsSub => 'Gana sin pistas';

  @override
  String get locked => 'Bloqueado';

  @override
  String get pause => 'Pausa';

  @override
  String get share => 'Compartir';

  @override
  String get resumePuzzle => 'Reanudar';

  @override
  String get skipForNow => 'Ahora no';

  @override
  String get remindDaily => 'Recuérdame cada día';

  @override
  String get muteAll => 'Silenciar todo';

  @override
  String get musicLabel => 'Música';

  @override
  String get soundEffects => 'Efectos de sonido';

  @override
  String get hapticsLabel => 'Respuesta háptica';

  @override
  String get highlightRules => 'Resaltar reglas';

  @override
  String get confirmLeave => 'Confirmar al salir';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get support => 'Soporte';

  @override
  String get streakReminders => 'Recordatorios de racha';

  @override
  String get offlinePack => 'Paquete de puzzles sin conexión';

  @override
  String shareWinText(int level, int score, String time) {
    return '¡Completé el nivel $level de Pawdoku con $score puntos en $time! ¿Puedes superarme?';
  }

  @override
  String get muteAllSubtitle => 'Silencia la música y los efectos';

  @override
  String get musicSubtitle => 'Música de fondo acogedora';

  @override
  String get sfxSubtitle => 'Toques, colocaciones, victorias y errores';

  @override
  String get hapticsSubtitle => 'Vibración en jugadas y errores';

  @override
  String get highlightRulesSubtitle => 'Resalta la carta de regla relevante';

  @override
  String get streakRemindersSubtitle => 'Aviso diario hacia las 19:00';

  @override
  String get undo => 'Deshacer';

  @override
  String get hint => 'Pista';

  @override
  String get watchAdForHint => 'Ver anuncio para pista';

  @override
  String get watchAdForHintTitle => '¿Necesitas una pista?';

  @override
  String get watchAdForHintBody =>
      'Mira un anuncio corto para desbloquear una pista extra en este puzzle.';

  @override
  String get watchAdForUndo => 'Ver anuncio para deshacer';

  @override
  String get watchAdForUndoTitle => '¿Necesitas deshacer?';

  @override
  String get watchAdForUndoBody =>
      'Mira un anuncio corto para desbloquear un deshacer extra en este puzzle.';

  @override
  String get watchAd => 'Ver anuncio';

  @override
  String get adNotReady =>
      'El anuncio aún no está listo. Inténtalo en un momento.';

  @override
  String get extraHintGranted => '¡Pista extra desbloqueada!';

  @override
  String get extraUndoGranted => '¡Deshacer extra desbloqueado!';

  @override
  String get cancel => 'Cancelar';

  @override
  String levelStartMessage(int level) {
    return 'Nivel $level';
  }

  @override
  String get cellCatSemantic => 'Gato colocado. Doble toque para quitar.';

  @override
  String get cellBlockedSemantic => 'Marcado vacío. Toca para limpiar.';

  @override
  String get cellEmptySemantic =>
      'Casilla vacía. Toca para X, doble toque para gato.';

  @override
  String get streakNotifTitle => 'Racha diaria';

  @override
  String get streakNotifBody =>
      '¡Mantén tu racha — reclama el check-in de hoy!';

  @override
  String get streakNotifChannel => 'Recordatorios de racha';

  @override
  String get continueShortcut => 'Continuar';

  @override
  String get streakShortcut => 'Racha diaria';

  @override
  String get contactSupport => 'Enviar correo a soporte';

  @override
  String get gameCenterLeaderboards => 'Clasificaciones';

  @override
  String get gameCenterAchievements => 'Logros de Game Center';

  @override
  String get gameCenterSubtitle =>
      'Compara puntuaciones con amigos en Game Center';

  @override
  String get privacyPolicyBody =>
      'Pawdoku is an offline puzzle game.\n\nData we store on your device\n• Game progress, settings, language, and optional mid-level session saves using on-device storage.\n• Achievement and streak information.\n\nOptional notifications\n• If you enable streak reminders, the app may schedule a local notification on your device. These notifications are created locally and are not sent through our servers. You can turn them off anytime in Settings.\n\nWhat we do not do\n• We do not require an account.\n• We do not sell your data.\n• We do not use advertising or tracking SDKs in this version.\n• We do not collect precise location, contacts, photos, or microphone data.\n\nSharing\n• If you use Share, content you choose is sent through the system share sheet to apps you select.\n• If you contact support by email, your message is handled by your mail provider.\n\nChildren\n• Pawdoku is suitable for general audiences and does not knowingly collect personal information from children.\n\nChanges\n• We may update this policy when the app changes. The in-app policy always reflects the current version.\n\n\n\nGame Center opcional\n• Si inicias sesión en Game Center, Pawdoku puede sincronizar el progreso, desbloquear logros y enviar puntuaciones. El juego funciona sin conexión sin iniciar sesión.\n\nContact\n• Use Support in Settings to reach us by email.';

  @override
  String get loadError => 'No se pudo cargar tu progreso. Empezando de cero.';

  @override
  String levelsClearedCount(int cleared, int total) {
    return '$cleared de $total completados';
  }
}
