import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/models/game_models.dart';

/// Persisted player progress (local SharedPreferences).
class PlayerProgress {
  const PlayerProgress({
    this.highestUnlocked = 1,
    this.completedLevels = const {},
    this.bestTimes = const {},
    this.bestScores = const {},
    this.totalWins = 0,
    this.totalLosses = 0,
    this.perfectClears = 0,
    this.totalPlaySeconds = 0,
    this.hintsUsed = 0,
    this.catsPlaced = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.lastCheckInDate,
    this.checkInDates = const {},
    this.hasSeenTutorial = false,
    this.lastPlayedLevel = 1,
    this.achievementsUnlocked = const {},
  });

  final int highestUnlocked;
  final Set<int> completedLevels;
  final Map<int, int> bestTimes; // level -> seconds
  final Map<int, int> bestScores; // level -> high score
  final int totalWins;
  final int totalLosses;
  final int perfectClears;
  final int totalPlaySeconds;
  final int hintsUsed;
  final int catsPlaced;
  /// Consecutive daily check-ins.
  final int currentStreak;
  final int bestStreak;
  /// ISO date `yyyy-MM-dd` of the last daily check-in.
  final String? lastCheckInDate;
  /// All check-in dates (`yyyy-MM-dd`) — used for the weekly tracker.
  final Set<String> checkInDates;
  final bool hasSeenTutorial;
  final int lastPlayedLevel;
  final Set<String> achievementsUnlocked;

  bool isUnlocked(int level) => level <= highestUnlocked;
  bool isCompleted(int level) => completedLevels.contains(level);
  bool hasAchievement(String id) => achievementsUnlocked.contains(id);

  PlayerProgress copyWith({
    int? highestUnlocked,
    Set<int>? completedLevels,
    Map<int, int>? bestTimes,
    Map<int, int>? bestScores,
    int? totalWins,
    int? totalLosses,
    int? perfectClears,
    int? totalPlaySeconds,
    int? hintsUsed,
    int? catsPlaced,
    int? currentStreak,
    int? bestStreak,
    String? lastCheckInDate,
    Set<String>? checkInDates,
    bool? hasSeenTutorial,
    int? lastPlayedLevel,
    Set<String>? achievementsUnlocked,
    bool clearLastCheckIn = false,
  }) {
    return PlayerProgress(
      highestUnlocked: highestUnlocked ?? this.highestUnlocked,
      completedLevels: completedLevels ?? this.completedLevels,
      bestTimes: bestTimes ?? this.bestTimes,
      bestScores: bestScores ?? this.bestScores,
      totalWins: totalWins ?? this.totalWins,
      totalLosses: totalLosses ?? this.totalLosses,
      perfectClears: perfectClears ?? this.perfectClears,
      totalPlaySeconds: totalPlaySeconds ?? this.totalPlaySeconds,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      catsPlaced: catsPlaced ?? this.catsPlaced,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastCheckInDate:
          clearLastCheckIn ? null : (lastCheckInDate ?? this.lastCheckInDate),
      checkInDates: checkInDates ?? this.checkInDates,
      hasSeenTutorial: hasSeenTutorial ?? this.hasSeenTutorial,
      lastPlayedLevel: lastPlayedLevel ?? this.lastPlayedLevel,
      achievementsUnlocked:
          achievementsUnlocked ?? this.achievementsUnlocked,
    );
  }

