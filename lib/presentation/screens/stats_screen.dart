import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/achievements/achievement_catalog.dart';
import '../../core/ads/ad_manager.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/adaptive_icons.dart';
import '../../data/repositories/progress_repository.dart';
import '../../l10n/app_localizations.dart';
import '../providers/game_controller.dart';
import '../widgets/ads/banner_ad_widget.dart';
import '../widgets/circular_icon_button.dart';
import '../widgets/pressable.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<GameController>().progress;
    final l10n = AppLocalizations.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              child: Row(
                children: [
                  CircularIconButton(
                    icon: AdaptiveIcons.back,
                    onPressed: () async {
                      await AdManager.instance.showInterstitialIfAvailable(
                        reason: 'leave_stats',
                      );
                      if (context.mounted) Navigator.pop(context);
                    },
                    tooltip: l10n.back,
                  ),
                  Expanded(
                    child: Text(
                      l10n.statistics,
                      textAlign: TextAlign.center,
                      style: AppFonts.style(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.minTap),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: reduce ? Duration.zero : AppMotion.normal,
                curve: AppMotion.standard,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 10 * (1 - value)),
                      child: child,
                    ),
                  );
                },
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    0,
                    AppSpacing.xl,
                    28,
                  ),
                  children: [
                    _StatsGrid(progress: progress, l10n: l10n),
                    const SizedBox(height: AppSpacing.xxl),
                    Text(
                      l10n.achievements,
                      style: AppFonts.style(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ...AchievementCatalog.all.map(
                      (def) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _AchievementTile(
                          def: def,
                          unlocked: progress.hasAchievement(def.id),
                          l10n: l10n,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.bestScoresTitle,
                      style: AppFonts.style(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ..._bestScoreTiles(progress, l10n),
                  ],
                ),
              ),
            ),
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }

  List<Widget> _bestScoreTiles(PlayerProgress progress, AppLocalizations l10n) {
    final levels = progress.completedLevels.toList()..sort();
    if (levels.isEmpty) {
      return [
        Text(
          '—',
          style: AppFonts.style(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ];
    }
    return [
      for (final level in levels)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: SoftSurface(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: 14,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.levelLabel(level),
                    style: AppFonts.style(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  '${progress.bestScores[level] ?? 0}',
                  style: AppFonts.style(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Text(
                  _formatMmSs(progress.bestTimes[level] ?? 0),
                  style: AppFonts.style(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
    ];
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.progress, required this.l10n});

  final PlayerProgress progress;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final items = <(String, String, IconData, Color)>[
      (
        l10n.wins,
        '${progress.totalWins}',
        AdaptiveIcons.trophy,
        AppColors.fishGold,
      ),
      (
        l10n.losses,
        '${progress.totalLosses}',
        AdaptiveIcons.heart,
        AppColors.heart,
      ),
      (
        l10n.perfects,
        '${progress.perfectClears}',
        AdaptiveIcons.sparkles,
        AppColors.progress,
      ),
      (
        l10n.streak,
        '${progress.bestStreak}',
        AdaptiveIcons.flame,
        const Color(0xFFFF9100),
      ),
      (
        l10n.playTime,
        _formatHhMmSs(progress.totalPlaySeconds),
        AdaptiveIcons.timer,
        AppColors.footerBlueDeep,
      ),
    ];

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (final item in items)
          SizedBox(
            width: (MediaQuery.sizeOf(context).width - 52) / 2,
            child: SoftSurface(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.lg,
                horizontal: AppSpacing.md,
              ),
              child: Column(
                children: [
                  Icon(item.$3, color: item.$4, size: 26),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    item.$2,
                    textAlign: TextAlign.center,
                    style: AppFonts.style(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    item.$1,
                    textAlign: TextAlign.center,
                    style: AppFonts.style(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({
    required this.def,
    required this.unlocked,
    required this.l10n,
  });

  final AchievementDef def;
  final bool unlocked;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final title = unlocked ? _titleFor(def.id, l10n) : l10n.locked;
    final subtitle = unlocked ? _subtitleFor(def.id, l10n) : null;

    return SoftSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 14,
      ),
      child: Row(
        children: [
          Icon(
            unlocked ? AdaptiveIcons.trophy : AdaptiveIcons.lockOutline,
            color: unlocked ? AppColors.fishGold : AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppFonts.style(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: unlocked
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppFonts.style(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _titleFor(String id, AppLocalizations l10n) => switch (id) {
        AchievementCatalog.firstWin => l10n.achFirstWin,
        AchievementCatalog.perfectClear => l10n.achPerfect,
        AchievementCatalog.streak3 => l10n.achStreak3,
        AchievementCatalog.streak7 => l10n.achStreak7,
        AchievementCatalog.levels10 => l10n.achLevels10,
        AchievementCatalog.levels25 => l10n.achLevels25,
        AchievementCatalog.noHintsWin => l10n.achNoHints,
        _ => id,
      };

  static String _subtitleFor(String id, AppLocalizations l10n) => switch (id) {
        AchievementCatalog.firstWin => l10n.achFirstWinSub,
        AchievementCatalog.perfectClear => l10n.achPerfectSub,
        AchievementCatalog.streak3 => l10n.achStreak3Sub,
        AchievementCatalog.streak7 => l10n.achStreak7Sub,
        AchievementCatalog.levels10 => l10n.achLevels10Sub,
        AchievementCatalog.levels25 => l10n.achLevels25Sub,
        AchievementCatalog.noHintsWin => l10n.achNoHintsSub,
        _ => '',
      };
}

String _formatHhMmSs(int totalSeconds) {
  final h = totalSeconds ~/ 3600;
  final m = (totalSeconds % 3600) ~/ 60;
  final s = totalSeconds % 60;
  return '${h.toString().padLeft(2, '0')}:'
      '${m.toString().padLeft(2, '0')}:'
      '${s.toString().padLeft(2, '0')}';
}

String _formatMmSs(int totalSeconds) {
  final m = totalSeconds ~/ 60;
  final s = totalSeconds % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}
