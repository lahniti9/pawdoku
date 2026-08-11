import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ads/ad_manager.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/adaptive_icons.dart';
import '../../core/utils/haptics.dart';
import '../../data/repositories/progress_repository.dart';
import '../../l10n/app_localizations.dart';
import '../providers/game_controller.dart';
import '../widgets/ads/banner_ad_widget.dart';
import '../widgets/cat_face_icon.dart';
import '../widgets/cat_footer.dart';
import '../widgets/circular_icon_button.dart';
import '../widgets/effects/animation_host.dart';
import '../widgets/pressable.dart';
import 'daily_streak_screen.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: AppMotion.slow,
    )..forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<GameController>().enterMenu();
      // Cold-start app open only from the main menu (not mid-onboarding).
      unawaited(AdManager.instance.onColdStartReady());
    });
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameController>();
    final l10n = AppLocalizations.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final enter = reduce
        ? const AlwaysStoppedAnimation(1.0)
        : CurvedAnimation(parent: _enter, curve: AppMotion.standard);

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pagePadding,
                ),
                child: FadeTransition(
                  opacity: enter,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.04),
                      end: Offset.zero,
                    ).animate(enter),
                    child: Column(
                      children: [
                        const SizedBox(height: AppSpacing.md),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularIconButton(
                                icon: AdaptiveIcons.chart,
                                tooltip: l10n.statistics,
                                onPressed: () {
                                  game.audio.button();
                                  Navigator.of(context).push(
                                    FadeSlidePageRoute(
                                      page: const StatsScreen(),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              CircularIconButton(
                                icon: AdaptiveIcons.settings,
                                tooltip: l10n.settings,
                                onPressed: () {
                                  game.audio.button();
                                  Navigator.of(context).push(
                                    FadeSlidePageRoute(
                                      page: const SettingsScreen(),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const Spacer(flex: 2),
                        const CatFaceIcon(size: 104, glow: true),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          l10n.appName,
                          style: AppFonts.style(
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.8,
                            height: 1.05,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.appTagline,
                          style: AppFonts.style(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                            letterSpacing: -0.1,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        _StatRow(progress: game.progress),
                        const Spacer(flex: 3),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              AppHaptics.medium();
                              await game.audio.button();
                              final session = game.activeSession;
                              final level = session?.level ??
                                  game.progress.lastPlayedLevel.clamp(
                                    1,
                                    game.progress.highestUnlocked,
                                  );
                              if (!context.mounted) return;
                              await AdManager.instance.showInterstitialIfAvailable(
                                reason: 'home_play',
                              );
                              if (!context.mounted) return;
                              await Navigator.of(context).push(
                                FadeSlidePageRoute(
                                  page: GameScreen(level: level),
                                ),
                              );
                              if (context.mounted) {
                                await game.enterMenu();
                              }
                            },
                            child: Text(
                              game.hasActiveSession
                                  ? l10n.resumePuzzle
                                  : game.progress.highestUnlocked <= 1 &&
                                          game.progress.completedLevels.isEmpty
                                      ? l10n.play
                                      : l10n.continueLevel(
                                          game.progress.lastPlayedLevel.clamp(
                                            1,
                                            game.progress.highestUnlocked,
                                          ),
                                        ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () async {
                              AppHaptics.selection();
                              await game.audio.button();
                              if (!context.mounted) return;
                              await Navigator.of(context).push(
                                FadeSlidePageRoute(
                                  page: const LevelSelectScreen(),
                                ),
                              );
                              if (context.mounted) {
                                await game.enterMenu();
                              }
                            },
                            child: Text(l10n.levels),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        // Banner below CTAs with ≥16px gap — accidental-click safe.
                        const BannerAdWidget(),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Edge-to-edge — extends under home indicator so no cream gap.
          CatFooter(slogan: l10n.cuteAndFun),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.progress});

  final PlayerProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: _MiniStat(
            label: l10n.cleared,
            value: '${progress.completedLevels.length}',
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _MiniStat(
            label: l10n.streak,
            value: '${progress.currentStreak}',
            onTap: () {
              AppHaptics.selection();
              Navigator.of(context).push(
                FadeSlidePageRoute(page: const DailyStreakScreen()),
              );
            },
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _MiniStat(
            label: l10n.wins,
            value: '${progress.totalWins}',
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SoftSurface(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 16),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Column(
        children: [
          Text(
            value,
            style: AppFonts.style(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.1,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppFonts.style(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
