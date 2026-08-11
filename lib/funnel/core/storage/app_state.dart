import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_languages.dart';
import '../../core/l10n/translations.dart';
import '../../domain/models/content.dart';
import '../../domain/models/models.dart';

/// Central app state: balance, streak, stats, fun daily limits, achievements.
class AppState extends ChangeNotifier {
  AppState(this._prefs);

  final SharedPreferences _prefs;
  final _rng = Random();

  // —— Profile ——
  String playerName = 'Player';
  String focusTag = 'q.focus.o0';
  String languageCode = 'en';
  bool languageSelected = false;

  /// `system` | `light` | `dark`
  String themeModeKey = 'system';

  ThemeMode get themeMode => switch (themeModeKey) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  // —— Simulated balance & progress ——
  int balance = 0;
  int streakDays = 0;
  DateTime? lastOpenDate;
  int lifetimeEarned = 0;

  // —— Stats ——
  int convertsAllTime = 0;
  int quizzesCorrect = 0;
  int quizzesPlayed = 0;
  int spinsAllTime = 0;
  int scratchAllTime = 0;
  int convertsThisWeek = 0;
  int convertsThisMonth = 0;
  DateTime? weekAnchor;
  DateTime? monthAnchor;

  // —— Daily fun limits ——
  String? dailyKey; // yyyy-MM-dd local
  int freeWheelSpinsLeft = AppConstants.freeWheelSpinsPerDay;
  bool scratchFirstFreeUsed = false;
  int dailyChallengesDone = 0; // bitmask: 1=convert, 2=quiz, 4=spin/scratch
  bool dailyBonusClaimed = false;

  // —— Goals ——
  int? robuxGoal;

  // —— Favorites ——
  List<String> favoriteIds = List<String>.from(DefaultFavorites.defaultIds);

  // —— Achievements ——
  final Set<String> unlockedAchievements = {};
  bool deviceSynced = false;

  // —— History ——
  List<ConversionRecord> history = [];
  List<ConversionRecord>? _clearedHistoryBackup;

  /// Latest achievement titles unlocked in the last mutation (UI toast).
  List<String> recentlyUnlockedTitles = [];

  int get historyLimit =>
      isPremium ? AppConstants.historyLimitPremium : AppConstants.historyLimitFree;

  int get dailyFreeWheelSpins => isPremium
      ? AppConstants.premiumFreeWheelSpinsPerDay
      : AppConstants.freeWheelSpinsPerDay;

  // —— Onboarding insight ——
  String insightKey = 'bundle_value';

  // —— Onboarding / premium ——
  bool onboardingComplete = false;
  bool paywallComplete = false;
  bool isPremium = false;
  Map<String, String> questionnaireAnswers = {};

  bool get isLoaded => _loaded;
  bool _loaded = false;

  bool get needsOnboarding => !onboardingComplete;

  /// Soft paywall / invite until the user starts a trial or subscribes.
  /// Main app is never available without premium (trial counts as premium).
  bool get needsPaywall => onboardingComplete && !isPremium;

  int get level {
    if (lifetimeEarned <= 0) return 1;
    return (lifetimeEarned ~/ AppConstants.levelStepRbx) + 1;
  }

  int get rbxIntoCurrentLevel => lifetimeEarned % AppConstants.levelStepRbx;

  int get rbxToNextLevel => AppConstants.levelStepRbx - rbxIntoCurrentLevel;

  double get levelProgress => rbxIntoCurrentLevel / AppConstants.levelStepRbx;

  int get achievementsUnlocked => unlockedAchievements.length;

  String? get nextAchievementTitle {
    for (final a in AchievementCatalog.all) {
      if (!unlockedAchievements.contains(a.id)) return a.title;
    }
    return null;
  }

  bool get allDailyDone => dailyChallengesDone == 7;

