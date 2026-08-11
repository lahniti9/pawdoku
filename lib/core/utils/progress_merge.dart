import '../../data/repositories/progress_repository.dart';

/// Merges two progress snapshots for iCloud / Game Center restore.
/// Prefer higher progress, better scores/times, and union of unlocks.
PlayerProgress mergePlayerProgress(PlayerProgress a, PlayerProgress b) {
  final completed = {...a.completedLevels, ...b.completedLevels};
  final achievements = {...a.achievementsUnlocked, ...b.achievementsUnlocked};
  final checkIns = {...a.checkInDates, ...b.checkInDates};

  final bestTimes = <int, int>{...a.bestTimes};
  for (final e in b.bestTimes.entries) {
    final prev = bestTimes[e.key];
    if (prev == null || e.value < prev) bestTimes[e.key] = e.value;
  }

  final bestScores = <int, int>{...a.bestScores};
  for (final e in b.bestScores.entries) {
    final prev = bestScores[e.key];
    if (prev == null || e.value > prev) bestScores[e.key] = e.value;
  }

  final aLast = a.lastCheckInDate;
  final bLast = b.lastCheckInDate;
  final newerCheckIn = () {
    if (aLast == null) return bLast;
    if (bLast == null) return aLast;
    return aLast.compareTo(bLast) >= 0 ? aLast : bLast;
  }();

  // When check-in dates disagree, keep streak from the device with the
  // newer check-in; otherwise take the higher streak.
  final useAForStreak = aLast != null &&
      (bLast == null || aLast.compareTo(bLast) >= 0);
  final currentStreak =
      useAForStreak ? a.currentStreak : b.currentStreak;

  return PlayerProgress(
    highestUnlocked: a.highestUnlocked > b.highestUnlocked
        ? a.highestUnlocked
        : b.highestUnlocked,
    completedLevels: completed,
    bestTimes: bestTimes,
    bestScores: bestScores,
    totalWins: a.totalWins > b.totalWins ? a.totalWins : b.totalWins,
    totalLosses: a.totalLosses > b.totalLosses ? a.totalLosses : b.totalLosses,
    perfectClears: a.perfectClears > b.perfectClears
        ? a.perfectClears
        : b.perfectClears,
    totalPlaySeconds: a.totalPlaySeconds > b.totalPlaySeconds
        ? a.totalPlaySeconds
        : b.totalPlaySeconds,
    hintsUsed: a.hintsUsed > b.hintsUsed ? a.hintsUsed : b.hintsUsed,
    catsPlaced: a.catsPlaced > b.catsPlaced ? a.catsPlaced : b.catsPlaced,
    currentStreak: currentStreak,
    bestStreak: a.bestStreak > b.bestStreak ? a.bestStreak : b.bestStreak,
    lastCheckInDate: newerCheckIn,
    checkInDates: checkIns,
    hasSeenTutorial: a.hasSeenTutorial || b.hasSeenTutorial,
    lastPlayedLevel: a.lastPlayedLevel >= b.lastPlayedLevel
        ? a.lastPlayedLevel
        : b.lastPlayedLevel,
    achievementsUnlocked: achievements,
  );
}

bool progressLooksEqual(PlayerProgress a, PlayerProgress b) {
  return a.highestUnlocked == b.highestUnlocked &&
      a.totalWins == b.totalWins &&
      a.totalLosses == b.totalLosses &&
      a.perfectClears == b.perfectClears &&
      a.totalPlaySeconds == b.totalPlaySeconds &&
      a.currentStreak == b.currentStreak &&
      a.bestStreak == b.bestStreak &&
      a.lastCheckInDate == b.lastCheckInDate &&
      a.hasSeenTutorial == b.hasSeenTutorial &&
      a.lastPlayedLevel == b.lastPlayedLevel &&
      setEquals(a.completedLevels, b.completedLevels) &&
      setEquals(a.achievementsUnlocked, b.achievementsUnlocked) &&
      mapEquals(a.bestScores, b.bestScores) &&
      mapEquals(a.bestTimes, b.bestTimes);
}

bool setEquals<T>(Set<T> a, Set<T> b) {
  if (a.length != b.length) return false;
  for (final v in a) {
    if (!b.contains(v)) return false;
  }
  return true;
}

bool mapEquals(Map<int, int> a, Map<int, int> b) {
  if (a.length != b.length) return false;
  for (final e in a.entries) {
    if (b[e.key] != e.value) return false;
  }
  return true;
}
