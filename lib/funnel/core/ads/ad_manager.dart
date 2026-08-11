import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../core/ads/att_helper.dart';
import '../../../core/ads/consent_helper.dart';
import '../../../core/ads/full_screen_ad_clock.dart';
import '../../../core/audio/audio_manager.dart';
import 'ad_log.dart';
import 'admob_config.dart';

/// Result of attempting to show a rewarded ad.
enum RewardedAdResult {
  /// User watched enough to earn the reward.
  earned,

  /// Ad was shown but dismissed without earning (or failed mid-show).
  dismissed,

  /// No loaded ad / ads disabled / already showing — nothing presented.
  unavailable,
}

/// Centralized, production-ready AdMob controller.
///
/// Responsibilities:
/// * SDK bootstrap (call [bootstrap] from `main` **before** `runApp`)
/// * Load / cache / show / dispose for Banner, Interstitial, Rewarded, App Open
/// * Preload the next full-screen ad immediately after show or failure
/// * Exponential backoff on load failures
/// * App lifecycle (cold start + eligible resume) for App Open
/// * Product gates: premium users and non-funnel screens never request ads
///
/// Policy notes enforced here:
/// * Never show an ad that has not finished loading
/// * Never stack full-screen ads
/// * Interstitials only via explicit natural-break call sites
/// * Rewarded only via [showRewarded] after a user action
/// * Minimum gap between full-screen impressions
class AdManager extends ChangeNotifier with WidgetsBindingObserver {
  AdManager();

  // ── Policy / timing ───────────────────────────────────────────────────────
  /// Minimum local gap (also gated by [FullScreenAdClock]).
  static const Duration minFullScreenGap = Duration(seconds: 30);

  /// Extra blackout after an app-open so the first interstitial is never
  /// shown immediately when the user returns to the questionnaire.
  static const Duration postAppOpenInterstitialGap = Duration(seconds: 25);

  static const Duration appOpenMaxAge = Duration(hours: 4);
  static const Duration appOpenResumeMinAway = Duration(minutes: 2);
  static const Duration shortBackgroundIgnore = Duration(seconds: 30);
  static const Duration maxBackoff = Duration(seconds: 60);
  static const int maxBackoffExponent = 6;

  // ── State ─────────────────────────────────────────────────────────────────
  bool _sdkReady = false;
  bool _disposed = false;
  bool _premium = false;
  bool _funnelActive = false;
  bool _purchaseInProgress = false;
  bool _showingFullScreen = false;
  bool _coldStartAppOpenPending = false;
  bool _coldStartAppOpenAttempted = false;
  bool _didShowColdStartAppOpen = false;
  /// When false, cold-start app-open must not show (splash already ended).
  bool _splashWindowOpen = false;
  bool _canRequestAds = false;
  Future<bool>? _consentFuture;

  bool _loadingInterstitial = false;
  bool _loadingRewarded = false;
  bool _loadingAppOpen = false;

  int _interstitialRetryAttempt = 0;
  int _rewardedRetryAttempt = 0;
  int _appOpenRetryAttempt = 0;

  Timer? _interstitialRetry;
  Timer? _rewardedRetry;
  Timer? _appOpenRetry;

  DateTime? _lastFullScreenAt;
  DateTime? _lastAppOpenAt;
  DateTime? _appOpenLoadedAt;
  DateTime? _appWentBackgroundAt;

  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  AppOpenAd? _appOpen;

  /// Load generation tokens — ignore stale load callbacks after dispose/cancel.
  int _interstitialGeneration = 0;
  int _rewardedGeneration = 0;
  int _appOpenGeneration = 0;

  bool get isInitialized => _sdkReady;

  /// True when the manager may load or show ads.
  bool get adsAllowed =>
      _sdkReady &&
      !_disposed &&
      !_premium &&
      _funnelActive &&
      !_purchaseInProgress &&
      _canRequestAds;

  bool get isInterstitialReady => adsAllowed && _interstitial != null;
  bool get isRewardedReady => adsAllowed && _rewarded != null;
  bool get isAppOpenReady =>
      adsAllowed && _appOpen != null && !_isAppOpenStale;

  bool get isShowingFullScreen => _showingFullScreen;

  // ── Bootstrap (main.dart) ─────────────────────────────────────────────────

