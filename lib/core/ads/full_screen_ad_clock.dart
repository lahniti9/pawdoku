/// Process-wide full-screen ad pacing shared by gameplay + funnel AdManagers.
///
/// Prevents interstitial ↔ app-open stacking across the two managers.
abstract final class FullScreenAdClock {
  /// Minimum gap between any two full-screen ads (any format, any manager).
  static const Duration minGap = Duration(seconds: 30);

  /// Extra quiet period after an app-open before an interstitial may show.
  static const Duration postAppOpenInterstitialGap = Duration(seconds: 25);

  static DateTime? _lastFullScreenAt;
  static DateTime? _lastAppOpenAt;

  static bool get canShowFullScreen {
    final last = _lastFullScreenAt;
    if (last == null) return true;
    return DateTime.now().difference(last) >= minGap;
  }

  static bool get canShowInterstitial {
    if (!canShowFullScreen) return false;
    final lastAppOpen = _lastAppOpenAt;
    if (lastAppOpen == null) return true;
    return DateTime.now().difference(lastAppOpen) >= postAppOpenInterstitialGap;
  }

  /// Remaining wait before [canShowInterstitial] is true, or `null` if ready.
  static Duration? get interstitialCooldownRemaining {
    Duration? wait;
    final last = _lastFullScreenAt;
    if (last != null) {
      final left = minGap - DateTime.now().difference(last);
      if (left > Duration.zero) wait = left;
    }
    final lastAppOpen = _lastAppOpenAt;
    if (lastAppOpen != null) {
      final left =
          postAppOpenInterstitialGap - DateTime.now().difference(lastAppOpen);
      if (left > Duration.zero) {
        wait = wait == null || left > wait ? left : wait;
      }
    }
    return wait;
  }

  static void markShown({required bool isAppOpen}) {
    final now = DateTime.now();
    _lastFullScreenAt = now;
    if (isAppOpen) _lastAppOpenAt = now;
  }

  /// Test / debug reset only.
  static void reset() {
    _lastFullScreenAt = null;
    _lastAppOpenAt = null;
  }
}
