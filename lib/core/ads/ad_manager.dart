import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../audio/audio_manager.dart';
import 'ad_config.dart';
import 'ad_logger.dart';
import 'att_helper.dart';
import 'consent_helper.dart';
import 'full_screen_ad_clock.dart';

/// Central AdMob controller: load / cache / show / dispose / retry / lifecycle.
///
/// Placement policy (enforced by call sites + this class):
/// - Interstitial: natural breaks only (level result → continue/home/retry)
/// - Rewarded: explicit user action only
/// - App open: cold start / meaningful resume, with cooldowns
/// - Banner: non-gameplay screens via [createBannerForWidget]
class AdManager with WidgetsBindingObserver {
  AdManager._();
  static final AdManager instance = AdManager._();

  bool _initialized = false;
  Future<void>? _initialization;
  bool _lifecycleAttached = false;
  bool _showingFullScreen = false;
  bool _adsDisabled = false;
  bool _gameplayActive = false;
  bool _canRequestAds = false;
  bool _coldStartHandled = false;
  final Completer<void> _adRequestReadiness = Completer<void>();

  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  AppOpenAd? _appOpen;
  BannerAd? _banner;

  bool _interstitialLoading = false;
  bool _rewardedLoading = false;
  bool _appOpenLoading = false;
  bool _bannerLoading = false;

  int _interstitialAttempt = 0;
  int _rewardedAttempt = 0;
  int _appOpenAttempt = 0;
  int _bannerAttempt = 0;
  int _requestEpoch = 0;

  Timer? _interstitialRetryTimer;
  Timer? _rewardedRetryTimer;
  Timer? _appOpenRetryTimer;
  Timer? _bannerRetryTimer;
  Completer<void>? _bannerCompleter;
  int? _bannerWidth;
  int _bannerGeneration = 0;

  DateTime? _appOpenLoadedAt;
  DateTime? _lastInterstitialShownAt;
  DateTime? _lastAppOpenShownAt;
  DateTime? _pausedAt;

  bool get isInitialized => _initialized;
  bool get isInterstitialReady => _interstitial != null;
  bool get isRewardedReady => _rewarded != null;
  bool get isAppOpenReady => _appOpen != null && !_isAppOpenExpired;
  bool get isShowingFullScreen => _showingFullScreen;

  bool get _isAppOpenExpired {
    final loaded = _appOpenLoadedAt;
    if (loaded == null) return true;
    return DateTime.now().difference(loaded) > AdConfig.appOpenMaxCacheAge;
  }

  /// Marks active puzzle play so resume app-open ads do not interrupt gameplay.
  void setGameplayActive(bool active) {
    _gameplayActive = active;
  }

  /// Emergency / policy kill switch (e.g. remote config later).
  void setAdsDisabled(bool disabled) {
    _adsDisabled = disabled;
    if (disabled) {
      _clearCachedAds();
    } else {
      preloadAll();
    }
  }

  /// Call once after [WidgetsFlutterBinding.ensureInitialized], before [runApp].
  ///
  /// Consent UI requires a presented view controller, so production startup
  /// should normally use [startDuringSplash].
  Future<void> initialize() {
    if (_initialized) return Future.value();
    return _initialization ??= _initializeSdk();
  }

  Future<void> _initializeSdk() async {
    AdLogger.d('Initializing Mobile Ads SDK…');

    try {
      await MobileAds.instance.initialize();
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          // G-rated inventory for a general-audience puzzle game.
          maxAdContentRating: MaxAdContentRating.g,
        ),
      );
      _initialized = true;
      AdLogger.d('Mobile Ads SDK ready');

