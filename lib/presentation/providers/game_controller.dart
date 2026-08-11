import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/achievements/achievement_catalog.dart';
import '../../core/animation/animation_manager.dart';
import '../../core/audio/audio_manager.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/game_center_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/quick_actions_service.dart';
import '../../core/services/review_service.dart';
import '../../core/utils/haptics.dart';
import '../../core/utils/streak_calendar.dart';
import '../../data/levels/level_catalog.dart';
import '../../data/repositories/progress_repository.dart';
import '../../domain/engines/puzzle_rules.dart';
import '../../domain/models/game_models.dart';
import '../../domain/models/puzzle.dart';
import '../widgets/effects/board_fx.dart';

/// Owns the active puzzle session: marks, hearts, timer, win/lose.
class GameController extends ChangeNotifier with WidgetsBindingObserver {
  GameController({
    required LevelCatalog catalog,
    required ProgressRepository repository,
    AudioManager? audio,
    AnimationManager? animations,
  })  : _catalog = catalog,
        _repository = repository,
        _audio = audio ?? AudioManager.instance,
        _anims = animations ?? AnimationManager.instance {
    WidgetsBinding.instance.addObserver(this);
  }

  final LevelCatalog _catalog;
  final ProgressRepository _repository;
  final AudioManager _audio;
  final AnimationManager _anims;

  BoardState? _board;
  int _level = 1;
  PlayerProgress _progress = const PlayerProgress();
  AppSettings _settings = const AppSettings();
  bool _loading = true;
  String? _error;
  Timer? _timer;
  Timer? _persistDebounce;
  CellPos? _glowCell;
  bool _showTutorial = false;
  int _tutorialStep = 0;
  bool _awaitingResultDialog = false;
  int _score = 0;
  int _hintsLeft = AppConstants.maxHints;
  int _undosLeft = AppConstants.maxUndos;
  final List<_BoardSnapshot> _undoStack = [];
  BoardFxEvent? _boardFx;
  int _fxId = 0;
  bool _pausedByUser = false;
  bool _lifecyclePaused = false;
  LevelResult? _lastResult;
  List<String> _newlyUnlockedAchievements = const [];
  SavedGameSession? _activeSession;

  /// Elapsed seconds for the active board — listen without full rebuilds.
  final ValueNotifier<int> elapsedSeconds = ValueNotifier(0);

  BoardState? get board => _board;
  int get level => _level;
  PlayerProgress get progress => _progress;
  AppSettings get settings => _settings;
  bool get loading => _loading;
  String? get error => _error;
  CellPos? get glowCell => _glowCell;
  bool get showTutorial => _showTutorial;
  int get tutorialStep => _tutorialStep;
  bool get awaitingResultDialog => _awaitingResultDialog;
  int get score => _score;
  int get hintsLeft => _hintsLeft;
  int get undosLeft => _undosLeft;
  BoardFxEvent? get boardFx => _boardFx;
  int get totalLevels => _catalog.totalLevels;
  AudioManager get audio => _audio;
  AnimationManager get animations => _anims;
  LevelResult? get lastResult => _lastResult;
  List<String> get newlyUnlockedAchievements => _newlyUnlockedAchievements;
  bool get isPaused => _board?.status == GameStatus.paused;
  bool get pausedByUser => _pausedByUser;
  SavedGameSession? get activeSession => _activeSession;
  bool get hasActiveSession => _activeSession != null;

