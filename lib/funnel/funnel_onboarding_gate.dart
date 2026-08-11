import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/ads/ad_manager.dart' as gameplay_ads;
import '../core/theme/app_theme.dart' as pawdoku_theme;
import '../presentation/providers/game_controller.dart';
import 'core/ads/ad_manager.dart';
import 'core/storage/app_state.dart';
import 'core/theme/rbx_colors.dart';
import 'features/onboarding/presentation/onboarding_flow_page.dart';

/// Runs the kit onboarding + ad funnel, then opens [buildNext].
///
/// No paywall — Pawdoku is free with ads.
class FunnelOnboardingGate extends StatefulWidget {
  const FunnelOnboardingGate({super.key, required this.buildNext});

  final Widget Function(BuildContext context) buildNext;

  @override
  State<FunnelOnboardingGate> createState() => _FunnelOnboardingGateState();
}

class _FunnelOnboardingGateState extends State<FunnelOnboardingGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final ads = context.read<AdManager>();
      ads.setPremium(false);
      ads.setFunnelActive(true);
      // Cold-start app-open is owned by splash only — never show after splash.
      unawaited(ads.loadInterstitial());
    });
  }

  Future<void> _finish() async {
    final ads = context.read<AdManager>();
    ads.setFunnelActive(false);

    final game = context.read<GameController>();
    final funnel = context.read<AppState>();
    final localeCode = _mapFunnelLocale(funnel.languageCode);
    await game.setLocale(localeCode, markChosen: true);
    if (!mounted) return;

    final bannerWidth = MediaQuery.sizeOf(context).width.truncate();
    unawaited(
      gameplay_ads.AdManager.instance.startDuringSplash(
        bannerWidth: bannerWidth,
      ),
    );

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            widget.buildNext(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 420),
      ),
    );
  }

  /// Funnel kit uses `pt`; Pawdoku settings use `pt_BR`.
  static String _mapFunnelLocale(String code) {
    if (code == 'pt') return 'pt_BR';
    return code;
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: pawdoku_theme.AppTheme.light.copyWith(
        extensions: const <ThemeExtension<dynamic>>[RbxColors.pawdoku],
      ),
      child: OnboardingFlowPage(onFinished: () => _finish()),
    );
  }
}