      if (!_lifecycleAttached) {
        WidgetsBinding.instance.addObserver(this);
        _lifecycleAttached = true;
      }
    } catch (e, st) {
      AdLogger.e('initialize failed', e, st);
      _initialization = null;
      rethrow;
    }
  }

  /// Starts AdMob from the visible splash route without delaying navigation.
  ///
  /// Call this unawaited after the first frame. Order matters for App Review:
  /// 1) ATT while the app is active, 2) Mobile Ads init, 3) UMP consent,
  /// 4) ad requests only after consent permits them.
  Future<void> startDuringSplash({required int bannerWidth}) async {
    try {
      await AttHelper.requestIfNeeded();
      await initialize();
      _canRequestAds = await _gatherConsent();
      if (!_adRequestReadiness.isCompleted) {
        _adRequestReadiness.complete();
      }
      if (!_canRequestAds) {
        AdLogger.d('Ad requests deferred until consent permits them');
        return;
      }
      preloadAll(bannerWidth: bannerWidth);
    } catch (e, st) {
      AdLogger.e('Splash ad startup failed', e, st);
      if (!_adRequestReadiness.isCompleted) {
        _adRequestReadiness.complete();
      }
    }
  }

  void preloadAll({int? bannerWidth}) {
    if (_adsDisabled || !_canRequestAds) return;
    loadInterstitial();
    loadRewarded();
    loadAppOpen();
    final width = bannerWidth ?? _bannerWidth;
    if (width != null && width > 0) preloadBanner(width);
  }

  Future<bool> _gatherConsent() async {
    return ConsentHelper.gather(log: AdLogger.d);
  }

  // ── Interstitial ──────────────────────────────────────────────────────────

  void loadInterstitial() {
    if (_adsDisabled ||
        !_canRequestAds ||
        _interstitialLoading ||
        _interstitial != null) {
      return;
    }
    _interstitialLoading = true;
    final epoch = _requestEpoch;
    AdLogger.d('Loading interstitial…');

    InterstitialAd.load(
      adUnitId: AdConfig.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          if (epoch != _requestEpoch || _adsDisabled || !_canRequestAds) {
            if (epoch == _requestEpoch) _interstitialLoading = false;
            ad.dispose();
            return;
          }
          AdLogger.d('Interstitial loaded');
          _interstitialLoading = false;
          _interstitialAttempt = 0;
          _interstitial = ad;
          _attachInterstitialCallbacks(ad);
        },
        onAdFailedToLoad: (error) {
          if (epoch != _requestEpoch) return;
          AdLogger.e('Interstitial failed: ${error.message} (${error.code})');
          _interstitialLoading = false;
          _interstitial = null;
          _scheduleRetry(
            kind: _AdKind.interstitial,
            attempt: ++_interstitialAttempt,
          );
        },
      ),
    );
  }

  void _attachInterstitialCallbacks(InterstitialAd ad) {
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        AdLogger.d('Interstitial showed');
        _showingFullScreen = true;
        unawaited(AudioManager.instance.beginAdHold());
      },
      onAdImpression: (ad) => AdLogger.d('Interstitial impression'),
      onAdClicked: (ad) => AdLogger.d('Interstitial clicked'),
      onAdDismissedFullScreenContent: (ad) {
        AdLogger.d('Interstitial dismissed');
        _showingFullScreen = false;
        unawaited(AudioManager.instance.endAdHold());
        ad.dispose();
        if (identical(_interstitial, ad)) _interstitial = null;
        loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        AdLogger.e('Interstitial show failed: ${error.message}');
        _showingFullScreen = false;
        unawaited(AudioManager.instance.endAdHold());
        ad.dispose();
        if (identical(_interstitial, ad)) _interstitial = null;
        loadInterstitial();
      },
      onAdWillDismissFullScreenContent: (ad) {
        AdLogger.d('Interstitial will dismiss');
      },
    );
    ad.onPaidEvent = (ad, valueMicros, precision, currency) {
      AdLogger.d(
        'Interstitial paid: $valueMicros $currency precision=$precision',
      );
    };
  }

  /// Shows a cached interstitial if ready and pacing allows. Never blocks UI
  /// longer than the ad itself; returns when dismissed / skipped / failed.
  Future<bool> showInterstitialIfAvailable({String reason = ''}) async {
    if (_adsDisabled || _showingFullScreen) return false;

    if (!_canShowInterstitialNow) {
      AdLogger.d('Interstitial skipped (cooldown/pacing) reason=$reason');
      loadInterstitial();
      return false;
    }

    final ad = _interstitial;
    if (ad == null) {
      AdLogger.d('Interstitial not ready — preload');
      loadInterstitial();
      return false;
    }

    final completer = Completer<bool>();
    final previous = ad.fullScreenContentCallback;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        previous?.onAdShowedFullScreenContent?.call(ad);
        _lastInterstitialShownAt = DateTime.now();
        FullScreenAdClock.markShown(isAppOpen: false);
        unawaited(AudioManager.instance.beginAdHold());
      },
      onAdImpression: previous?.onAdImpression,
      onAdClicked: previous?.onAdClicked,
      onAdWillDismissFullScreenContent:
          previous?.onAdWillDismissFullScreenContent,
      onAdDismissedFullScreenContent: (ad) {
        previous?.onAdDismissedFullScreenContent?.call(ad);
        unawaited(AudioManager.instance.endAdHold());
        if (!completer.isCompleted) completer.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        previous?.onAdFailedToShowFullScreenContent?.call(ad, error);
        unawaited(AudioManager.instance.endAdHold());
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    try {
      AdLogger.d('Showing interstitial ($reason)');
      _interstitial = null; // consume before show to avoid double-show
      await ad.show();
      return completer.future.timeout(
        const Duration(minutes: 3),
        onTimeout: () => true,
      );
    } catch (e, st) {
      AdLogger.e('Interstitial show threw', e, st);
      ad.dispose();
      loadInterstitial();
      return false;
    }
  }

  /// Tutorial / onboarding-style natural breaks: wait briefly for fill when
  /// pacing already allows. Do not block the UI on a long cooldown.
  Future<bool> showInterstitialAtNaturalBreak({
    required String reason,
    Duration fillWait = const Duration(milliseconds: 1200),
    Duration maxCooldownWait = const Duration(seconds: 8),
  }) async {
    if (_adsDisabled || _showingFullScreen) return false;
    loadInterstitial();

    if (!_canShowInterstitialNow) {
      final remaining = _interstitialCooldownRemaining;
      if (remaining == null || remaining > maxCooldownWait) {
        AdLogger.d(
          'Interstitial natural-break skip (cooldown '
          '${remaining?.inSeconds ?? '?'}s) reason=$reason',
        );
        return false;
      }
      await Future<void>.delayed(remaining);
      if (_adsDisabled || _showingFullScreen || !_canShowInterstitialNow) {
        return false;
      }
    }

    if (await showInterstitialIfAvailable(reason: reason)) return true;

    final fillDeadline = DateTime.now().add(fillWait);
    while (DateTime.now().isBefore(fillDeadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (_adsDisabled || _showingFullScreen) return false;
      if (_interstitial != null && _canShowInterstitialNow) {
        return showInterstitialIfAvailable(reason: '${reason}_wait');
      }
    }
    return showInterstitialIfAvailable(reason: '${reason}_final');
  }

  bool get _canShowInterstitialNow {
    if (!FullScreenAdClock.canShowInterstitial) return false;
    final last = _lastInterstitialShownAt;
    if (last != null &&
        DateTime.now().difference(last) < AdConfig.interstitialMinInterval) {
      return false;
    }
    return true;
  }

  Duration? get _interstitialCooldownRemaining {
    Duration? wait = FullScreenAdClock.interstitialCooldownRemaining;
    final last = _lastInterstitialShownAt;
    if (last != null) {
      final left =
          AdConfig.interstitialMinInterval - DateTime.now().difference(last);
      if (left > Duration.zero) {
        wait = wait == null || left > wait ? left : wait;
      }
    }
    return wait;
  }

  // ── Rewarded ──────────────────────────────────────────────────────────────

  void loadRewarded() {
    if (_adsDisabled ||
        !_canRequestAds ||
        _rewardedLoading ||
        _rewarded != null) {
      return;
    }
    _rewardedLoading = true;
    final epoch = _requestEpoch;
    AdLogger.d('Loading rewarded…');

    RewardedAd.load(
      adUnitId: AdConfig.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (epoch != _requestEpoch || _adsDisabled || !_canRequestAds) {
            if (epoch == _requestEpoch) _rewardedLoading = false;
            ad.dispose();
            return;
          }
          AdLogger.d('Rewarded loaded');
          _rewardedLoading = false;
          _rewardedAttempt = 0;
          _rewarded = ad;
          _attachRewardedCallbacks(ad);
        },
        onAdFailedToLoad: (error) {
          if (epoch != _requestEpoch) return;
          AdLogger.e('Rewarded failed: ${error.message} (${error.code})');
          _rewardedLoading = false;
          _rewarded = null;
          _scheduleRetry(kind: _AdKind.rewarded, attempt: ++_rewardedAttempt);
        },
      ),
    );
  }

  void _attachRewardedCallbacks(RewardedAd ad) {
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        AdLogger.d('Rewarded showed');
        _showingFullScreen = true;
        FullScreenAdClock.markShown(isAppOpen: false);
      },
      onAdImpression: (ad) => AdLogger.d('Rewarded impression'),
      onAdClicked: (ad) => AdLogger.d('Rewarded clicked'),
      onAdDismissedFullScreenContent: (ad) {
        AdLogger.d('Rewarded dismissed');
        _showingFullScreen = false;
        ad.dispose();
        if (identical(_rewarded, ad)) _rewarded = null;
        loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        AdLogger.e('Rewarded show failed: ${error.message}');
        _showingFullScreen = false;
        ad.dispose();
        if (identical(_rewarded, ad)) _rewarded = null;
        loadRewarded();
      },
    );
    ad.onPaidEvent = (ad, valueMicros, precision, currency) {
      AdLogger.d('Rewarded paid: $valueMicros $currency precision=$precision');
    };
  }

  /// Shows rewarded ad only when loaded. [onUserEarnedReward] runs once if earned.
  Future<bool> showRewarded({
    required void Function(RewardItem reward) onUserEarnedReward,
  }) async {
    if (_adsDisabled || _showingFullScreen) return false;
    final ad = _rewarded;
    if (ad == null) {
      AdLogger.d('Rewarded not ready');
      loadRewarded();
      return false;
    }

    final completer = Completer<bool>();
    var earned = false;
    final previous = ad.fullScreenContentCallback;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: previous?.onAdShowedFullScreenContent,
      onAdImpression: previous?.onAdImpression,
      onAdClicked: previous?.onAdClicked,
      onAdDismissedFullScreenContent: (ad) {
        previous?.onAdDismissedFullScreenContent?.call(ad);
        if (!completer.isCompleted) completer.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        previous?.onAdFailedToShowFullScreenContent?.call(ad, error);
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    try {
      AdLogger.d('Showing rewarded');
      _rewarded = null;
      await ad.show(
        onUserEarnedReward: (ad, reward) {
          earned = true;
          AdLogger.d('Reward earned: ${reward.amount} ${reward.type}');
          onUserEarnedReward(reward);
        },
      );
      return completer.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () => earned,
      );
    } catch (e, st) {
      AdLogger.e('Rewarded show threw', e, st);
      ad.dispose();
      loadRewarded();
      return false;
    }
  }

  // ── App open ──────────────────────────────────────────────────────────────

  void loadAppOpen() {
    if (_adsDisabled || !_canRequestAds || _appOpenLoading) return;
    if (_appOpen != null && !_isAppOpenExpired) return;
    if (_appOpen != null && _isAppOpenExpired) {
      _appOpen?.dispose();
      _appOpen = null;
    }

    _appOpenLoading = true;
    final epoch = _requestEpoch;
    AdLogger.d('Loading app open…');

    AppOpenAd.load(
      adUnitId: AdConfig.appOpenAdUnitId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          if (epoch != _requestEpoch || _adsDisabled || !_canRequestAds) {
            if (epoch == _requestEpoch) _appOpenLoading = false;
            ad.dispose();
            return;
          }
          AdLogger.d('App open loaded');
          _appOpenLoading = false;
          _appOpenAttempt = 0;
          _appOpen = ad;
          _appOpenLoadedAt = DateTime.now();
          _attachAppOpenCallbacks(ad);
        },
        onAdFailedToLoad: (error) {
          if (epoch != _requestEpoch) return;
          AdLogger.e('App open failed: ${error.message} (${error.code})');
          _appOpenLoading = false;
          _appOpen = null;
          _appOpenLoadedAt = null;
          _scheduleRetry(kind: _AdKind.appOpen, attempt: ++_appOpenAttempt);
        },
      ),
    );
  }

  void _attachAppOpenCallbacks(AppOpenAd ad) {
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        AdLogger.d('App open showed');
        _showingFullScreen = true;
        _lastAppOpenShownAt = DateTime.now();
        FullScreenAdClock.markShown(isAppOpen: true);
        unawaited(AudioManager.instance.beginAdHold());
      },
      onAdImpression: (ad) => AdLogger.d('App open impression'),
      onAdClicked: (ad) => AdLogger.d('App open clicked'),
      onAdDismissedFullScreenContent: (ad) {
        AdLogger.d('App open dismissed');
        _showingFullScreen = false;
        unawaited(AudioManager.instance.endAdHold());
        ad.dispose();
        if (identical(_appOpen, ad)) {
          _appOpen = null;
          _appOpenLoadedAt = null;
        }
        loadAppOpen();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        AdLogger.e('App open show failed: ${error.message}');
        _showingFullScreen = false;
        unawaited(AudioManager.instance.endAdHold());
        ad.dispose();
        if (identical(_appOpen, ad)) {
          _appOpen = null;
          _appOpenLoadedAt = null;
        }
        loadAppOpen();
      },
    );
    ad.onPaidEvent = (ad, valueMicros, precision, currency) {
      AdLogger.d('App open paid: $valueMicros $currency precision=$precision');
    };
  }

  Future<bool> showAppOpenIfAvailable({String reason = ''}) async {
    if (_adsDisabled || _showingFullScreen || _gameplayActive) {
      AdLogger.d(
        'App open skipped (busy/gameplay) reason=$reason '
        'fullscreen=$_showingFullScreen gameplay=$_gameplayActive',
      );
      return false;
    }

    if (!FullScreenAdClock.canShowFullScreen) {
      AdLogger.d('App open skipped (shared cooldown) reason=$reason');
      return false;
    }

    final last = _lastAppOpenShownAt;
    if (last != null &&
        DateTime.now().difference(last) < AdConfig.appOpenMinInterval) {
      AdLogger.d('App open skipped (cooldown) reason=$reason');
      return false;
    }

    if (_isAppOpenExpired) {
      _appOpen?.dispose();
      _appOpen = null;
      _appOpenLoadedAt = null;
      loadAppOpen();
      return false;
    }

    final ad = _appOpen;
    if (ad == null) {
      loadAppOpen();
      return false;
    }

    try {
      AdLogger.d('Showing app open ($reason)');
      _appOpen = null;
      _appOpenLoadedAt = null;
      await ad.show();
      return true;
    } catch (e, st) {
      AdLogger.e('App open show threw', e, st);
      ad.dispose();
      loadAppOpen();
      return false;
    }
  }

  /// Cold-start entry after the first interactive screen (e.g. home).
  Future<void> onColdStartReady() async {
    if (_coldStartHandled) return;
    _coldStartHandled = true;
    await showAppOpenIfAvailable(reason: 'cold_start');
  }

  // ── Banner ────────────────────────────────────────────────────────────────

  /// Preloads one adaptive banner for [width]. Safe to call repeatedly.
  ///
  /// A loaded banner stays cached until [acquireBanner] transfers ownership to
  /// its widget. Unlike full-screen ads, a displayed banner remains reusable
  /// and refreshes through the SDK; loading hidden replacement banners would
  /// create unnecessary requests.
  void preloadBanner(int width) {
    if (_adsDisabled || !_canRequestAds || width <= 0) return;
    if (_banner != null && _bannerWidth == width) return;
    if (_bannerLoading && _bannerWidth == width) return;

    if (_bannerWidth != width) {
      _banner?.dispose();
      _banner = null;
      _bannerRetryTimer?.cancel();
      final previousCompleter = _bannerCompleter;
      if (previousCompleter != null && !previousCompleter.isCompleted) {
        previousCompleter.complete();
      }
      _bannerCompleter = Completer<void>();
      _bannerWidth = width;
      _bannerAttempt = 0;
      _bannerGeneration++;
    } else {
      if (_bannerCompleter == null || _bannerCompleter!.isCompleted) {
        _bannerCompleter = Completer<void>();
      }
    }

    final generation = _bannerGeneration;
    _bannerLoading = true;
    unawaited(_loadAdaptiveBanner(width, generation));
  }

  Future<void> _loadAdaptiveBanner(int width, int generation) async {
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (generation != _bannerGeneration || _adsDisabled) {
      return;
    }
    if (size == null) {
      _bannerLoading = false;
      AdLogger.e('Adaptive banner size unavailable for width $width');
      _scheduleRetry(kind: _AdKind.banner, attempt: ++_bannerAttempt);
      return;
    }

    late final BannerAd ad;
    ad = BannerAd(
      adUnitId: AdConfig.bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (loadedAd) {
          if (generation != _bannerGeneration || _adsDisabled) {
            loadedAd.dispose();
            return;
          }
          AdLogger.d('Banner loaded');
          _bannerLoading = false;
          _bannerAttempt = 0;
          _banner = ad;
          final completer = _bannerCompleter;
          if (completer != null && !completer.isCompleted) {
            completer.complete();
          }
        },
        onAdFailedToLoad: (failedAd, error) {
          AdLogger.e('Banner failed: ${error.message}');
          failedAd.dispose();
          if (generation != _bannerGeneration) return;
          _bannerLoading = false;
          _banner = null;
          _scheduleRetry(kind: _AdKind.banner, attempt: ++_bannerAttempt);
        },
        onAdOpened: (_) => AdLogger.d('Banner opened'),
        onAdClosed: (_) => AdLogger.d('Banner closed'),
        onAdImpression: (_) => AdLogger.d('Banner impression'),
        onAdClicked: (_) => AdLogger.d('Banner clicked'),
        onPaidEvent: (ad, valueMicros, precision, currencyCode) {
          AdLogger.d('Banner paid: $valueMicros $currencyCode');
        },
        onAdWillDismissScreen: (_) => AdLogger.d('Banner will dismiss'),
      ),
    );
    await ad.load();
  }

  /// Returns a ready banner for display. Prefers the splash/cache slot, then
  /// loads a dedicated banner so multiple screens can each show one.
  /// Caller owns and must dispose the returned ad.
  Future<BannerAd?> acquireBanner(int width) => createBannerForWidget(width);

  /// Always loads a fresh [BannerAd] for one visible [AdWidget] owner.
  /// Never reuses a cached instance (avoids multi-route AdWidget collisions).
  Future<BannerAd?> createBannerForWidget(int width) async {
    if (_adsDisabled || width <= 0) return null;
    if (!_adRequestReadiness.isCompleted) {
      await _adRequestReadiness.future;
    }
    if (!_canRequestAds) return null;
    return _createDedicatedBanner(width);
  }

  Future<BannerAd?> _createDedicatedBanner(int width) async {
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (size == null || _adsDisabled || !_canRequestAds) return null;

    final completer = Completer<BannerAd?>();
    late final BannerAd ad;
    ad = BannerAd(
      adUnitId: AdConfig.bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (loadedAd) {
          AdLogger.d('Dedicated banner loaded');
          if (!completer.isCompleted) completer.complete(ad);
        },
        onAdFailedToLoad: (failedAd, error) {
          AdLogger.e('Dedicated banner failed: ${error.message}');
          failedAd.dispose();
          if (!completer.isCompleted) completer.complete(null);
        },
        onAdOpened: (_) => AdLogger.d('Banner opened'),
        onAdClosed: (_) => AdLogger.d('Banner closed'),
        onAdImpression: (_) => AdLogger.d('Banner impression'),
        onAdClicked: (_) => AdLogger.d('Banner clicked'),
        onPaidEvent: (ad, valueMicros, precision, currencyCode) {
          AdLogger.d('Banner paid: $valueMicros $currencyCode');
        },
      ),
    );
    await ad.load();
    return completer.future.timeout(
      const Duration(seconds: 12),
      onTimeout: () {
        ad.dispose();
        return null;
      },
    );
  }

  // ── Retry / lifecycle ─────────────────────────────────────────────────────

  void _scheduleRetry({required _AdKind kind, required int attempt}) {
    if (_adsDisabled || !_canRequestAds) return;
    final seconds = (1 << (attempt - 1).clamp(0, 6)).toDouble();
    final delay = Duration(
      seconds: seconds.round().clamp(1, AdConfig.maxRetryDelay.inSeconds),
    );
    AdLogger.d('Retry $kind in ${delay.inSeconds}s (attempt $attempt)');

    void kick() {
      switch (kind) {
        case _AdKind.interstitial:
          loadInterstitial();
        case _AdKind.rewarded:
          loadRewarded();
        case _AdKind.appOpen:
          loadAppOpen();
        case _AdKind.banner:
          final width = _bannerWidth;
          if (width != null) preloadBanner(width);
      }
    }

    switch (kind) {
      case _AdKind.interstitial:
        _interstitialRetryTimer?.cancel();
        _interstitialRetryTimer = Timer(delay, kick);
      case _AdKind.rewarded:
        _rewardedRetryTimer?.cancel();
        _rewardedRetryTimer = Timer(delay, kick);
      case _AdKind.appOpen:
        _appOpenRetryTimer?.cancel();
        _appOpenRetryTimer = Timer(delay, kick);
      case _AdKind.banner:
        _bannerRetryTimer?.cancel();
        _bannerRetryTimer = Timer(delay, kick);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_initialized) return;
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        _pausedAt ??= DateTime.now();
      case AppLifecycleState.resumed:
        final pausedAt = _pausedAt;
        _pausedAt = null;
        if (pausedAt != null &&
            DateTime.now().difference(pausedAt) >=
                AdConfig.appOpenBackgroundThreshold) {
          // Defer a frame so we don't race other overlays.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            unawaited(showAppOpenIfAvailable(reason: 'resume'));
          });
        }
        // Refresh caches after reconnect / resume.
        preloadAll();
      case AppLifecycleState.detached:
        break;
    }
  }

  void _clearCachedAds() {
    _requestEpoch++;
    _interstitialRetryTimer?.cancel();
    _rewardedRetryTimer?.cancel();
    _appOpenRetryTimer?.cancel();
    _bannerRetryTimer?.cancel();
    _interstitial?.dispose();
    _rewarded?.dispose();
    _appOpen?.dispose();
    _banner?.dispose();
    _interstitial = null;
    _rewarded = null;
    _appOpen = null;
    _banner = null;
    final bannerCompleter = _bannerCompleter;
    if (bannerCompleter != null && !bannerCompleter.isCompleted) {
      bannerCompleter.complete();
    }
    _bannerCompleter = null;
    _bannerGeneration++;
    _appOpenLoadedAt = null;
    _interstitialLoading = false;
    _rewardedLoading = false;
    _appOpenLoading = false;
    _bannerLoading = false;
  }

  Future<void> disposeAll() async {
    _clearCachedAds();
    if (_lifecycleAttached) {
      WidgetsBinding.instance.removeObserver(this);
      _lifecycleAttached = false;
    }
  }
}

enum _AdKind { interstitial, rewarded, appOpen, banner }
