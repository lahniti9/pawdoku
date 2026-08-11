import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../core/ads/ad_manager.dart';
import '../../../core/ads/ad_route_observer.dart';
import '../../../core/ads/banner_ad_clock.dart';

/// Anchored adaptive banner that is only mounted while its [Route] is visible.
///
/// * Honors a global 10s [BannerAdClock] cooldown across navigation.
/// * Releases its [BannerAd] when covered so only the top route shows a banner.
/// * Reserves layout space and keeps ≥16px from interactive content by default.
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({
    super.key,
    this.padding = const EdgeInsets.fromLTRB(0, 16, 0, 8),
    this.reserveHeight = 56,
  });

  /// Outer padding. Default top 16px separates the ad from buttons / CTAs.
  final EdgeInsets padding;

  /// Keeps layout stable while the cooldown runs or the ad loads.
  final double reserveHeight;

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> with RouteAware {
  BannerAd? _banner;
  Widget? _adHost;
  bool _loaded = false;
  bool _loading = false;
  bool _routeVisible = true;
  bool _subscribed = false;
  bool _cooldownReady = false;
  int _loadGeneration = 0;
  int? _width;
  Timer? _cooldownTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (!_subscribed && route is PageRoute) {
      AdRouteObserver.instance.subscribe(this, route);
      _subscribed = true;
    }
    final width = MediaQuery.sizeOf(context).width.truncate();
    if (width > 0) _width = width;
    _scheduleCooldownThenLoad();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    if (_subscribed) {
      AdRouteObserver.instance.unsubscribe(this);
      _subscribed = false;
    }
    _releaseAd();
    super.dispose();
  }

  @override
  void didPush() => _onBecameVisible();

  @override
  void didPopNext() => _onBecameVisible();

  @override
  void didPushNext() => _onBecameCovered();

  @override
  void didPop() => _onBecameCovered();

  void _onBecameVisible() {
    _routeVisible = true;
    _scheduleCooldownThenLoad();
  }

  void _onBecameCovered() {
    _routeVisible = false;
    _cooldownTimer?.cancel();
    _cooldownTimer = null;
    _cooldownReady = false;
    _releaseAd();
    if (mounted) setState(() {});
  }

  void _scheduleCooldownThenLoad() {
    if (!_routeVisible) return;
    BannerAdClock.ensureStarted();

    _cooldownTimer?.cancel();
    final wait = BannerAdClock.remaining;
    if (wait == null) {
      _cooldownReady = true;
      _ensureLoaded();
      return;
    }

    _cooldownReady = false;
    _cooldownTimer = Timer(wait, () {
      if (!mounted || !_routeVisible) return;
      setState(() => _cooldownReady = true);
      _ensureLoaded();
    });
  }

  void _ensureLoaded() {
    final width = _width;
    if (!_routeVisible ||
        !_cooldownReady ||
        width == null ||
        width <= 0 ||
        _banner != null ||
        _loading) {
      return;
    }
    _loadBanner(width);
  }

  void _releaseAd() {
    _loadGeneration++;
    _loading = false;
    final ad = _banner;
    _banner = null;
    _adHost = null;
    _loaded = false;
    ad?.dispose();
  }

  Future<void> _loadBanner(int width) async {
    final generation = ++_loadGeneration;
    _loading = true;
    final banner = await AdManager.instance.createBannerForWidget(width);
    if (!mounted ||
        generation != _loadGeneration ||
        !_routeVisible ||
        !_cooldownReady ||
        banner == null) {
      _loading = false;
      banner?.dispose();
      return;
    }

    BannerAdClock.markShown();
    setState(() {
      _banner = banner;
      _adHost = AdWidget(key: ObjectKey(banner), ad: banner);
      _loaded = true;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner;
    final host = _adHost;

    if (!_loaded || !_routeVisible || banner == null || host == null) {
      // Reserve the ad slot so content / CTAs never jump into the click zone.
      return Padding(
        padding: widget.padding,
        child: SizedBox(height: widget.reserveHeight),
      );
    }

    return Semantics(
      label: 'Advertisement',
      child: Padding(
        padding: widget.padding,
        child: Align(
          alignment: Alignment.center,
          child: SizedBox(
            width: banner.size.width.toDouble(),
            height: banner.size.height.toDouble(),
            child: host,
          ),
        ),
      ),
    );
  }
}
