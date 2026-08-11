import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import '../../../../core/ads/banner_ad_clock.dart';
import '../ad_log.dart';
import '../ad_manager.dart';

/// Anchored adaptive banner for policy-safe placements.
///
/// * Honors global [BannerAdClock] (10s) across onboarding / navigation.
/// * Reserves a layout slot until loaded (never overlays content / CTAs).
/// * Caller must keep ≥16 logical pixels from interactive controls.
/// * Only requests when [AdManager.adsAllowed] is true and cooldown allows.
/// * Retries failed loads with exponential backoff while mounted.
class AdaptiveBannerAd extends StatefulWidget {
  const AdaptiveBannerAd({
    super.key,
    this.placement = 'funnel',
    this.reserveHeight = 56,
  });

  /// Debug / analytics label for this placement.
  final String placement;

  /// Keeps layout stable while the ad loads (avoids CTA jumping into the slot).
  final double reserveHeight;

  @override
  State<AdaptiveBannerAd> createState() => _AdaptiveBannerAdState();
}

class _AdaptiveBannerAdState extends State<AdaptiveBannerAd> {
  BannerAd? _banner;
  bool _loaded = false;
  bool _loading = false;
  bool _cooldownReady = false;
  int _retryAttempt = 0;
  Timer? _retry;
  Timer? _cooldownTimer;
  int _loadId = 0;

  static const _maxBackoff = Duration(seconds: 60);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scheduleCooldownThenLoad();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final allowed = context.watch<AdManager>().adsAllowed;
    if (!allowed) {
      _tearDown(resetRetry: true);
      return;
    }
    if (_banner == null && !_loading) {
      _scheduleCooldownThenLoad();
    }
  }

  void _scheduleCooldownThenLoad() {
    if (!mounted) return;
    final ads = context.read<AdManager>();
    if (!ads.adsAllowed) return;

    BannerAdClock.ensureStarted();
    _cooldownTimer?.cancel();
    final wait = BannerAdClock.remaining;
    if (wait == null) {
      _cooldownReady = true;
      unawaited(_load());
      return;
    }

    _cooldownReady = false;
    _cooldownTimer = Timer(wait, () {
      if (!mounted) return;
      setState(() => _cooldownReady = true);
      unawaited(_load());
    });
  }

  Future<void> _load() async {
    if (!mounted || _loading || _banner != null || !_cooldownReady) return;
    final ads = context.read<AdManager>();
    if (!ads.adsAllowed) return;

    _loading = true;
    final loadId = ++_loadId;
    final width = MediaQuery.sizeOf(context).width.truncate();
    AdLog.d('Banner load start @ ${widget.placement}');

    final banner = await ads.createAnchoredBanner(
      widthDp: width,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted || loadId != _loadId) {
            ad.dispose();
            return;
          }
          if (!context.read<AdManager>().adsAllowed) {
            ad.dispose();
            _loading = false;
            return;
          }
          _retryAttempt = 0;
          _retry?.cancel();
          BannerAdClock.markShown();
          setState(() {
            _banner = ad as BannerAd;
            _loaded = true;
            _loading = false;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (!mounted || loadId != _loadId) return;
          setState(() {
            _banner = null;
            _loaded = false;
            _loading = false;
          });
          _scheduleRetry();
        },
      ),
    );

    if (!mounted || loadId != _loadId) {
      banner?.dispose();
      return;
    }

    if (banner == null) {
      _loading = false;
      _scheduleRetry();
      return;
    }

    try {
      await banner.load();
    } catch (e) {
      banner.dispose();
      AdLog.e('Banner.load threw @ ${widget.placement}', e);
      if (!mounted || loadId != _loadId) return;
      setState(() {
        _banner = null;
        _loaded = false;
        _loading = false;
      });
      _scheduleRetry();
    }
  }

  void _scheduleRetry() {
    if (!mounted) return;
    if (!context.read<AdManager>().adsAllowed) return;

    _retry?.cancel();
    final exp = _retryAttempt.clamp(0, 6);
    final seconds = (1 << exp).clamp(1, _maxBackoff.inSeconds);
    _retryAttempt++;
    AdLog.d('Banner retry in ${seconds}s @ ${widget.placement}');
    _retry = Timer(Duration(seconds: seconds), () {
      if (mounted && context.read<AdManager>().adsAllowed) {
        _scheduleCooldownThenLoad();
      }
    });
  }

  void _tearDown({required bool resetRetry}) {
    _loadId++;
    _cooldownTimer?.cancel();
    _cooldownTimer = null;
    _cooldownReady = false;
    _banner?.dispose();
    _banner = null;
    _loaded = false;
    _loading = false;
    if (resetRetry) {
      _retry?.cancel();
      _retry = null;
      _retryAttempt = 0;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _retry?.cancel();
    _cooldownTimer?.cancel();
    _banner?.dispose();
    AdLog.d('Banner disposed @ ${widget.placement}');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allowed = context.select<AdManager, bool>((m) => m.adsAllowed);
    if (!allowed) {
      return SizedBox(height: widget.reserveHeight);
    }

    if (!_loaded || _banner == null) {
      // Reserve space so the CTA never slides up into the ad zone mid-load.
      return SizedBox(height: widget.reserveHeight);
    }

    return Semantics(
      label: 'Advertisement',
      child: Align(
        alignment: Alignment.center,
        child: SizedBox(
          width: _banner!.size.width.toDouble(),
          height: _banner!.size.height.toDouble(),
          child: AdWidget(ad: _banner!),
        ),
      ),
    );
  }
}

/// Funnel alias kept for existing onboarding / paywall call sites.
typedef FunnelBannerAd = AdaptiveBannerAd;