  Future<void> load() async {
    playerName = _prefs.getString('playerName') ?? 'Player';
    focusTag = _prefs.getString('focusTag') ?? 'q.focus.o0';
    languageCode = AppLanguages.fromCode(_prefs.getString('languageCode')).code;
    languageSelected = _prefs.getBool('languageSelected') ?? false;
    final savedTheme = _prefs.getString('themeModeKey');
    themeModeKey = switch (savedTheme) {
      'light' || 'dark' || 'system' => savedTheme!,
      _ => 'system',
    };
    balance = _prefs.getInt('balance') ?? 180;
    streakDays = _prefs.getInt('streakDays') ?? 0;
    lifetimeEarned = _prefs.getInt('lifetimeEarned') ?? balance;
    convertsAllTime = _prefs.getInt('convertsAllTime') ?? 0;
    quizzesCorrect = _prefs.getInt('quizzesCorrect') ?? 0;
    quizzesPlayed = _prefs.getInt('quizzesPlayed') ?? 0;
    spinsAllTime = _prefs.getInt('spinsAllTime') ?? 0;
    scratchAllTime = _prefs.getInt('scratchAllTime') ?? 0;
    convertsThisWeek = _prefs.getInt('convertsThisWeek') ?? 0;
    convertsThisMonth = _prefs.getInt('convertsThisMonth') ?? 0;
    deviceSynced = _prefs.getBool('deviceSynced') ?? false;
    robuxGoal = _prefs.getInt('robuxGoal');
    insightKey = _prefs.getString('insightKey') ?? 'bundle_value';
    onboardingComplete = _prefs.getBool('onboardingComplete') ?? false;
    paywallComplete = _prefs.getBool('paywallComplete') ?? false;
    isPremium = _prefs.getBool('isPremium') ?? false;

    final answersRaw = _prefs.getString('questionnaireAnswers');
    if (answersRaw != null) {
      try {
        final map = jsonDecode(answersRaw) as Map<String, dynamic>;
        questionnaireAnswers = map.map((k, v) => MapEntry(k, v.toString()));
      } catch (_) {
        questionnaireAnswers = {};
      }
    }

    final lastOpen = _prefs.getString('lastOpenDate');
    if (lastOpen != null) lastOpenDate = DateTime.tryParse(lastOpen);
    final wa = _prefs.getString('weekAnchor');
    if (wa != null) weekAnchor = DateTime.tryParse(wa);
    final ma = _prefs.getString('monthAnchor');
    if (ma != null) monthAnchor = DateTime.tryParse(ma);

    favoriteIds = _prefs.getStringList('favoriteIds') ??
        List<String>.from(DefaultFavorites.defaultIds);
    // Drop unknown ids from older builds; keep order stable.
    favoriteIds = favoriteIds
        .where((id) => DefaultFavorites.byId(id) != null)
        .toList();
    if (favoriteIds.isEmpty) {
      favoriteIds = List<String>.from(DefaultFavorites.defaultIds);
    }

    unlockedAchievements
      ..clear()
      ..addAll(_prefs.getStringList('achievements') ?? const []);

    final histRaw = _prefs.getString('history');
    if (histRaw != null) {
      try {
        final list = jsonDecode(histRaw) as List<dynamic>;
        history = list
            .map((e) => ConversionRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        history = [];
      }
    }

    _rollDailyIfNeeded();
    _updateStreakOnOpen();
    _loaded = true;
    notifyListeners();
    await _persist();
  }

  String _todayKey() {
    final n = DateTime.now();
    return '${n.year.toString().padLeft(4, '0')}-'
        '${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
  }

  void _rollDailyIfNeeded() {
    final today = _todayKey();
    dailyKey = _prefs.getString('dailyKey');
    if (dailyKey != today) {
      dailyKey = today;
      freeWheelSpinsLeft = dailyFreeWheelSpins;
      scratchFirstFreeUsed = false;
      dailyChallengesDone = 0;
      dailyBonusClaimed = false;
    } else {
      freeWheelSpinsLeft =
          _prefs.getInt('freeWheelSpinsLeft') ?? dailyFreeWheelSpins;
      scratchFirstFreeUsed = _prefs.getBool('scratchFirstFreeUsed') ?? false;
      dailyChallengesDone = _prefs.getInt('dailyChallengesDone') ?? 0;
      dailyBonusClaimed = _prefs.getBool('dailyBonusClaimed') ?? false;
    }

    final now = DateTime.now();
    weekAnchor ??= now;
    monthAnchor ??= now;
    if (now.difference(weekAnchor!).inDays >= 7) {
      convertsThisWeek = 0;
      weekAnchor = now;
    }
    if (now.month != monthAnchor!.month || now.year != monthAnchor!.year) {
      convertsThisMonth = 0;
      monthAnchor = now;
    }
  }

  void _updateStreakOnOpen() {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    if (lastOpenDate == null) {
      streakDays = 1;
      lastOpenDate = todayDate;
      return;
    }
    final last = DateTime(lastOpenDate!.year, lastOpenDate!.month, lastOpenDate!.day);
    final diff = todayDate.difference(last).inDays;
    if (diff == 0) return;
    if (diff == 1) {
      streakDays += 1;
    } else {
      streakDays = 1;
    }
    lastOpenDate = todayDate;
    _checkAchievements();
  }

  Future<void> _persist() async {
    await _prefs.setString('playerName', playerName);
    await _prefs.setString('focusTag', focusTag);
    await _prefs.setString('languageCode', languageCode);
    await _prefs.setBool('languageSelected', languageSelected);
    await _prefs.setString('themeModeKey', themeModeKey);
    await _prefs.setInt('balance', balance);
    await _prefs.setInt('streakDays', streakDays);
    await _prefs.setInt('lifetimeEarned', lifetimeEarned);
    await _prefs.setInt('convertsAllTime', convertsAllTime);
    await _prefs.setInt('quizzesCorrect', quizzesCorrect);
    await _prefs.setInt('quizzesPlayed', quizzesPlayed);
    await _prefs.setInt('spinsAllTime', spinsAllTime);
    await _prefs.setInt('scratchAllTime', scratchAllTime);
    await _prefs.setInt('convertsThisWeek', convertsThisWeek);
    await _prefs.setInt('convertsThisMonth', convertsThisMonth);
    await _prefs.setBool('deviceSynced', deviceSynced);
    await _prefs.setString('insightKey', insightKey);
    await _prefs.setBool('onboardingComplete', onboardingComplete);
    await _prefs.setBool('paywallComplete', paywallComplete);
    await _prefs.setBool('isPremium', isPremium);
    await _prefs.setString(
      'questionnaireAnswers',
      jsonEncode(questionnaireAnswers),
    );
    await _prefs.setStringList('favoriteIds', favoriteIds);
    await _prefs.setStringList('achievements', unlockedAchievements.toList());
    if (robuxGoal != null) {
      await _prefs.setInt('robuxGoal', robuxGoal!);
    } else {
      await _prefs.remove('robuxGoal');
    }
    if (lastOpenDate != null) {
      await _prefs.setString('lastOpenDate', lastOpenDate!.toIso8601String());
    }
    if (weekAnchor != null) {
      await _prefs.setString('weekAnchor', weekAnchor!.toIso8601String());
    }
    if (monthAnchor != null) {
      await _prefs.setString('monthAnchor', monthAnchor!.toIso8601String());
    }
    if (dailyKey != null) await _prefs.setString('dailyKey', dailyKey!);
    await _prefs.setInt('freeWheelSpinsLeft', freeWheelSpinsLeft);
    await _prefs.setBool('scratchFirstFreeUsed', scratchFirstFreeUsed);
    await _prefs.setInt('dailyChallengesDone', dailyChallengesDone);
    await _prefs.setBool('dailyBonusClaimed', dailyBonusClaimed);
    await _prefs.setString(
      'history',
      jsonEncode(history.take(100).map((e) => e.toJson()).toList()),
    );
  }

  Future<void> setPlayerName(String name) async {
    playerName = name.trim().isEmpty ? 'Player' : name.trim();
    notifyListeners();
    await _persist();
  }

  Future<void> setRobuxGoal(int? goal) async {
    robuxGoal = goal;
    notifyListeners();
    await _persist();
  }

  Future<void> addBalance(int pts, {bool countLifetime = true}) async {
    if (pts == 0) return;
    balance += pts;
    if (pts > 0 && countLifetime) lifetimeEarned += pts;
    _checkAchievements();
    notifyListeners();
    await _persist();
  }

  Future<bool> spendBalance(int pts) async {
    if (balance < pts) return false;
    balance -= pts;
    notifyListeners();
    await _persist();
    return true;
  }

  Future<void> recordConversion(ConversionRecord record) async {
    history.insert(0, record);
    if (history.length > historyLimit) {
      history = history.take(historyLimit).toList();
    }
    convertsAllTime += 1;
    convertsThisWeek += 1;
    convertsThisMonth += 1;
    await _markChallenge(1);
    _checkAchievements();
    notifyListeners();
    await _persist();
  }

  Future<void> removeHistoryAt(int index) async {
    if (index < 0 || index >= history.length) return;
    history = [...history]..removeAt(index);
    notifyListeners();
    await _persist();
  }

  Future<void> removeHistoryById(String id) async {
    history = history.where((e) => e.id != id).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> clearHistory() async {
    if (history.isEmpty) return;
    _clearedHistoryBackup = List<ConversionRecord>.from(history);
    history = [];
    notifyListeners();
    await _persist();
  }

  Future<bool> undoClearHistory() async {
    final backup = _clearedHistoryBackup;
    if (backup == null || backup.isEmpty) return false;
    history = List<ConversionRecord>.from(backup);
    _clearedHistoryBackup = null;
    notifyListeners();
    await _persist();
    return true;
  }

  Future<void> recordQuizResult({required int correct, required int total}) async {
    quizzesPlayed += 1;
    quizzesCorrect += correct;
    final reward = correct * AppConstants.quizRewardCorrect;
    await addBalance(reward);
    await _markChallenge(2);
    _checkAchievements();
    notifyListeners();
    await _persist();
  }

  /// Returns prize points (may be 0). Charges free spin or PTS cost.
  Future<int?> spinWheel({int? segmentIndex}) async {
    _rollDailyIfNeeded();
    if (freeWheelSpinsLeft > 0) {
      freeWheelSpinsLeft -= 1;
    } else {
      final ok = await spendBalance(AppConstants.wheelSpinCostPts);
      if (!ok) return null;
    }
    final idx = segmentIndex ?? _rng.nextInt(WheelPrizes.segments.length);
    final seg = WheelPrizes.segments[idx % WheelPrizes.segments.length];
    spinsAllTime += 1;
    if (seg.$2 > 0) await addBalance(seg.$2);
    await _markChallenge(4);
    _checkAchievements();
    notifyListeners();
    await _persist();
    return seg.$2;
  }

  int peekWheelSegmentIndex() => _rng.nextInt(WheelPrizes.segments.length);

  Future<int?> newScratchCard() async {
    _rollDailyIfNeeded();
    if (!scratchFirstFreeUsed) {
      scratchFirstFreeUsed = true;
    } else {
      final ok = await spendBalance(AppConstants.scratchExtraCostPts);
      if (!ok) return null;
    }
    final prize = _weightedScratch();
    scratchAllTime += 1;
    await addBalance(prize);
    await _markChallenge(4);
    notifyListeners();
    await _persist();
    return prize;
  }

  int _weightedScratch() {
    final total = ScratchPrizes.table.fold<int>(0, (s, e) => s + e.$2);
    var roll = _rng.nextInt(total);
    for (final e in ScratchPrizes.table) {
      if (roll < e.$2) return e.$1;
      roll -= e.$2;
    }
    return ScratchPrizes.table.first.$1;
  }

  Future<void> _markChallenge(int bit) async {
    if ((dailyChallengesDone & bit) != 0) return;
    dailyChallengesDone |= bit;
    await addBalance(AppConstants.dailyChallengeReward);
    if (allDailyDone && !dailyBonusClaimed) {
      dailyBonusClaimed = true;
      await addBalance(AppConstants.dailyChallengeBonus);
      unlockedAchievements.add('daily_champion');
    }
  }

  Future<void> synchronizeDevice() async {
    deviceSynced = true;
    unlockedAchievements.add('synced_device');
    notifyListeners();
    await _persist();
  }

  void _checkAchievements() {
    final before = Set<String>.from(unlockedAchievements);
    if (lifetimeEarned >= 5000 || balance >= 5000) {
      unlockedAchievements.add('points_master');
    }
    if (quizzesCorrect >= 30) unlockedAchievements.add('trivia_ninja');
    if (spinsAllTime >= 5) unlockedAchievements.add('wheel_veteran');
    if (streakDays >= 7) unlockedAchievements.add('streak_7');
    if (history.length >= 10) unlockedAchievements.add('history_buff');
    if (deviceSynced) unlockedAchievements.add('synced_device');

    final newly = unlockedAchievements.difference(before);
    if (newly.isEmpty) return;
    recentlyUnlockedTitles = newly
        .map((id) {
          for (final a in AchievementCatalog.all) {
            if (a.id == id) return a.title;
          }
          return id;
        })
        .toList();
  }

  List<String> consumeRecentAchievements() {
    final out = List<String>.from(recentlyUnlockedTitles);
    recentlyUnlockedTitles = [];
    return out;
  }

  Future<void> toggleFavorite(String id) async {
    if (favoriteIds.contains(id)) {
      favoriteIds = [...favoriteIds]..remove(id);
    } else {
      favoriteIds = [...favoriteIds, id];
    }
    notifyListeners();
    await _persist();
  }

  String insightCopy() {
    return switch (insightKey) {
      'bundle_value' =>
        'You care about bundle value — use Budget Planner for a Robux goal, then Bundle Compare to rank tiers.',
      'rates' =>
        'Compare calculator results over time. Rates here are illustrative, not live market data.',
      _ =>
        'You care about bundle value — use Budget Planner for a Robux goal, then Bundle Compare to rank tiers.',
    };
  }

  String localizeKey(String key) => AppTranslations.resolve(languageCode, key);

  String get focusLabel {
    if (focusTag.startsWith('q.')) return localizeKey(focusTag);
    return focusTag;
  }

  Future<void> setLanguage(String code) async {
    languageCode = AppLanguages.fromCode(code).code;
    languageSelected = true;
    notifyListeners();
    await _persist();
  }

  Future<void> setThemeModeKey(String key) async {
    themeModeKey = switch (key) {
      'light' || 'dark' || 'system' => key,
      _ => 'system',
    };
    notifyListeners();
    await _persist();
  }

  Future<void> saveQuestionnaireAnswers(Map<String, String> answers) async {
    questionnaireAnswers = Map<String, String>.from(answers);
    final focus = answers['focus'];
    if (focus != null && focus.isNotEmpty) focusTag = focus;
    final name = answers['display_name'];
    if (name != null && name.trim().isNotEmpty) {
      if (name.startsWith('q.name.')) {
        playerName = localizeKey(name);
      } else {
        playerName = name.trim();
      }
    }
    notifyListeners();
    await _persist();
  }

  Future<void> completeOnboarding() async {
    onboardingComplete = true;
    notifyListeners();
    await _persist();
  }

  Future<void> completePaywall({bool purchased = false}) async {
    paywallComplete = true;
    if (purchased) {
      await setPremium(true);
      return;
    }
    notifyListeners();
    await _persist();
  }

  /// Soft refresh for pull-to-refresh UX (local-first app).
  Future<void> softRefresh() async {
    _rollDailyIfNeeded();
    notifyListeners();
  }

  Future<void> setPremium(bool value) async {
    final wasPremium = isPremium;
    isPremium = value;
    if (value) paywallComplete = true;
    // When upgrading mid-day, grant the premium free-spin allotment once.
    if (value && !wasPremium && freeWheelSpinsLeft < dailyFreeWheelSpins) {
      freeWheelSpinsLeft = dailyFreeWheelSpins;
    }
    notifyListeners();
    await _persist();
  }
}
