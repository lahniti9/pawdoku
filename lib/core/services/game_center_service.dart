import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:games_services/games_services.dart';

import '../../data/repositories/progress_repository.dart';
import '../utils/progress_merge.dart';
import 'game_center_ids.dart';

/// Game Center (iOS) / Play Games (Android) — achievements, leaderboards,
/// and cloud game saves. All calls are best-effort and never block play.
class GameCenterService {
  GameCenterService._();
  static final GameCenterService instance = GameCenterService._();

  bool _signedIn = false;
  bool _bootstrapped = false;
  Timer? _saveDebounce;
  PlayerProgress? _pendingSave;

  bool get isSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android;
  }

  bool get isSignedIn => _signedIn;

  /// Sign in, pull cloud progress, unlock existing achievements, push scores.
  Future<PlayerProgress?> bootstrap({
    required PlayerProgress local,
  }) async {
    if (!isSupported || _bootstrapped) return null;
    _bootstrapped = true;

    try {
      await GameAuth.signIn();
      _signedIn = await GameAuth.isSignedIn;
    } catch (e) {
      // Simulator / unsigned builds often fail auth — expected, keep quiet.
      debugPrint('Game Center sign-in skipped: $e');
      _signedIn = false;
      return null;
    }

    if (!_signedIn) return null;

    PlayerProgress merged = local;
    try {
      final cloud = await _loadCloudProgress();
      if (cloud != null) {
        merged = mergePlayerProgress(local, cloud);
      }
    } catch (e, st) {
      debugPrint('Game Center load save failed: $e\n$st');
    }

    unawaited(_pushUnlockedAchievements(merged.achievementsUnlocked));
    unawaited(submitLeaderboards(merged));
    unawaited(saveProgress(merged));

    if (progressLooksEqual(merged, local)) return null;
    return merged;
  }

  Future<void> unlockAchievements(Iterable<String> localIds) async {
    if (!_signedIn || !isSupported) return;
    for (final id in localIds) {
      final gcId = GameCenterIds.achievementIdFor(id);
      if (gcId == null) continue;
      try {
        await Achievements.unlock(
          achievement: Achievement(
            iOSID: gcId,
            androidID: gcId,
            percentComplete: 100,
          ),
        );
      } catch (e, st) {
        debugPrint('Game Center unlock $gcId failed: $e\n$st');
      }
    }
  }

  Future<void> submitLeaderboards(PlayerProgress progress) async {
    if (!_signedIn || !isSupported) return;

    try {
      await Leaderboards.submitScore(
        score: Score(
          iOSLeaderboardID: GameCenterIds.leaderboardTotalWins,
          androidLeaderboardID: GameCenterIds.leaderboardTotalWins,
          value: progress.totalWins,
        ),
      );
    } catch (e, st) {
      debugPrint('Game Center wins leaderboard failed: $e\n$st');
    }

    final best = progress.bestScores.values.fold<int>(
      0,
      (m, v) => v > m ? v : m,
    );
    if (best <= 0) return;

    try {
      await Leaderboards.submitScore(
        score: Score(
          iOSLeaderboardID: GameCenterIds.leaderboardBestScore,
          androidLeaderboardID: GameCenterIds.leaderboardBestScore,
          value: best,
        ),
      );
    } catch (e, st) {
      debugPrint('Game Center score leaderboard failed: $e\n$st');
    }
  }

  /// Debounced cloud save so rapid local writes don't spam GameKit.
  void scheduleSave(PlayerProgress progress) {
    if (!_signedIn || !isSupported) return;
    _pendingSave = progress;
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(seconds: 2), () {
      final pending = _pendingSave;
      if (pending != null) unawaited(saveProgress(pending));
    });
  }

  Future<void> saveProgress(PlayerProgress progress) async {
    if (!_signedIn || !isSupported) return;
    try {
      await SaveGame.saveGame(
        name: GameCenterIds.saveName,
        data: jsonEncode(progress.toJson()),
      );
    } catch (e, st) {
      debugPrint('Game Center save failed: $e\n$st');
    }
  }

  Future<void> showLeaderboards() async {
    if (!isSupported) return;
    try {
      if (!_signedIn) {
        await GameAuth.signIn();
        _signedIn = await GameAuth.isSignedIn;
      }
      if (!_signedIn) return;
      await Leaderboards.showLeaderboards(
        iOSLeaderboardID: GameCenterIds.leaderboardTotalWins,
        androidLeaderboardID: GameCenterIds.leaderboardTotalWins,
      );
    } catch (e, st) {
      debugPrint('Show leaderboards failed: $e\n$st');
    }
  }

  Future<void> showAchievements() async {
    if (!isSupported) return;
    try {
      if (!_signedIn) {
        await GameAuth.signIn();
        _signedIn = await GameAuth.isSignedIn;
      }
      if (!_signedIn) return;
      await Achievements.showAchievements();
    } catch (e, st) {
      debugPrint('Show achievements failed: $e\n$st');
    }
  }

  /// After a win / streak unlock — push scores, achievements, and cloud save.
  Future<void> syncAfterProgressChange({
    required PlayerProgress progress,
    Iterable<String> newlyUnlocked = const [],
  }) async {
    if (!_signedIn || !isSupported) return;
    if (newlyUnlocked.isNotEmpty) {
      await unlockAchievements(newlyUnlocked);
    }
    await submitLeaderboards(progress);
    scheduleSave(progress);
  }

  Future<PlayerProgress?> _loadCloudProgress() async {
    final raw = await SaveGame.loadGame(name: GameCenterIds.saveName);
    if (raw == null || raw.isEmpty) return null;
    try {
      return PlayerProgress.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (e, st) {
      debugPrint('Corrupt Game Center save: $e\n$st');
      return null;
    }
  }

  Future<void> _pushUnlockedAchievements(Set<String> ids) {
    return unlockAchievements(ids);
  }
}