  Map<String, dynamic> toJson() => {
        'highestUnlocked': highestUnlocked,
        'completedLevels': completedLevels.toList(),
        'bestTimes': bestTimes.map((k, v) => MapEntry(k.toString(), v)),
        'bestScores': bestScores.map((k, v) => MapEntry(k.toString(), v)),
        'totalWins': totalWins,
        'totalLosses': totalLosses,
        'perfectClears': perfectClears,
        'totalPlaySeconds': totalPlaySeconds,
        'hintsUsed': hintsUsed,
        'catsPlaced': catsPlaced,
        'currentStreak': currentStreak,
        'bestStreak': bestStreak,
        'lastCheckInDate': lastCheckInDate,
        'checkInDates': checkInDates.toList(),
        'hasSeenTutorial': hasSeenTutorial,
        'lastPlayedLevel': lastPlayedLevel,
        'achievementsUnlocked': achievementsUnlocked.toList(),
      };

  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    final completed = (json['completedLevels'] as List<dynamic>? ?? [])
        .map((e) => (e as num).toInt())
        .toSet();
    final times = _intMap(json['bestTimes']);
    final scores = _intMap(json['bestScores']);
    final checkIns = (json['checkInDates'] as List<dynamic>? ?? [])
        .map((e) => '$e')
        .toSet();
    final achievements = (json['achievementsUnlocked'] as List<dynamic>? ?? [])
        .map((e) => '$e')
        .toSet();
    final current = (json['currentStreak'] as num?)?.toInt() ?? 0;
    return PlayerProgress(
      highestUnlocked: (json['highestUnlocked'] as num?)?.toInt() ?? 1,
      completedLevels: completed,
      bestTimes: times,
      bestScores: scores,
      totalWins: (json['totalWins'] as num?)?.toInt() ?? 0,
      totalLosses: (json['totalLosses'] as num?)?.toInt() ?? 0,
      perfectClears: (json['perfectClears'] as num?)?.toInt() ?? 0,
      totalPlaySeconds: (json['totalPlaySeconds'] as num?)?.toInt() ?? 0,
      hintsUsed: (json['hintsUsed'] as num?)?.toInt() ?? 0,
      catsPlaced: (json['catsPlaced'] as num?)?.toInt() ?? 0,
      currentStreak: current,
      bestStreak: (json['bestStreak'] as num?)?.toInt() ?? current,
      lastCheckInDate: json['lastCheckInDate'] as String?,
      checkInDates: checkIns,
      hasSeenTutorial: json['hasSeenTutorial'] as bool? ?? false,
      lastPlayedLevel: (json['lastPlayedLevel'] as num?)?.toInt() ?? 1,
      achievementsUnlocked: achievements,
    );
  }

  static Map<int, int> _intMap(dynamic raw) {
    final map = raw as Map<String, dynamic>? ?? {};
    return map.map(
      (k, v) => MapEntry(int.parse(k), (v as num).toInt()),
    );
  }
}

class AppSettings {
  const AppSettings({
    this.hapticsEnabled = true,
    this.highlightRules = true,
    this.confirmExit = true,
    this.musicEnabled = true,
    this.sfxEnabled = true,
    this.muted = false,
    this.musicVolume = 0.45,
    this.sfxVolume = 0.75,
    this.localeCode = 'en',
    this.hasChosenLanguage = false,
    this.streakRemindersEnabled = false,
    this.reviewPromptCount = 0,
  });

  final bool hapticsEnabled;
  final bool highlightRules;
  final bool confirmExit;
  final bool musicEnabled;
  final bool sfxEnabled;
  final bool muted;
  final double musicVolume;
  final double sfxVolume;
  /// Stored locale key from [AppLocales] (e.g. `en`, `pt_BR`, `ar`).
  final String localeCode;
  /// True after the user confirms a language in onboarding (or Settings).
  final bool hasChosenLanguage;
  /// Opt-in daily streak reminder (~19:00 local).
  final bool streakRemindersEnabled;
  /// How many times we've prompted for an App Store review.
  final int reviewPromptCount;