  /// Register lifecycle observer early. Mobile Ads SDK init is deferred until
  /// [ensureSdkReady] so ATT can run first while the splash UI is active.
  Future<void> bootstrap() async {
    if (_disposed) return;
    WidgetsBinding.instance.addObserver(this);
  }

  /// ATT (when needed) → Mobile Ads initialize. Safe after the first frame.
  Future<bool> ensureSdkReady() async {
    if (_disposed) return false;
    await AttHelper.requestIfNeeded();
    if (_sdkReady) return true;
    return _initializeSdk();
  }

  Future<bool> _initializeSdk() async {
    if (_sdkReady || _disposed) return _sdkReady;

    try {
      final status = await MobileAds.instance.initialize();
      AdLog.d(
        'SDK ready (testUnits=${AdMobConfig.useTestAds}) '
        'adapters=${status.adapterStatuses.keys.length}',
      );

      if (kDebugMode) {
        try {
          await MobileAds.instance.updateRequestConfiguration(
            RequestConfiguration(
              // Add hashed test device IDs here when testing on physical devices.
              testDeviceIds: const <String>[],
            ),
          );
        } catch (e) {
          AdLog.e('updateRequestConfiguration failed', e);
        }
      }

      _sdkReady = true;
      notifyListeners();
      return true;
    } on MissingPluginException catch (e) {
      // Hot restart after adding plugins does not register native channels.
      // Stop the app and do a full rebuild (`flutter run`) / `pod install`.
      AdLog.e(
        'Native AdMob plugin missing — do a FULL RESTART '
        '(stop app, then flutter run). Hot restart is not enough.',
        e,
      );
      _sdkReady = false;
      notifyListeners();
      return false;
    } catch (e) {
      AdLog.e('MobileAds.initialize failed', e);
      _sdkReady = false;
      notifyListeners();
      return false;
    }
  }

  /// Gather UMP consent once per process (call after first frame / splash).
  Future<bool> completeConsentIfNeeded() {
    if (_disposed) return Future.value(false);
    return _consentFuture ??= _gatherConsent();
  }

  Future<bool> _gatherConsent() async {
    // ATT + SDK init while the UI is active, before any ad requests.
    final sdkOk = await ensureSdkReady();
    if (!sdkOk || _disposed) return false;
    _canRequestAds = await ConsentHelper.gather(log: AdLog.d);
    return _canRequestAds;
  }

  // ── Product gates ─────────────────────────────────────────────────────────

  void setPremium(bool value) {
    if (_premium == value) return;
    _premium = value;
    AdLog.d('premium=$value');
    if (_premium) {
      _funnelActive = false;
      _disposeCachedAds(cancelRetries: true);
    }
    notifyListeners();
  }

  /// Enable ads only on onboarding / questionnaire / paywall.
  void setFunnelActive(bool active) {
    if (_funnelActive == active) return;
    _funnelActive = active;
    AdLog.d('funnelActive=$active');
    if (!active || _premium) {
      _disposeCachedAds(cancelRetries: true);
    } else {
      unawaited(preloadAll());
    }
    notifyListeners();
  }

  /// Block full-screen ads during StoreKit / RevenueCat sheets.
  void setPurchaseInProgress(bool value) {
    if (_purchaseInProgress == value) return;
    _purchaseInProgress = value;
    AdLog.d('purchaseInProgress=$value');
  }

  /// Mark that a cold-start App Open should be attempted after funnel unlock.
  void markColdStartAppOpenPending() {
    _coldStartAppOpenPending = true;
  }

  /// Whether [runColdStartAppOpen] already ran this process lifetime.
  bool get didAttemptColdStartAppOpen => _coldStartAppOpenAttempted;

  /// Whether a cold-start app-open actually presented this session.
  bool get didShowColdStartAppOpen => _didShowColdStartAppOpen;

  /// Allow cold-start app-open only while the branded splash is visible.
  void beginSplashWindow() {
    _splashWindowOpen = true;
    AdLog.d('Splash window open (app-open allowed)');
  }

  /// Closing the splash window cancels any late cold-start show.
  void endSplashWindow() {
    _splashWindowOpen = false;
    _coldStartAppOpenPending = false;
    AdLog.d('Splash window closed (late app-open blocked)');
  }

