/// Real AdMob IDs for Pawdoku (iOS / Android share the same AdMob app).
///
/// Replace only if you recreate units in the AdMob console.
abstract final class AdConfig {
  /// AdMob application ID (also set in iOS Info.plist / AndroidManifest).
  static const String appId = 'ca-app-pub-1698863162918246~9090726801';

  static const String bannerAdUnitId =
      'ca-app-pub-1698863162918246/8612360446';
  static const String interstitialAdUnitId =
      'ca-app-pub-1698863162918246/3782559801';
  static const String rewardedAdUnitId =
      'ca-app-pub-1698863162918246/1156396462';
  static const String appOpenAdUnitId =
      'ca-app-pub-1698863162918246/5738785099';

  /// Native advanced unit exists in AdMob but is not used in-game yet.
  static const String nativeAdvancedAdUnitId =
      'ca-app-pub-1698863162918246/9473750044';

  /// Interstitial pacing between natural breaks.
  static const Duration interstitialMinInterval = Duration(seconds: 30);

  /// App-open opportunities after cold start / meaningful resume.
  static const Duration appOpenMinInterval = Duration(seconds: 45);

  /// App-open ads older than this are discarded (Google guidance).
  static const Duration appOpenMaxCacheAge = Duration(hours: 4);

  /// Ignore brief background blips (Control Center, permission sheets).
  static const Duration appOpenBackgroundThreshold = Duration(seconds: 30);

  /// Max exponential backoff for failed loads.
  static const Duration maxRetryDelay = Duration(seconds: 64);

  /// Global gap between banner displays after the first one.
  static const Duration bannerMinInterval = Duration(seconds: 10);
}
