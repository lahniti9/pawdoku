import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ads/ad_manager.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/utils/adaptive_icons.dart';
import '../../core/utils/haptics.dart';
import '../../core/utils/streak_calendar.dart';
import '../../l10n/app_localizations.dart';
import '../providers/game_controller.dart';
import '../widgets/ads/banner_ad_widget.dart';
import '../widgets/effects/animation_host.dart';
import '../widgets/streak_art.dart';
import '../widgets/tutorial/tutorial_kit.dart';
import 'home_screen.dart';

/// Daily check-in: tap the sun, then review streak + weekly tracker.
class DailyStreakScreen extends StatefulWidget {
  const DailyStreakScreen({
    super.key,
    this.isLaunchGate = false,
    this.canSkip = false,
    this.afterContinue,
  });

  /// When true (app open), Continue replaces this route with [afterContinue]
  /// or [HomeScreen] by default.
  final bool isLaunchGate;

  /// Show Skip → Home to reduce launch friction.
  final bool canSkip;

  /// Optional destination after Continue when [isLaunchGate] is true.
  final Widget? afterContinue;

  @override
  State<DailyStreakScreen> createState() => _DailyStreakScreenState();
}

class _DailyStreakScreenState extends State<DailyStreakScreen>
    with TickerProviderStateMixin {
  bool _claimed = false;
  late final AnimationController _pulse;
  late final AnimationController _pop;
  late final AnimationController _spin;

  bool get _showSkip => widget.canSkip || widget.isLaunchGate;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(AdManager.instance.onColdStartReady());
      final already = context.read<GameController>().hasCheckedInToday;
      if (already) {
        setState(() {
          _claimed = true;
          _pop.value = 1;
        });
      }
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _pop.dispose();
    _spin.dispose();
    super.dispose();
  }

  Future<void> _onTapSun() async {
    if (_claimed) return;
    final game = context.read<GameController>();
    AppHaptics.success();
    await game.audio.placeCat();
    final fresh = await game.claimDailyCheckIn();
    if (!mounted) return;
    setState(() => _claimed = true);
    await _pop.forward(from: 0);
    if (fresh && mounted) {
      // Brief celebratory bounce already handled by _pop.
    }
  }

  Future<void> _goHome() async {
    await AdManager.instance.showInterstitialIfAvailable(reason: 'streak_done');
    if (!mounted) return;
    if (widget.isLaunchGate) {
      Navigator.of(context).pushReplacement(
        FadeSlidePageRoute(
          page: widget.afterContinue ?? const HomeScreen(),
        ),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  void _continue() => unawaited(_goHome());

  void _skip() => unawaited(_goHome());

  Future<void> _enableReminders() async {
    final game = context.read<GameController>();
    final l10n = AppLocalizations.of(context);
    AppHaptics.selection();
    await game.setStreakReminders(
      true,
      title: l10n.streakNotifTitle,
      body: l10n.streakNotifBody,
      channelName: l10n.streakNotifChannel,
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameController>();
    final progress = game.progress;
    final today = DateTime.now();
    final week = StreakCalendar.weekDays(today);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFFDF6),
              Color(0xFFFFF3E0),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    const Positioned(
                      top: 8,
                      right: 12,
                      child: StreakCalendarWatermark(size: 110),
                    ),
                    if (_showSkip)
                      Positioned(
                        top: 4,
                        left: 8,
                        child: TextButton(
                          onPressed: _skip,
                          child: Text(
                            l10n.skipForNow,
                            style: AppFonts.style(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 420),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeIn,
                        child: _claimed
                            ? _StreakSummary(
                                key: const ValueKey('summary'),
                                streak: progress.currentStreak,
                                best: progress.bestStreak,
                                week: week,
                                checked: progress.checkInDates,
                                pop: _pop,
                                spin: _spin,
                                remindersEnabled:
                                    game.settings.streakRemindersEnabled,
                                onContinue: _continue,
                                onRemindDaily: _enableReminders,
                              )
                            : _TapPrompt(
                                key: const ValueKey('prompt'),
                                pulse: _pulse,
                                spin: _spin,
                                onTap: _onTapSun,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const BannerAdWidget(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TapPrompt extends StatelessWidget {
  const _TapPrompt({
    super.key,
    required this.pulse,
    required this.spin,
    required this.onTap,
  });

  final AnimationController pulse;
  final AnimationController spin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        const Spacer(flex: 2),
        AnimatedBuilder(
          animation: Listenable.merge([pulse, spin]),
          builder: (context, child) {
            final scale = 1 + 0.04 * math.sin(pulse.value * math.pi);
            return Transform.scale(
              scale: scale,
              child: Transform.rotate(
                angle: spin.value * math.pi * 2 * 0.15,
                child: child,
              ),
            );
          },
          child: GestureDetector(
            onTap: onTap,
            child: const StreakSun(size: 210),
          ),
        ),
        const SizedBox(height: 28),
        Text(
          l10n.tapTheSun,
          textAlign: TextAlign.center,
          style: AppFonts.style(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF6D4C41),
            height: 1.25,
          ),
        ),
        const Spacer(flex: 3),
      ],
    );
  }
}

class _StreakSummary extends StatelessWidget {
  const _StreakSummary({
    super.key,
    required this.streak,
    required this.best,
    required this.week,
    required this.checked,
    required this.pop,
    required this.spin,
    required this.remindersEnabled,
    required this.onContinue,
    required this.onRemindDaily,
  });

  final int streak;
  final int best;
  final List<DateTime> week;
  final Set<String> checked;
  final AnimationController pop;
  final AnimationController spin;
  final bool remindersEnabled;
  final VoidCallback onContinue;
  final VoidCallback onRemindDaily;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        const SizedBox(height: 8),
        Text(
          l10n.dailyStreak,
          style: AppFonts.style(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF5D4037),
          ),
        ),
        const Spacer(flex: 1),
        ScaleTransition(
          scale: CurvedAnimation(parent: pop, curve: Curves.easeOutBack),
          child: AnimatedBuilder(
            animation: spin,
            builder: (context, child) {
              return Transform.rotate(
                angle: spin.value * math.pi * 2 * 0.08,
                child: child,
              );
            },
            child: const StreakSun(size: 168),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          '$streak',
          style: AppFonts.style(
            fontSize: 64,
            fontWeight: FontWeight.w800,
            color: const Color(0xFFFF9100),
            height: 1,
          ),
        ),
        Text(
          l10n.currentStreak,
          style: AppFonts.style(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: const Color(0xFFFF9100),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE0D5C8)),
          ),
          child: Text(
            l10n.bestStreak(best),
            style: AppFonts.style(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF6D4C41),
            ),
          ),
        ),
        const Spacer(flex: 1),
        _WeekTracker(week: week, checked: checked),
        const Spacer(flex: 1),
        if (!remindersEnabled) ...[
          TextButton(
            onPressed: onRemindDaily,
            child: Text(
              l10n.remindDaily,
              style: AppFonts.style(
                fontWeight: FontWeight.w700,
                color: AppColors.accent,
              ),
            ),
          ),
          const SizedBox(height: 4),
        ],
        TutorialPillButton(label: l10n.continueBtn, onPressed: onContinue),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _WeekTracker extends StatelessWidget {
  const _WeekTracker({
    required this.week,
    required this.checked,
  });

  final List<DateTime> week;
  final Set<String> checked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final weekLabels = [
      l10n.dayFri,
      l10n.daySat,
      l10n.daySun,
      l10n.dayMon,
      l10n.dayTue,
      l10n.dayWed,
      l10n.dayThu,
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (i) {
        final day = week[i];
        final key = StreakCalendar.encode(day);
        final isChecked = checked.contains(key);
        final isGift = i == 6;
        final label = weekLabels[i];

        return Expanded(
          child: Column(
            children: [
              Text(
                label,
                style: AppFonts.style(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                child: Center(
                  child: isGift
                      ? const StreakGift(size: 38)
                      : AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isChecked
                                ? const Color(0xFFFF9100)
                                : const Color(0xFFE8E0D8),
                          ),
                          child: isChecked
                              ? Icon(
                                  AdaptiveIcons.check,
                                  size: 18,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
