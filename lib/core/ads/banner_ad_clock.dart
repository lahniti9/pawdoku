import 'ad_config.dart';

/// Process-wide banner pacing shared by gameplay + funnel banner widgets.
///
/// Keeps a cooldown across route changes so navigating to a new screen
/// does not immediately mount another banner (accidental-click / UX).
/// The first banner in a session shows as soon as it is ready.
abstract final class BannerAdClock {
  /// Minimum time between subsequent banner displays.
  static Duration get minInterval => AdConfig.bannerMinInterval;

  static DateTime? _lastShownAt;

  static void ensureStarted() {}

  static bool get canShow {
    final last = _lastShownAt;
    if (last == null) return true;
    return DateTime.now().difference(last) >= minInterval;
  }

  /// Remaining wait before [canShow] is true, or `null` if ready.
  static Duration? get remaining {
    final last = _lastShownAt;
    if (last == null) return null;
    final left = minInterval - DateTime.now().difference(last);
    return left > Duration.zero ? left : null;
  }

  static void markShown() {
    _lastShownAt = DateTime.now();
  }

  /// Test / debug reset only.
  static void reset() {
    _lastShownAt = null;
  }
}