  /// Call from splash as early as possible so app-open can win over interstitials.
  Future<bool> runColdStartAppOpen({
    Duration maxWait = const Duration(milliseconds: 2200),
  }) async {
    if (_disposed || _coldStartAppOpenAttempted) {
      AdLog.d('Cold-start app-open already attempted — skip');
      return false;
    }
    _coldStartAppOpenAttempted = true;

    // Consent before any load/show — setFunnelActive triggers preloadAll.
    final canRequest = await completeConsentIfNeeded();
    if (_disposed) return false;
    if (!canRequest) {
      AdLog.d('Cold-start app-open skipped — canRequestAds=false');
      return false;
    }
    if (!_splashWindowOpen) {
      AdLog.d('Cold-start app-open aborted — splash already ended');
      return false;
    }

    setPremium(false);
    markColdStartAppOpenPending();
    setFunnelActive(true);

    AdLog.d('Cold-start app-open: waiting for fill…');
    final shown = await showAppOpenWithWait(
      reason: 'funnel_cold_start',
      maxWait: maxWait,
    );
    _didShowColdStartAppOpen = shown;
    AdLog.d('Cold-start app-open result=$shown');
    // Warm interstitial only after the app-open attempt finishes — never show
    // it until [postAppOpenInterstitialGap] has elapsed.
    unawaited(loadInterstitial());
    return shown;
  }

  // ── Preload ───────────────────────────────────────────────────────────────

  Future<void> preloadAll() async {
    if (!adsAllowed) return;
    AdLog.d('preloadAll');
    // During cold-start, prefer app-open inventory only. Interstitial warms
    // after the app-open attempt completes in [runColdStartAppOpen].
    if (_coldStartAppOpenPending || !_coldStartAppOpenAttempted) {
      await loadAppOpen();
      return;
    }
    // Rewarded is opt-in UI only — don't preload/spam retries in the funnel.
    await Future.wait<void>([
      loadInterstitial(),
      loadAppOpen(),
    ]);
  }

  // ── Interstitial ──────────────────────────────────────────────────────────