  Difficulty difficultyFor(int level) => _catalog.difficultyFor(level);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_lifecyclePaused) {
        _lifecyclePaused = false;
        if (!_pausedByUser && _board?.status == GameStatus.paused) {
          unawaited(resumeGame(fromLifecycle: true));
        }
      }
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (_board?.status == GameStatus.playing) {
        _lifecyclePaused = true;
        unawaited(pauseGame(fromLifecycle: true));
      } else if (_board?.status == GameStatus.paused) {
        unawaited(flushSession());
      }
    }
  }

  Future<void> bootstrap() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.init();
      await Future.wait([
        _audio.preload(),
        _anims.preload(),
        NotificationService.init(),
        QuickActionsService.init(),
      ]);
      _progress = await _repository.loadProgress();
      _settings = await _repository.loadSettings();
      _activeSession = await _repository.loadSession();
      AppHaptics.enabled = _settings.hapticsEnabled;
      await _syncAudioSettings();
      if (_settings.streakRemindersEnabled) {
        // Titles refreshed with locale once UI is up; schedule with EN fallback.
        unawaited(
          NotificationService.scheduleDailyStreakReminder(
            title: 'Daily Streak',
            body: "Keep your streak going — claim today's check-in!",
          ),
        );
      }
      _loading = false;
      notifyListeners();
      unawaited(_bootstrapGameCenter());
    } catch (e) {
      _loading = false;
      _error = 'load_error';
      notifyListeners();
    }
  }

  Future<void> _bootstrapGameCenter() async {
    final merged = await GameCenterService.instance.bootstrap(
      local: _progress,
    );
    if (merged == null) return;
    _progress = merged;
    await _repository.saveProgress(_progress);
    notifyListeners();
  }

  Future<void> _persistProgress({
    Iterable<String> newlyUnlocked = const [],
  }) async {
    await _repository.saveProgress(_progress);
    unawaited(
      GameCenterService.instance.syncAfterProgressChange(
        progress: _progress,
        newlyUnlocked: newlyUnlocked,
      ),
    );
  }

  Future<void> showGameCenterLeaderboards() =>
      GameCenterService.instance.showLeaderboards();

  Future<void> showGameCenterAchievements() =>
      GameCenterService.instance.showAchievements();

  bool get gameCenterAvailable => GameCenterService.instance.isSupported;

  Future<void> _syncAudioSettings() {
    return _audio.applySettings(
      musicEnabled: _settings.musicEnabled,
      sfxEnabled: _settings.sfxEnabled,
      muted: _settings.muted,
      musicVolume: _settings.musicVolume,
      sfxVolume: _settings.sfxVolume,
    );
  }

  Future<void> enterMenu() => _audio.playMenuMusic();

  Future<void> startLevel(
    int level, {
    String? levelMessage,
    String? tutorialMessage,
  }) async {
    _level = level.clamp(1, _catalog.totalLevels);
    final puzzle = _catalog.puzzleFor(_level);

    final saved = await _repository.loadSession();
    if (saved != null &&
        saved.level == _level &&
        saved.marks.length == puzzle.size &&
        saved.marks.every((r) => r.length == puzzle.size)) {
      _board = BoardState(
        puzzle: puzzle,
        marks: saved.marks,
        hearts: saved.hearts.clamp(0, AppConstants.maxHearts),
        status: GameStatus.playing,
        elapsed: Duration(seconds: saved.elapsedSeconds),
      );
      _score = saved.score;
      _hintsLeft = saved.hintsLeft.clamp(0, AppConstants.maxHints);
      _undosLeft = saved.undosLeft.clamp(0, AppConstants.maxUndos);
      elapsedSeconds.value = saved.elapsedSeconds;
    } else {
      if (saved != null) {
        await _clearActiveSession();
      }
      _board = BoardState.initial(
        puzzle,
        hearts: AppConstants.maxHearts,
      );
      _score = 0;
      _hintsLeft = AppConstants.maxHints;
      _undosLeft = AppConstants.maxUndos;
      elapsedSeconds.value = 0;
    }

    _glowCell = null;
    _showTutorial = _level == 1 && !_progress.hasSeenTutorial;
    _tutorialStep = 0;
    _awaitingResultDialog = false;
    _pausedByUser = false;
    _lifecyclePaused = false;
    _lastResult = null;
    _newlyUnlockedAchievements = const [];
    _undoStack.clear();
    _boardFx = null;
    _progress = _progress.copyWith(lastPlayedLevel: _level);
    unawaited(_repository.saveProgress(_progress));
    _startTimer();
    notifyListeners();

    await _audio.playGameplayMusic();
    unawaited(
      _playLevelIntro(
        levelMessage: levelMessage,
        tutorialMessage: tutorialMessage,
      ),
    );
  }

  Future<void> pauseGame({bool fromLifecycle = false}) async {
    final b = _board;
    if (b == null) return;
    if (b.status != GameStatus.playing && b.status != GameStatus.paused) {
      return;
    }
    if (!fromLifecycle) {
      _pausedByUser = true;
      AppHaptics.selection();
    }
    _timer?.cancel();
    if (b.status == GameStatus.playing) {
      _board = b.copyWith(status: GameStatus.paused);
    }
    await flushSession();
    await _audio.pauseMusic();
    notifyListeners();
  }

  Future<void> resumeGame({bool fromLifecycle = false}) async {
    final b = _board;
    if (b == null || b.status != GameStatus.paused) return;
    if (fromLifecycle && _pausedByUser) return;

    if (!fromLifecycle) {
      _pausedByUser = false;
      AppHaptics.selection();
    }
    _lifecyclePaused = false;
    _board = b.copyWith(status: GameStatus.playing);
    _startTimer();
    await _audio.resumeMusic();
    notifyListeners();
  }

  void _schedulePersist() {
    _persistDebounce?.cancel();
    _persistDebounce = Timer(const Duration(milliseconds: 400), () {
      unawaited(_persistSession());
    });
  }

  Future<void> flushSession() async {
    _persistDebounce?.cancel();
    await _persistSession();
  }

  Future<void> _persistSession() async {
    final b = _board;
    if (b == null) return;
    if (b.status != GameStatus.playing && b.status != GameStatus.paused) {
      return;
    }
    final session = SavedGameSession(
      level: _level,
      marks: _cloneMarks(b.marks),
      hearts: b.hearts,
      score: _score,
      hintsLeft: _hintsLeft,
      undosLeft: _undosLeft,
      elapsedSeconds: b.elapsed.inSeconds,
    );
    _activeSession = session;
    await _repository.saveSession(session);
  }

  Future<void> _clearActiveSession() async {
    _activeSession = null;
    await _repository.clearSession();
  }

  Future<void> _playLevelIntro({
    String? levelMessage,
    String? tutorialMessage,
  }) async {
    await _anims.play(
      GameAnimEvent.levelStart,
      preset: MotionPreset.bounce,
      size: 168,
      duration: const Duration(milliseconds: 1600),
      message: levelMessage,
    );

    if (_showTutorial && _board?.status == GameStatus.playing) {
      await _anims.play(
        GameAnimEvent.onboarding,
        preset: MotionPreset.fadeScale,
        size: 176,
        duration: const Duration(milliseconds: 2000),
        message: tutorialMessage,
      );
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final b = _board;
      if (b == null || b.status != GameStatus.playing) return;
      final next = b.elapsed + const Duration(seconds: 1);
      _board = b.copyWith(elapsed: next);
      elapsedSeconds.value = next.inSeconds;
    });
  }

  Future<void> onTileTap(int row, int col) async {
    final b = _board;
    if (b == null || b.status != GameStatus.playing) return;

    final current = b.marks[row][col];
    if (current == CellMark.cat) {
      if (b.puzzle.prefilled.any((p) => p.row == row && p.col == col)) {
        return;
      }
      _pushUndo(b);
      final next = _cloneMarks(b.marks);
      next[row][col] = CellMark.empty;
      _board = b.copyWith(marks: next, clearMistake: true);
      AppHaptics.selection();
      unawaited(_audio.tap());
      notifyListeners();
      _schedulePersist();
      return;
    }

    _pushUndo(b);
    final next = _cloneMarks(b.marks);
    final placingMark = current != CellMark.blocked;
    next[row][col] =
        current == CellMark.blocked ? CellMark.empty : CellMark.blocked;
    _board = b.copyWith(marks: next, clearMistake: true);
    AppHaptics.selection();
    unawaited(placingMark ? _audio.mark() : _audio.tap());
    notifyListeners();
    _schedulePersist();
  }

  Future<void> onTileDoubleTap(int row, int col) async {
    final b = _board;
    if (b == null || b.status != GameStatus.playing) return;

    final current = b.marks[row][col];
    if (current == CellMark.cat) {
      await onTileTap(row, col);
      return;
    }

    final pos = CellPos(row, col);
    final live = PuzzleRules.liveConflict(b, pos);
    final ruleIdx = PuzzleRules.ruleIndexForMessage(live);

    if (!b.puzzle.isSolutionCat(row, col)) {
      final hearts = b.hearts - 1;
      final next = _cloneMarks(b.marks);
      next[row][col] = CellMark.empty;

      _emitFx(BoardFxEvent(
        id: ++_fxId,
        cell: pos,
        kind: BoardFxKind.mistake,
      ));

      if (hearts <= 0) {
        _board = b.copyWith(
          marks: next,
          hearts: 0,
          status: GameStatus.lost,
          highlightedRule: ruleIdx,
          lastMistake: pos,
        );
        _timer?.cancel();
        AppHaptics.error();
        unawaited(_audio.error());
        notifyListeners();
        await _onLose();
      } else {
        _board = b.copyWith(
          marks: next,
          hearts: hearts,
          highlightedRule: ruleIdx,
          lastMistake: pos,
        );
        AppHaptics.error();
        unawaited(_audio.error());
        notifyListeners();
        _schedulePersist();
      }
      return;
    }

    _pushUndo(b);
    final next = _cloneMarks(b.marks);
    next[row][col] = CellMark.cat;
    _glowCell = pos;

    final gained = _scoreForPlace(b);
    _score += gained;
    _progress = _progress.copyWith(catsPlaced: _progress.catsPlaced + 1);

    var updated = b.copyWith(
      marks: next,
      clearMistake: true,
      highlightedRule: ruleIdx,
    );

    _board = updated;
    _emitFx(BoardFxEvent(
      id: ++_fxId,
      cell: pos,
      scoreDelta: gained,
      kind: BoardFxKind.place,
    ));
    if (_showTutorial) {
      _advanceTutorial();
    }
    notifyListeners();
    _schedulePersist();

    if (updated.placedCats >= updated.puzzle.catCount) {
      updated = updated.copyWith(status: GameStatus.won);
      _board = updated;
      _timer?.cancel();
      notifyListeners();
      await _onWin(updated);
    } else {
      AppHaptics.success();
      unawaited(_audio.placeCat());
    }

    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (_glowCell == pos) {
        _glowCell = null;
        notifyListeners();
      }
    });
  }

  int _scoreForPlace(BoardState b) {
    final timeBonus = (120 - b.elapsed.inSeconds).clamp(0, 120) * 2;
    final lifeBonus = b.hearts * 40;
    return AppConstants.baseCatScore + timeBonus + lifeBonus;
  }

  void _pushUndo(BoardState b) {
    _undoStack.add(
      _BoardSnapshot(
        marks: _cloneMarks(b.marks),
        hearts: b.hearts,
        score: _score,
      ),
    );
    if (_undoStack.length > 40) {
      _undoStack.removeAt(0);
    }
  }

  void _emitFx(BoardFxEvent event) {
    _boardFx = event;
  }

  Future<void> undo() async {
    final b = _board;
    if (b == null ||
        b.status != GameStatus.playing ||
        _undosLeft <= 0 ||
        _undoStack.isEmpty) {
      return;
    }
    final snap = _undoStack.removeLast();
    _undosLeft--;
    _score = snap.score;
    _board = b.copyWith(
      marks: snap.marks,
      hearts: snap.hearts,
      clearMistake: true,
    );
    _glowCell = null;
    AppHaptics.selection();
    unawaited(_audio.tap());
    notifyListeners();
    _schedulePersist();
  }

  Future<void> useHint() async {
    final b = _board;
    if (b == null || b.status != GameStatus.playing || _hintsLeft <= 0) {
      return;
    }

    CellPos? target;
    for (final cat in b.puzzle.solutionPositions) {
      if (b.markAt(cat.row, cat.col) != CellMark.cat) continue;
      for (var r = 0; r < b.puzzle.size; r++) {
        for (var c = 0; c < b.puzzle.size; c++) {
          if (b.markAt(r, c) != CellMark.empty) continue;
          if (b.puzzle.isSolutionCat(r, c)) continue;
          final sameRow = r == cat.row;
          final sameCol = c == cat.col;
          final sameColor =
              b.puzzle.regions[r][c] == b.puzzle.regions[cat.row][cat.col];
          final touch = (r - cat.row).abs() <= 1 && (c - cat.col).abs() <= 1;
          if (sameRow || sameCol || sameColor || touch) {
            target = CellPos(r, c);
            break;
          }
        }
        if (target != null) break;
      }
      if (target != null) break;
    }

    target ??= () {
      for (var r = 0; r < b.puzzle.size; r++) {
        for (var c = 0; c < b.puzzle.size; c++) {
          if (b.markAt(r, c) == CellMark.empty &&
              !b.puzzle.isSolutionCat(r, c)) {
            return CellPos(r, c);
          }
        }
      }
      return null;
    }();

    if (target == null) {
      for (final pos in b.puzzle.solutionPositions) {
        if (b.markAt(pos.row, pos.col) != CellMark.cat) {
          _hintsLeft--;
          _progress = _progress.copyWith(hintsUsed: _progress.hintsUsed + 1);
          _glowCell = pos;
          _emitFx(BoardFxEvent(
            id: ++_fxId,
            cell: pos,
            kind: BoardFxKind.hint,
          ));
          AppHaptics.selection();
          unawaited(_audio.button());
          notifyListeners();
          Future<void>.delayed(const Duration(milliseconds: 900), () {
            if (_glowCell == pos) {
              _glowCell = null;
              notifyListeners();
            }
          });
          return;
        }
      }
      return;
    }

    _pushUndo(b);
    _hintsLeft--;
    _progress = _progress.copyWith(hintsUsed: _progress.hintsUsed + 1);
    final next = _cloneMarks(b.marks);
    next[target.row][target.col] = CellMark.blocked;
    _board = b.copyWith(marks: next, clearMistake: true);
    _emitFx(BoardFxEvent(
      id: ++_fxId,
      cell: target,
      kind: BoardFxKind.hint,
    ));
    AppHaptics.selection();
    unawaited(_audio.mark());
    notifyListeners();
    _schedulePersist();
  }

  /// Grants a bonus hint from a completed rewarded ad (may exceed maxHints).
  void grantExtraHint({int amount = 1}) {
    if (amount <= 0) return;
    _hintsLeft = (_hintsLeft + amount).clamp(0, AppConstants.maxHints + 5);
    notifyListeners();
    _schedulePersist();
  }

  /// Grants a bonus undo from a completed rewarded ad (may exceed maxUndos).
  void grantExtraUndo({int amount = 1}) {
    if (amount <= 0) return;
    _undosLeft = (_undosLeft + amount).clamp(0, AppConstants.maxUndos + 5);
    notifyListeners();
    _schedulePersist();
  }

  Future<void> _onLose() async {
    await _clearActiveSession();
    unawaited(_audio.playLoseTheme());
    final seconds = _board?.elapsed.inSeconds ?? 0;
    _progress = _progress.copyWith(
      totalLosses: _progress.totalLosses + 1,
      totalPlaySeconds: _progress.totalPlaySeconds + seconds,
    );
    await _persistProgress();
    _awaitingResultDialog = true;
    notifyListeners();
  }

  Future<void> _onWin(BoardState won) async {
    AppHaptics.success();
    unawaited(_audio.playWinTheme());
    await _clearActiveSession();

    final seconds = won.elapsed.inSeconds;
    final perfect = won.hearts == AppConstants.maxHearts;
    final completed = Set<int>.from(_progress.completedLevels)..add(_level);
    final best = Map<int, int>.from(_progress.bestTimes);
    final prevTime = best[_level];
    final isNewBestTime = prevTime == null || seconds < prevTime;
    if (isNewBestTime) {
      best[_level] = seconds;
    }
    final scores = Map<int, int>.from(_progress.bestScores);
    final prevScore = scores[_level];
    final isNewBestScore = prevScore == null || _score > prevScore;
    if (isNewBestScore) {
      scores[_level] = _score;
    }
    final unlocked = (_level + 1).clamp(1, _catalog.totalLevels);
    final didUnlock = unlocked > _progress.highestUnlocked;

    _lastResult = LevelResult(
      level: _level,
      score: _score,
      elapsedSeconds: seconds,
      perfect: perfect,
      isNewBestScore: isNewBestScore,
      isNewBestTime: isNewBestTime,
      previousBestScore: prevScore,
      previousBestTime: prevTime,
    );

    _progress = _progress.copyWith(
      completedLevels: completed,
      bestTimes: best,
      bestScores: scores,
      highestUnlocked: didUnlock ? unlocked : _progress.highestUnlocked,
      totalWins: _progress.totalWins + 1,
      perfectClears: perfect ? _progress.perfectClears + 1 : _progress.perfectClears,
      totalPlaySeconds: _progress.totalPlaySeconds + seconds,
      hasSeenTutorial: true,
      lastPlayedLevel: didUnlock ? unlocked : _level,
    );

    _newlyUnlockedAchievements = _evaluateAchievements(
      perfect: perfect,
      usedHints: _hintsLeft < AppConstants.maxHints,
    );
    if (_newlyUnlockedAchievements.isNotEmpty) {
      final unlockedSet = Set<String>.from(_progress.achievementsUnlocked)
        ..addAll(_newlyUnlockedAchievements);
      _progress = _progress.copyWith(achievementsUnlocked: unlockedSet);
    }

    await _persistProgress(newlyUnlocked: _newlyUnlockedAchievements);
    AppHaptics.win();

    if (didUnlock) {
      unawaited(_audio.unlock());
    }

    if (_newlyUnlockedAchievements.isNotEmpty) {
      unawaited(
        _anims.play(
          GameAnimEvent.achievement,
          preset: MotionPreset.bounce,
          size: 180,
          duration: const Duration(milliseconds: 1400),
        ),
      );
    }

    unawaited(
      ReviewService.maybeRequest(
        progress: _progress,
        settings: _settings,
        perfect: perfect,
        saveSettings: updateSettings,
      ),
    );

    _awaitingResultDialog = true;
    notifyListeners();
  }

  List<String> _evaluateAchievements({
    required bool perfect,
    required bool usedHints,
  }) {
    final fresh = <String>[];
    void tryUnlock(String id) {
      if (!_progress.hasAchievement(id) && !fresh.contains(id)) {
        fresh.add(id);
      }
    }

    if (_progress.totalWins >= 1) {
      tryUnlock(AchievementCatalog.firstWin);
    }
    if (perfect || _progress.perfectClears >= 1) {
      tryUnlock(AchievementCatalog.perfectClear);
    }
    if (_progress.completedLevels.length >= 10) {
      tryUnlock(AchievementCatalog.levels10);
    }
    if (_progress.completedLevels.length >= 25) {
      tryUnlock(AchievementCatalog.levels25);
    }
    if (!usedHints) {
      tryUnlock(AchievementCatalog.noHintsWin);
    }
    if (_progress.currentStreak >= 3) {
      tryUnlock(AchievementCatalog.streak3);
    }
    if (_progress.currentStreak >= 7) {
      tryUnlock(AchievementCatalog.streak7);
    }
    return fresh;
  }

  void acknowledgeResultDialog() {
    _awaitingResultDialog = false;
  }

  void clearNewAchievements() {
    _newlyUnlockedAchievements = const [];
  }

  void _advanceTutorial() {
    _tutorialStep++;
    if (_tutorialStep >= 3) {
      _showTutorial = false;
      _progress = _progress.copyWith(hasSeenTutorial: true);
      unawaited(_repository.saveProgress(_progress));
    }
  }

  void dismissTutorial() {
    _showTutorial = false;
    _progress = _progress.copyWith(hasSeenTutorial: true);
    unawaited(_repository.saveProgress(_progress));
    notifyListeners();
  }

  Future<void> completeBeginnerTutorial() async {
    _showTutorial = false;
    _progress = _progress.copyWith(hasSeenTutorial: true);
    await _repository.saveProgress(_progress);
    notifyListeners();
  }

  bool get hasCheckedInToday {
    final last = StreakCalendar.tryParse(_progress.lastCheckInDate);
    if (last == null) return false;
    return StreakCalendar.isSameDay(last, DateTime.now());
  }

  Future<bool> claimDailyCheckIn({DateTime? now}) async {
    final today = StreakCalendar.dateOnly(now ?? DateTime.now());
    final todayKey = StreakCalendar.encode(today);
    final last = StreakCalendar.tryParse(_progress.lastCheckInDate);

    if (last != null && StreakCalendar.isSameDay(last, today)) {
      return false;
    }

    var streak = 1;
    if (last != null && StreakCalendar.isYesterday(last, today)) {
      streak = _progress.currentStreak + 1;
    }

    final best = streak > _progress.bestStreak ? streak : _progress.bestStreak;
    final dates = Set<String>.from(_progress.checkInDates)..add(todayKey);

    _progress = _progress.copyWith(
      currentStreak: streak,
      bestStreak: best,
      lastCheckInDate: todayKey,
      checkInDates: dates,
    );

    final streakUnlocks = <String>[];
    if (streak >= 3 && !_progress.hasAchievement(AchievementCatalog.streak3)) {
      streakUnlocks.add(AchievementCatalog.streak3);
    }
    if (streak >= 7 && !_progress.hasAchievement(AchievementCatalog.streak7)) {
      streakUnlocks.add(AchievementCatalog.streak7);
    }
    if (streakUnlocks.isNotEmpty) {
      final set = Set<String>.from(_progress.achievementsUnlocked)
        ..addAll(streakUnlocks);
      _progress = _progress.copyWith(achievementsUnlocked: set);
      _newlyUnlockedAchievements = streakUnlocks;
      AppHaptics.medium();
    }

    await _persistProgress(newlyUnlocked: streakUnlocks);
    notifyListeners();
    return true;
  }

  Future<void> restartLevel() async {
    _pausedByUser = false;
    _lifecyclePaused = false;
    _awaitingResultDialog = false;
    _lastResult = null;
    await _clearActiveSession();
    await startLevel(_level);
  }

  Future<void> nextLevel() async {
    _pausedByUser = false;
    _lifecyclePaused = false;
    _awaitingResultDialog = false;
    _lastResult = null;
    await _clearActiveSession();
    if (_level < _catalog.totalLevels) {
      await startLevel(_level + 1);
    }
  }

  Future<void> updateSettings(AppSettings settings) async {
    _settings = settings;
    AppHaptics.enabled = settings.hapticsEnabled;
    await _syncAudioSettings();
    await _repository.saveSettings(settings);
    notifyListeners();
  }

  Future<void> setStreakReminders(
    bool enabled, {
    String? title,
    String? body,
    String? channelName,
  }) async {
    await updateSettings(
      _settings.copyWith(streakRemindersEnabled: enabled),
    );
    if (enabled) {
      await NotificationService.scheduleDailyStreakReminder(
        title: title ?? 'Daily Streak',
        body: body ?? "Keep your streak going — claim today's check-in!",
        channelName: channelName ?? 'Streak reminders',
      );
    } else {
      await NotificationService.cancelDailyStreakReminder();
    }
  }

  Future<void> setLocale(
    String localeCode, {
    bool markChosen = false,
  }) async {
    await updateSettings(
      _settings.copyWith(
        localeCode: localeCode,
        hasChosenLanguage: markChosen ? true : _settings.hasChosenLanguage,
      ),
    );
  }

  List<List<CellMark>> _cloneMarks(List<List<CellMark>> src) =>
      src.map((r) => List<CellMark>.from(r)).toList();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _persistDebounce?.cancel();
    elapsedSeconds.dispose();
    super.dispose();
  }
}

class _BoardSnapshot {
  const _BoardSnapshot({
    required this.marks,
    required this.hearts,
    required this.score,
  });

  final List<List<CellMark>> marks;
  final int hearts;
  final int score;
}
