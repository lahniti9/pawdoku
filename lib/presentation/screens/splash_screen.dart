import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ads/ad_manager.dart';
import '../../core/ads/att_helper.dart';
import '../../core/animation/animation_manager.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/quick_actions_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../funnel/core/ads/ad_manager.dart' as funnel_ads;
import '../../funnel/core/storage/app_state.dart' as funnel_state;
import '../../funnel/funnel_onboarding_gate.dart';
import '../../l10n/app_localizations.dart';
import '../providers/game_controller.dart';
import 'daily_streak_screen.dart';
import 'game_screen.dart';
import 'home_screen.dart';
import 'language_picker_screen.dart';
import 'tutorial_welcome_screen.dart';

/// Branded launch: app icon entrance + soft motion, then fade into home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// Destination after splash / after onboarding funnel (no paywall).
  static Widget resolvePostFunnel(GameController game) {
    final quick = QuickActionsService.takePendingRoute();
    if (quick == QuickActionsService.continueRoute && game.hasActiveSession) {
      return GameScreen(level: game.activeSession!.level);
    }
    if (quick == QuickActionsService.streakRoute) {
      return const DailyStreakScreen(isLaunchGate: true, canSkip: true);
    }

    if (!game.settings.hasChosenLanguage) {
      return const LanguagePickerScreen(isOnboarding: true);
    }
    if (!game.progress.hasSeenTutorial) {
      return const TutorialWelcomeScreen(isFirstLaunch: true);
    }
    if (!game.hasCheckedInToday) {
      return const DailyStreakScreen(isLaunchGate: true, canSkip: true);
    }
    return const HomeScreen();
  }

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _iconAsset = 'assets/images/pawdoku_app_icon_1024.png';

  late final AnimationController _intro;
  late final AnimationController _pulse;
  late final AnimationController _exit;

  late final Animation<double> _iconScale;
  late final Animation<double> _iconOpacity;
  late final Animation<double> _iconLift;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _subtitleOpacity;
  late final Animation<double> _glow;

  bool _started = false;
  bool _reduceMotion = false;
  Future<bool>? _funnelColdStart;

  @override
  void initState() {
    super.initState();

    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _exit = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
      value: 1,
    );

    _iconScale = Tween<double>(begin: 0.72, end: 1).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );
    _iconOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      ),
    );
    _iconLift = Tween<double>(begin: 28, end: 0).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutCubic),
      ),
    );
    _titleOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.42, 0.72, curve: Curves.easeOut),
      ),
    );
    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _intro,
            curve: const Interval(0.42, 0.78, curve: Curves.easeOutCubic),
          ),
        );
    _subtitleOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.58, 0.9, curve: Curves.easeOut),
      ),
    );
    _glow = Tween<double>(begin: 0.35, end: 1).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.15, 0.65, curve: Curves.easeOut),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _reduceMotion = MediaQuery.disableAnimationsOf(context);
      final bannerWidth = MediaQuery.sizeOf(context).width.truncate();
      // ATT must run while splash is visible and the app is active (Guideline 2.1).
      await AttHelper.requestIfNeeded();
      if (!mounted) return;
      final needsFunnel =
          context.read<funnel_state.AppState>().needsOnboarding;
      if (needsFunnel) {
        final funnelAds = context.read<funnel_ads.AdManager>();
        // App-open may only show while splash is still on screen.
        funnelAds.beginSplashWindow();
        _funnelColdStart = funnelAds.runColdStartAppOpen();
      } else {
        unawaited(
          AdManager.instance.startDuringSplash(bannerWidth: bannerWidth),
        );
      }
      await precacheImage(const AssetImage(_iconAsset), context);
      if (mounted) _run();
    });
  }

  Future<void> _run() async {
    if (_started) return;
    _started = true;

    final game = context.read<GameController>();
    final anims = context.read<AnimationManager>();

    final boot = game.loading
        ? game.bootstrap()
        : Future.wait([game.audio.preload(), anims.preload()]);

    if (_reduceMotion) {
      _intro.value = 1;
    } else {
      await _intro.forward();
    }
    if (!mounted) return;
    if (!_reduceMotion) _pulse.repeat(reverse: true);

    await Future.wait([
      boot,
      Future<void>.delayed(Duration(milliseconds: _reduceMotion ? 200 : 900)),
    ]);
    if (!mounted) return;

    await Future<void>.delayed(Duration(milliseconds: _reduceMotion ? 0 : 280));
    if (!mounted) return;

    final l10n = AppLocalizations.of(context);
    await QuickActionsService.updateTitles(
      continueTitle: l10n.continueShortcut,
      streakTitle: l10n.streakShortcut,
    );
    if (game.settings.streakRemindersEnabled) {
      unawaited(
        NotificationService.scheduleDailyStreakReminder(
          title: l10n.streakNotifTitle,
          body: l10n.streakNotifBody,
          channelName: l10n.streakNotifChannel,
        ),
      );
    }
    if (!mounted) return;

    _pulse.stop();

    // Finish cold-start app-open while still on splash (before music / navigate)
    // so iOS audio isn't blocked by a full-screen ad mid-play().
    final coldStart = _funnelColdStart;
    if (coldStart != null) {
      await coldStart;
      if (!mounted) return;
      context.read<funnel_ads.AdManager>().endSplashWindow();
    }

    unawaited(game.audio.playMenuMusic());
    if (_reduceMotion) {
      _exit.value = 0;
    } else {
      await _exit.reverse();
    }
    if (!mounted) return;

    final Widget next = _resolveNext(game);

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => next,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: Duration(milliseconds: _reduceMotion ? 120 : 520),
      ),
    );
  }

  Widget _resolveNext(GameController game) {
    final funnel = context.read<funnel_state.AppState>();
    if (funnel.needsOnboarding) {
      return FunnelOnboardingGate(
        buildNext: (context) =>
            SplashScreen.resolvePostFunnel(context.read<GameController>()),
      );
    }
    return SplashScreen.resolvePostFunnel(game);
  }

  @override
  void dispose() {
    _intro.dispose();
    _pulse.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: FadeTransition(
        opacity: _exit,
        child: AnimatedBuilder(
          animation: Listenable.merge([_intro, _pulse]),
          builder: (context, _) {
            final breathe = _reduceMotion
                ? 1.0
                : 1 + 0.018 * math.sin(_pulse.value * math.pi);
            final glowPulse = _reduceMotion ? 1.0 : 0.55 + 0.45 * _pulse.value;

            return DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFFE8DE),
                    AppColors.background,
                    Color(0xFFD7F0FF),
                  ],
                  stops: [0.0, 0.48, 1.0],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -80,
                    left: -60,
                    child: _GlowOrb(
                      diameter: 220,
                      color: const Color(
                        0xFFFFAB91,
                      ).withValues(alpha: 0.22 * _glow.value * glowPulse),
                    ),
                  ),
                  Positioned(
                    bottom: -40,
                    right: -50,
                    child: _GlowOrb(
                      diameter: 260,
                      color: AppColors.footerBlue.withValues(
                        alpha: 0.28 * _glow.value * glowPulse,
                      ),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.translate(
                          offset: Offset(0, _iconLift.value),
                          child: Opacity(
                            opacity: _iconOpacity.value.clamp(0.0, 1.0),
                            child: Transform.scale(
                              scale: _iconScale.value * breathe,
                              child: _AppIconBadge(
                                asset: _iconAsset,
                                glowStrength: _glow.value * glowPulse,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        SlideTransition(
                          position: _titleSlide,
                          child: Opacity(
                            opacity: _titleOpacity.value.clamp(0.0, 1.0),
                            child: Text(
                              AppConstants.appName,
                              style: AppFonts.style(
                                fontSize: 40,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.6,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Opacity(
                          opacity: _subtitleOpacity.value.clamp(0.0, 1.0),
                          child: Text(
                            l10n.appTagline,
                            style: AppFonts.style(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AppIconBadge extends StatelessWidget {
  const _AppIconBadge({required this.asset, required this.glowStrength});

  final String asset;
  final double glowStrength;

  @override
  Widget build(BuildContext context) {
    const size = 168.0;
    final radius = BorderRadius.circular(size * 0.2237);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF7BC4F5,
            ).withValues(alpha: 0.28 * glowStrength),
            blurRadius: 36,
            spreadRadius: 2,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12 * glowStrength),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Image.asset(
          asset,
          width: size,
          height: size,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.diameter, required this.color});

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      ),
    );
  }
}