  Future<void> loadInterstitial() async {
    if (!adsAllowed || _loadingInterstitial || _interstitial != null) return;

    _loadingInterstitial = true;
    final generation = ++_interstitialGeneration;
    AdLog.d('Loading interstitial…');

    try {
      await InterstitialAd.load(
        adUnitId: AdMobConfig.interstitialUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            if (_disposed || generation != _interstitialGeneration) {
              ad.dispose();
              return;
            }
            _loadingInterstitial = false;
            _interstitialRetryAttempt = 0;
            _cancelRetry(_interstitialRetry);
            _interstitialRetry = null;

            if (!adsAllowed) {
              ad.dispose();
              return;
            }

            ad.onPaidEvent = (ad, valueMicros, precision, currencyCode) {
              AdLog.d(
                'Interstitial paid: $valueMicros $currencyCode ($precision)',
              );
            };
            _interstitial = ad;
            AdLog.d('Interstitial loaded');
            notifyListeners();
          },
          onAdFailedToLoad: (error) {
            if (_disposed || generation != _interstitialGeneration) return;
            _loadingInterstitial = false;
            _interstitial = null;
            AdLog.e('Interstitial load failed', error);
            _scheduleRetry(
              kind: 'interstitial',
              attempt: _interstitialRetryAttempt++,
              assign: (t) => _interstitialRetry = t,
              action: loadInterstitial,
              errorCode: error.code,
            );
            notifyListeners();
          },
        ),
      );
    } catch (e) {
      _loadingInterstitial = false;
      AdLog.e('Interstitial load threw', e);
      _scheduleRetry(
        kind: 'interstitial',
        attempt: _interstitialRetryAttempt++,
        assign: (t) => _interstitialRetry = t,
        action: loadInterstitial,
      );
    }
  }

  /// Show a cached interstitial at a **natural break** only.
  ///
  /// No-ops if not loaded, ads disabled, cooldown active, or another
  /// full-screen ad is visible. Always preloads the next ad afterward.
  Future<bool> showInterstitialIfReady({required String placement}) async {
    if (!adsAllowed || _showingFullScreen) {
      AdLog.d('Interstitial skip (gated) @ $placement');
      return false;
    }
    if (!_canShowInterstitial) {
      AdLog.d('Interstitial skip (cooldown/post-app-open) @ $placement');
      unawaited(loadInterstitial());
      return false;
    }

    final ad = _interstitial;
    if (ad == null) {
      AdLog.d('Interstitial not ready @ $placement');
      unawaited(loadInterstitial());
      return false;
    }

    _interstitial = null;
    notifyListeners();

    final done = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        _showingFullScreen = true;
        _lastFullScreenAt = DateTime.now();
        FullScreenAdClock.markShown(isAppOpen: false);
        unawaited(AudioManager.instance.beginAdHold());
        AdLog.d('Interstitial shown @ $placement');
      },
      onAdImpression: (ad) => AdLog.d('Interstitial impression @ $placement'),
      onAdClicked: (ad) => AdLog.d('Interstitial clicked @ $placement'),
      onAdDismissedFullScreenContent: (ad) {
        _showingFullScreen = false;
        unawaited(AudioManager.instance.endAdHold());
        ad.dispose();
        AdLog.d('Interstitial dismissed @ $placement');
        unawaited(loadInterstitial());
        if (!done.isCompleted) done.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _showingFullScreen = false;
        unawaited(AudioManager.instance.endAdHold());
        AdLog.e('Interstitial failed to show @ $placement', error);
        ad.dispose();
        unawaited(loadInterstitial());
        if (!done.isCompleted) done.complete();
      },
    );

    try {
      await ad.show();
      await done.future.timeout(const Duration(seconds: 90), onTimeout: () {});
      return true;
    } catch (e) {
      _showingFullScreen = false;
      ad.dispose();
      AdLog.e('Interstitial show threw @ $placement', e);
      unawaited(loadInterstitial());
      return false;
    }
  }

  /// Major funnel transitions: wait briefly for a loaded ad (still one show).
  ///
  /// Used before invite / reminder / plans so we maximize fill without
  /// stacking interstitials.
  Future<bool> showInterstitialWithWait({
    required String placement,
    Duration maxWait = const Duration(milliseconds: 2800),
  }) async {
    if (await showInterstitialIfReady(placement: placement)) return true;
    if (!adsAllowed || _showingFullScreen) return false;

    // Cooldown / post-app-open blackout — don't block the UX waiting for nothing.
    if (!_canShowInterstitial) return false;

    await loadInterstitial();
    final deadline = DateTime.now().add(maxWait);
    while (DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!adsAllowed || _disposed || _showingFullScreen) return false;
      if (_interstitial != null && _canShowInterstitial) {
        return showInterstitialIfReady(placement: '${placement}_wait');
      }
    }
    return showInterstitialIfReady(placement: '${placement}_final');
  }

  /// Dedicated onboarding natural breaks: wait out shared cooldown / post
  /// app-open blackout, then wait briefly for fill — still a single show.
  ///
  /// Use only at sparse break screens (language done, mid ad-break, boost
  /// leave, finish). Never on every Next / option tap.
  Future<bool> showInterstitialAtNaturalBreak({
    required String placement,
    Duration fillWait = const Duration(milliseconds: 1200),
    Duration maxCooldownWait = const Duration(seconds: 8),
  }) async {
    if (!adsAllowed || _showingFullScreen) {
      AdLog.d('Interstitial natural-break skip (gated) @ $placement');
      return false;
    }

    unawaited(loadInterstitial());

    final cooldownDeadline = DateTime.now().add(maxCooldownWait);
    while (!_canShowInterstitial && DateTime.now().isBefore(cooldownDeadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!adsAllowed || _disposed || _showingFullScreen) return false;
    }
    if (!_canShowInterstitial) {
      AdLog.d('Interstitial natural-break skip (cooldown) @ $placement');
      return false;
    }

    return showInterstitialWithWait(
      placement: placement,
      maxWait: fillWait,
    );
  }

  // ── Rewarded ──────────────────────────────────────────────────────────────

  Future<void> loadRewarded() async {
    if (!adsAllowed || _loadingRewarded || _rewarded != null) return;

    _loadingRewarded = true;
    final generation = ++_rewardedGeneration;
    AdLog.d('Loading rewarded…');

    try {
      await RewardedAd.load(
        adUnitId: AdMobConfig.rewardedUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            if (_disposed || generation != _rewardedGeneration) {
              ad.dispose();
              return;
            }
            _loadingRewarded = false;
            _rewardedRetryAttempt = 0;
            _cancelRetry(_rewardedRetry);
            _rewardedRetry = null;

            if (!adsAllowed) {
              ad.dispose();
              return;
            }

            ad.onPaidEvent = (ad, valueMicros, precision, currencyCode) {
              AdLog.d(
                'Rewarded paid: $valueMicros $currencyCode ($precision)',
              );
            };
            _rewarded = ad;
            AdLog.d('Rewarded loaded');
            notifyListeners();
          },
          onAdFailedToLoad: (error) {
            if (_disposed || generation != _rewardedGeneration) return;
            _loadingRewarded = false;
            _rewarded = null;
            AdLog.e('Rewarded load failed', error);
            _scheduleRetry(
              kind: 'rewarded',
              attempt: _rewardedRetryAttempt++,
              assign: (t) => _rewardedRetry = t,
              action: loadRewarded,
              errorCode: error.code,
            );
            notifyListeners();
          },
        ),
      );
    } catch (e) {
      _loadingRewarded = false;
      AdLog.e('Rewarded load threw', e);
      _scheduleRetry(
        kind: 'rewarded',
        attempt: _rewardedRetryAttempt++,
        assign: (t) => _rewardedRetry = t,
        action: loadRewarded,
      );
    }
  }

  /// Show a rewarded ad only after an **explicit user action**.
  ///
  /// [onUserEarnedReward] is invoked when the SDK grants the reward.
  Future<RewardedAdResult> showRewarded({
    required String placement,
    required void Function(RewardItem reward) onUserEarnedReward,
  }) async {
    if (!adsAllowed || _showingFullScreen) {
      AdLog.d('Rewarded unavailable (gated) @ $placement');
      return RewardedAdResult.unavailable;
    }

    final ad = _rewarded;
    if (ad == null) {
      AdLog.d('Rewarded not ready @ $placement');
      unawaited(loadRewarded());
      return RewardedAdResult.unavailable;
    }

    _rewarded = null;
    notifyListeners();

    var earned = false;
    final done = Completer<void>();

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        _showingFullScreen = true;
        _lastFullScreenAt = DateTime.now();
        FullScreenAdClock.markShown(isAppOpen: false);
        unawaited(AudioManager.instance.beginAdHold());
        AdLog.d('Rewarded shown @ $placement');
      },
      onAdImpression: (ad) => AdLog.d('Rewarded impression @ $placement'),
      onAdClicked: (ad) => AdLog.d('Rewarded clicked @ $placement'),
      onAdDismissedFullScreenContent: (ad) {
        _showingFullScreen = false;
        unawaited(AudioManager.instance.endAdHold());
        ad.dispose();
        AdLog.d('Rewarded dismissed @ $placement (earned=$earned)');
        unawaited(loadRewarded());
        if (!done.isCompleted) done.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _showingFullScreen = false;
        unawaited(AudioManager.instance.endAdHold());
        AdLog.e('Rewarded failed to show @ $placement', error);
        ad.dispose();
        unawaited(loadRewarded());
        if (!done.isCompleted) done.complete();
      },
    );

    try {
      await ad.show(
        onUserEarnedReward: (ad, reward) {
          earned = true;
          AdLog.d(
            'Rewarded earned @ $placement: ${reward.amount} ${reward.type}',
          );
          onUserEarnedReward(reward);
        },
      );
      await done.future.timeout(const Duration(seconds: 120), onTimeout: () {});
      return earned ? RewardedAdResult.earned : RewardedAdResult.dismissed;
    } catch (e) {
      _showingFullScreen = false;
      ad.dispose();
      AdLog.e('Rewarded show threw @ $placement', e);
      unawaited(loadRewarded());
      return RewardedAdResult.dismissed;
    }
  }

  // ── App Open ──────────────────────────────────────────────────────────────

  Future<void> loadAppOpen() async {
    if (!adsAllowed || _loadingAppOpen || _appOpen != null) return;

    _loadingAppOpen = true;
    final generation = ++_appOpenGeneration;
    AdLog.d('Loading app-open…');

    try {
      await AppOpenAd.load(
        adUnitId: AdMobConfig.appOpenUnitId,
        request: const AdRequest(),
        adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: (ad) {
            if (_disposed || generation != _appOpenGeneration) {
              ad.dispose();
              return;
            }
            _loadingAppOpen = false;
            _appOpenRetryAttempt = 0;
            _cancelRetry(_appOpenRetry);
            _appOpenRetry = null;

            if (!adsAllowed) {
              ad.dispose();
              return;
            }

            ad.onPaidEvent = (ad, valueMicros, precision, currencyCode) {
              AdLog.d(
                'AppOpen paid: $valueMicros $currencyCode ($precision)',
              );
            };
            _appOpen = ad;
            _appOpenLoadedAt = DateTime.now();
            AdLog.d('App-open loaded');
            notifyListeners();
            // Do not auto-show here. Cold start is owned by
            // [showAppOpenWithWait] / [runColdStartAppOpen] so we never race
            // an interstitial attempt against a surprise app-open.
          },
          onAdFailedToLoad: (error) {
            if (_disposed || generation != _appOpenGeneration) return;
            _loadingAppOpen = false;
            _appOpen = null;
            _appOpenLoadedAt = null;
            AdLog.e('App-open load failed', error);
            _scheduleRetry(
              kind: 'appOpen',
              attempt: _appOpenRetryAttempt++,
              assign: (t) => _appOpenRetry = t,
              action: loadAppOpen,
              errorCode: error.code,
            );
            notifyListeners();
          },
        ),
      );
    } catch (e) {
      _loadingAppOpen = false;
      AdLog.e('App-open load threw', e);
      _scheduleRetry(
        kind: 'appOpen',
        attempt: _appOpenRetryAttempt++,
        assign: (t) => _appOpenRetry = t,
        action: loadAppOpen,
      );
    }
  }

  /// Cold start or eligible resume. Never during active interaction / purchase.
  Future<bool> showAppOpenIfEligible({required String reason}) async {
    if (!adsAllowed || _showingFullScreen) {
      AdLog.d('App-open skip (gated) ($reason)');
      return false;
    }
    if (reason.contains('cold_start') && !_splashWindowOpen) {
      AdLog.d('App-open skip (splash ended) ($reason)');
      _coldStartAppOpenPending = false;
      return false;
    }
    if (!_canShowFullScreen) {
      AdLog.d('App-open skip (cooldown) ($reason)');
      return false;
    }

    final ad = _appOpen;
    if (ad == null) {
      AdLog.d('App-open not ready ($reason)');
      if (reason.contains('cold_start')) {
        _coldStartAppOpenPending = true;
      }
      unawaited(loadAppOpen());
      return false;
    }

    if (_isAppOpenStale) {
      AdLog.d('App-open expired — reloading');
      ad.dispose();
      _appOpen = null;
      _appOpenLoadedAt = null;
      unawaited(loadAppOpen());
      return false;
    }

    _appOpen = null;
    _appOpenLoadedAt = null;
    notifyListeners();

    final done = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        _showingFullScreen = true;
        final now = DateTime.now();
        _lastFullScreenAt = now;
        _lastAppOpenAt = now;
        _coldStartAppOpenPending = false;
        FullScreenAdClock.markShown(isAppOpen: true);
        unawaited(AudioManager.instance.beginAdHold());
        AdLog.d('App-open shown ($reason)');
      },
      onAdImpression: (ad) => AdLog.d('App-open impression ($reason)'),
      onAdClicked: (ad) => AdLog.d('App-open clicked ($reason)'),
      onAdDismissedFullScreenContent: (ad) {
        _showingFullScreen = false;
        // Refresh the post-app-open blackout from dismiss so an interstitial
        // cannot appear the instant the user returns to the funnel UI.
        final now = DateTime.now();
        _lastFullScreenAt = now;
        _lastAppOpenAt = now;
        FullScreenAdClock.markShown(isAppOpen: true);
        unawaited(AudioManager.instance.endAdHold());
        ad.dispose();
        AdLog.d('App-open dismissed ($reason)');
        unawaited(loadAppOpen());
        if (!done.isCompleted) done.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _showingFullScreen = false;
        unawaited(AudioManager.instance.endAdHold());
        AdLog.e('App-open failed to show ($reason)', error);
        ad.dispose();
        unawaited(loadAppOpen());
        if (!done.isCompleted) done.complete();
      },
    );

    try {
      await ad.show();
      await done.future.timeout(const Duration(seconds: 90), onTimeout: () {});
      return true;
    } catch (e) {
      _showingFullScreen = false;
      ad.dispose();
      AdLog.e('App-open show threw ($reason)', e);
      unawaited(loadAppOpen());
      return false;
    }
  }

  /// Cold-start helper: wait briefly for app-open inventory, then show once.
  ///
  /// Prefer this over [showInterstitialWithWait] on first launch so app-open
  /// is first, not an interstitial.
  Future<bool> showAppOpenWithWait({
    required String reason,
    Duration maxWait = const Duration(milliseconds: 2200),
  }) async {
    if (await showAppOpenIfEligible(reason: reason)) return true;
    if (!adsAllowed || _showingFullScreen) return false;
    if (!_canShowFullScreen) return false;

    _coldStartAppOpenPending = reason.contains('cold_start');
    await loadAppOpen();

    final deadline = DateTime.now().add(maxWait);
    while (DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!adsAllowed || _disposed || _showingFullScreen) return false;
      if (reason.contains('cold_start') && !_splashWindowOpen) {
        AdLog.d('App-open wait aborted — splash ended');
        return false;
      }
      if (_appOpen != null && _canShowFullScreen && !_isAppOpenStale) {
        _coldStartAppOpenPending = false;
        return showAppOpenIfEligible(reason: '${reason}_wait');
      }
    }

    _coldStartAppOpenPending = false;
    return showAppOpenIfEligible(reason: '${reason}_final');
  }

  // ── Banner factory (owned by widget; manager tracks policy) ───────────────

  /// Creates an anchored adaptive banner. Caller must [BannerAd.dispose].
  ///
  /// Returns `null` when ads are disabled or size cannot be resolved.
  Future<BannerAd?> createAnchoredBanner({
    required int widthDp,
    required BannerAdListener listener,
  }) async {
    if (!adsAllowed) return null;
    final size =
        await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
      widthDp,
    );
    if (size == null || !adsAllowed) return null;

    final banner = BannerAd(
      adUnitId: AdMobConfig.bannerUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          AdLog.d('Banner loaded (${size.width}x${size.height})');
          listener.onAdLoaded?.call(ad);
        },
        onAdFailedToLoad: (ad, error) {
          AdLog.e('Banner load failed', error);
          listener.onAdFailedToLoad?.call(ad, error);
        },
        onAdOpened: (ad) {
          AdLog.d('Banner opened');
          listener.onAdOpened?.call(ad);
        },
        onAdClosed: (ad) {
          AdLog.d('Banner closed');
          listener.onAdClosed?.call(ad);
        },
        onAdImpression: (ad) {
          AdLog.d('Banner impression');
          listener.onAdImpression?.call(ad);
        },
        onAdClicked: (ad) {
          AdLog.d('Banner clicked');
          listener.onAdClicked?.call(ad);
        },
        onAdWillDismissScreen: (ad) => listener.onAdWillDismissScreen?.call(ad),
        onPaidEvent: (ad, valueMicros, precision, currencyCode) {
          AdLog.d('Banner paid: $valueMicros $currencyCode ($precision)');
          listener.onPaidEvent?.call(ad, valueMicros, precision, currencyCode);
        },
      ),
    );
    return banner;
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_disposed) return;

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _appWentBackgroundAt ??= DateTime.now();
      return;
    }

    if (state != AppLifecycleState.resumed) return;

    final bgAt = _appWentBackgroundAt;
    _appWentBackgroundAt = null;

    // Coming back online / to foreground — refresh funnel inventory if empty.
    if (adsAllowed) {
      if (_interstitial == null && !_loadingInterstitial) {
        unawaited(loadInterstitial());
      }
      if (_appOpen == null && !_loadingAppOpen) {
        unawaited(loadAppOpen());
      }
    }

    if (bgAt == null || !adsAllowed || _showingFullScreen) return;

    final away = DateTime.now().difference(bgAt);
    if (away < shortBackgroundIgnore) {
      AdLog.d('App-open resume ignored (short background ${away.inSeconds}s)');
      return;
    }
    if (away < appOpenResumeMinAway) {
      AdLog.d('App-open resume ignored (away ${away.inSeconds}s < 2m)');
      return;
    }

    unawaited(showAppOpenIfEligible(reason: 'resume'));
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _disposeCachedAds(cancelRetries: true);
    super.dispose();
  }

  // ── Internals ─────────────────────────────────────────────────────────────

  bool get _canShowFullScreen {
    if (!FullScreenAdClock.canShowFullScreen) return false;
    final last = _lastFullScreenAt;
    if (last == null) return true;
    return DateTime.now().difference(last) >= minFullScreenGap;
  }

  /// Interstitials require the normal full-screen gap **and** an extra quiet
  /// period after any app-open impression (local + shared clock).
  bool get _canShowInterstitial {
    if (!FullScreenAdClock.canShowInterstitial) return false;
    if (!_canShowFullScreen) return false;
    final lastAppOpen = _lastAppOpenAt;
    if (lastAppOpen == null) return true;
    final elapsed = DateTime.now().difference(lastAppOpen);
    if (elapsed < postAppOpenInterstitialGap) {
      AdLog.d(
        'Interstitial blackout after app-open '
        '(${elapsed.inSeconds}s < ${postAppOpenInterstitialGap.inSeconds}s)',
      );
      return false;
    }
    return true;
  }

  /// True only when a loaded app-open ad is older than [appOpenMaxAge].
  bool get _isAppOpenStale {
    final loadedAt = _appOpenLoadedAt;
    if (_appOpen == null || loadedAt == null) return false;
    return DateTime.now().difference(loadedAt) > appOpenMaxAge;
  }

  Duration _backoffDelay(int attempt) {
    final exp = math.min(attempt, maxBackoffExponent);
    final seconds = math.min(
      maxBackoff.inSeconds,
      math.pow(2, exp).toInt(),
    );
    // Jitter ±20% to avoid thundering herds.
    final jitter = (seconds * 0.2 * math.Random().nextDouble()).round();
    return Duration(seconds: seconds + jitter);
  }

  static const int _maxRetryAttempts = 6;

  /// Error codes that usually won't recover without a config/account fix.
  bool _isNonRetriableLoadError(int? code) {
    // 0 = internal, 1 = invalid request (bad unit / publisher data), 3 = no fill
    // Retry no-fill; don't hammer invalid-request forever.
    return code == 1;
  }

  void _scheduleRetry({
    required String kind,
    required int attempt,
    required void Function(Timer) assign,
    required Future<void> Function() action,
    int? errorCode,
  }) {
    if (!adsAllowed || _disposed) return;
    if (_isNonRetriableLoadError(errorCode)) {
      AdLog.d('Skip retry $kind — non-retriable error code=$errorCode');
      return;
    }
    if (attempt >= _maxRetryAttempts) {
      AdLog.d('Skip retry $kind — max attempts reached');
      return;
    }
    final delay = _backoffDelay(attempt);
    AdLog.d('Retry $kind in ${delay.inSeconds}s (attempt ${attempt + 1})');
    final timer = Timer(delay, () {
      if (adsAllowed && !_disposed) {
        unawaited(action());
      }
    });
    assign(timer);
  }

  void _cancelRetry(Timer? timer) => timer?.cancel();

  void _disposeCachedAds({required bool cancelRetries}) {
    _interstitialGeneration++;
    _rewardedGeneration++;
    _appOpenGeneration++;

    _interstitial?.dispose();
    _interstitial = null;
    _rewarded?.dispose();
    _rewarded = null;
    _appOpen?.dispose();
    _appOpen = null;
    _appOpenLoadedAt = null;

    _loadingInterstitial = false;
    _loadingRewarded = false;
    _loadingAppOpen = false;
    _coldStartAppOpenPending = false;

    if (cancelRetries) {
      _cancelRetry(_interstitialRetry);
      _cancelRetry(_rewardedRetry);
      _cancelRetry(_appOpenRetry);
      _interstitialRetry = null;
      _rewardedRetry = null;
      _appOpenRetry = null;
      _interstitialRetryAttempt = 0;
      _rewardedRetryAttempt = 0;
      _appOpenRetryAttempt = 0;
    }
  }

}

/// Backward-compatible alias used by existing call sites.
typedef AdsService = AdManager;