  AppSettings copyWith({
    bool? hapticsEnabled,
    bool? highlightRules,
    bool? confirmExit,
    bool? musicEnabled,
    bool? sfxEnabled,
    bool? muted,
    double? musicVolume,
    double? sfxVolume,
    String? localeCode,
    bool? hasChosenLanguage,
    bool? streakRemindersEnabled,
    int? reviewPromptCount,
  }) {
    return AppSettings(
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      highlightRules: highlightRules ?? this.highlightRules,
      confirmExit: confirmExit ?? this.confirmExit,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      muted: muted ?? this.muted,
      musicVolume: musicVolume ?? this.musicVolume,
      sfxVolume: sfxVolume ?? this.sfxVolume,
      localeCode: localeCode ?? this.localeCode,
      hasChosenLanguage: hasChosenLanguage ?? this.hasChosenLanguage,
      streakRemindersEnabled:
          streakRemindersEnabled ?? this.streakRemindersEnabled,
      reviewPromptCount: reviewPromptCount ?? this.reviewPromptCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'hapticsEnabled': hapticsEnabled,
        'highlightRules': highlightRules,
        'confirmExit': confirmExit,
        'musicEnabled': musicEnabled,
        'sfxEnabled': sfxEnabled,
        'muted': muted,
        'musicVolume': musicVolume,
        'sfxVolume': sfxVolume,
        'localeCode': localeCode,
        'hasChosenLanguage': hasChosenLanguage,
        'streakRemindersEnabled': streakRemindersEnabled,
        'reviewPromptCount': reviewPromptCount,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      highlightRules: json['highlightRules'] as bool? ?? true,
      confirmExit: json['confirmExit'] as bool? ?? true,
      musicEnabled: json['musicEnabled'] as bool? ?? true,
      sfxEnabled: json['sfxEnabled'] as bool? ?? true,
      muted: json['muted'] as bool? ?? false,
      musicVolume: (json['musicVolume'] as num?)?.toDouble() ?? 0.45,
      sfxVolume: (json['sfxVolume'] as num?)?.toDouble() ?? 0.75,
      localeCode: json['localeCode'] as String? ?? 'en',
      hasChosenLanguage: json['hasChosenLanguage'] as bool? ?? false,
      streakRemindersEnabled: json['streakRemindersEnabled'] as bool? ?? false,
      reviewPromptCount: (json['reviewPromptCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// In-progress level snapshot so a mid-game exit can resume.
class SavedGameSession {
  const SavedGameSession({
    required this.level,
    required this.marks,
    required this.hearts,
    required this.score,
    required this.hintsLeft,
    required this.undosLeft,
    required this.elapsedSeconds,
  });

  final int level;
  final List<List<CellMark>> marks;
  final int hearts;
  final int score;
  final int hintsLeft;
  final int undosLeft;
  final int elapsedSeconds;

  Map<String, dynamic> toJson() => {
        'level': level,
        'marks': marks
            .map((row) => row.map((m) => m.index).toList())
            .toList(),
        'hearts': hearts,
        'score': score,
        'hintsLeft': hintsLeft,
        'undosLeft': undosLeft,
        'elapsedSeconds': elapsedSeconds,
      };

  factory SavedGameSession.fromJson(Map<String, dynamic> json) {
    final rawMarks = json['marks'] as List<dynamic>? ?? [];
    final marks = rawMarks.map((row) {
      return (row as List<dynamic>)
          .map((v) => CellMark.values[(v as num).toInt().clamp(0, 2)])
          .toList();
    }).toList();
    return SavedGameSession(
      level: (json['level'] as num).toInt(),
      marks: marks,
      hearts: (json['hearts'] as num?)?.toInt() ?? AppConstants.maxHearts,
      score: (json['score'] as num?)?.toInt() ?? 0,
      hintsLeft: (json['hintsLeft'] as num?)?.toInt() ?? AppConstants.maxHints,
      undosLeft: (json['undosLeft'] as num?)?.toInt() ?? AppConstants.maxUndos,
      elapsedSeconds: (json['elapsedSeconds'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Local storage via [SharedPreferences] — progress, settings, active session.
class ProgressRepository {
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<PlayerProgress> loadProgress() async {
    final prefs = await _ensurePrefs();
    final raw = prefs.getString(AppConstants.prefsKey);
    if (raw == null) return const PlayerProgress();
    try {
      final progress = PlayerProgress.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      return progress.copyWith(
        checkInDates: _pruneCheckIns(progress.checkInDates),
      );
    } catch (e, st) {
      debugPrint('loadProgress failed: $e\n$st');
      return const PlayerProgress();
    }
  }

  Future<void> saveProgress(PlayerProgress progress) async {
    final prefs = await _ensurePrefs();
    final pruned = progress.copyWith(
      checkInDates: _pruneCheckIns(progress.checkInDates),
    );
    final ok = await prefs.setString(
      AppConstants.prefsKey,
      jsonEncode(pruned.toJson()),
    );
    if (!ok) {
      debugPrint('saveProgress: SharedPreferences.setString returned false');
    }
  }

  Future<AppSettings> loadSettings() async {
    final prefs = await _ensurePrefs();
    final raw = prefs.getString(AppConstants.settingsKey);
    if (raw == null) return const AppSettings();
    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e, st) {
      debugPrint('loadSettings failed: $e\n$st');
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _ensurePrefs();
    final ok = await prefs.setString(
      AppConstants.settingsKey,
      jsonEncode(settings.toJson()),
    );
    if (!ok) {
      debugPrint('saveSettings: SharedPreferences.setString returned false');
    }
  }

  Future<SavedGameSession?> loadSession() async {
    final prefs = await _ensurePrefs();
    final raw = prefs.getString(AppConstants.sessionKey);
    if (raw == null) return null;
    try {
      return SavedGameSession.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (e, st) {
      debugPrint('loadSession failed: $e\n$st');
      await clearSession();
      return null;
    }
  }

  Future<void> saveSession(SavedGameSession session) async {
    final prefs = await _ensurePrefs();
    await prefs.setString(
      AppConstants.sessionKey,
      jsonEncode(session.toJson()),
    );
  }

  Future<void> clearSession() async {
    final prefs = await _ensurePrefs();
    await prefs.remove(AppConstants.sessionKey);
  }

  /// Keep roughly the last year of check-ins to bound storage growth.
  static Set<String> _pruneCheckIns(Set<String> dates) {
    if (dates.length <= 400) return dates;
    final sorted = dates.toList()..sort();
    return sorted.sublist(sorted.length - 400).toSet();
  }
}
