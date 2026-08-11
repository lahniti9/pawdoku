import 'dart:io';

import 'package:flutter/foundation.dart';

/// AdMob App ID + ad unit IDs for Pawdoku.
///
/// * Production IDs from the Pawdoku AdMob app.
/// * Debug builds use Google's official test units (AdMob policy).
abstract final class AdMobConfig {
  static const iosAppId = 'ca-app-pub-1698863162918246~9090726801';
  static const androidAppId = 'ca-app-pub-1698863162918246~9090726801';

  static const _prodAppOpen = 'ca-app-pub-1698863162918246/5738785099';
  static const _prodInterstitial = 'ca-app-pub-1698863162918246/3782559801';
  static const _prodBanner = 'ca-app-pub-1698863162918246/8612360446';
  static const _prodNative = 'ca-app-pub-1698863162918246/9473750044';
  static const _prodRewarded = 'ca-app-pub-1698863162918246/1156396462';

  static const _testIosAppOpen = 'ca-app-pub-3940256099942544/5575463023';
  static const _testIosInterstitial = 'ca-app-pub-3940256099942544/4411468910';
  static const _testIosBanner = 'ca-app-pub-3940256099942544/2934735716';
  static const _testIosNative = 'ca-app-pub-3940256099942544/3986624511';
  static const _testIosRewarded = 'ca-app-pub-3940256099942544/1712484513';

  static const _testAndroidAppOpen = 'ca-app-pub-3940256099942544/9257395921';
  static const _testAndroidInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static const _testAndroidBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const _testAndroidNative = 'ca-app-pub-3940256099942544/2247696110';
  static const _testAndroidRewarded = 'ca-app-pub-3940256099942544/5224354917';

  static bool get useTestAds => kDebugMode;

  static bool get _isIos => !kIsWeb && Platform.isIOS;

  static String get appOpenUnitId {
    if (useTestAds) {
      return _isIos ? _testIosAppOpen : _testAndroidAppOpen;
    }
    return _prodAppOpen;
  }

  static String get interstitialUnitId {
    if (useTestAds) {
      return _isIos ? _testIosInterstitial : _testAndroidInterstitial;
    }
    return _prodInterstitial;
  }

  static String get bannerUnitId {
    if (useTestAds) {
      return _isIos ? _testIosBanner : _testAndroidBanner;
    }
    return _prodBanner;
  }

  static String get nativeUnitId {
    if (useTestAds) {
      return _isIos ? _testIosNative : _testAndroidNative;
    }
    return _prodNative;
  }

  static String get rewardedUnitId {
    if (useTestAds) {
      return _isIos ? _testIosRewarded : _testAndroidRewarded;
    }
    return _prodRewarded;
  }
}
