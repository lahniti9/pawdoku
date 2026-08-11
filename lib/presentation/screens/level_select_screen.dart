import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ads/ad_manager.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/adaptive_icons.dart';
import '../../core/utils/haptics.dart';
import '../../domain/models/game_models.dart';
import '../../l10n/app_localizations.dart';
import '../providers/game_controller.dart';
import '../widgets/ads/banner_ad_widget.dart';
import '../widgets/circular_icon_button.dart';
import '../widgets/effects/animation_host.dart';
import '../widgets/pressable.dart';
import 'game_screen.dart';

class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key});

  Future<void> _openLevel(BuildContext context, int level) async {
    final game = context.read<GameController>();
    AppHaptics.selection();
    await game.audio.button();
    if (!context.mounted) return;
    await AdManager.instance.showInterstitialIfAvailable(reason: 'open_level');
    if (!context.mounted) return;
    await Navigator.of(context).push(
      FadeSlidePageRoute(page: GameScreen(level: level)),
    );
    if (context.mounted) {
      await game.enterMenu();
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameController>();
    final progress = game.progress;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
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
                    onPressed: () {
                      AppHaptics.selection();
                      Navigator.pop(context);
                    },
                    tooltip: l10n.back,
                  ),
                  Expanded(
                    child: Text(
                      l10n.levels,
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
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: SoftSurface(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                child: Text(
                  l10n.levelsClearedCount(
                    progress.completedLevels.length,
                    game.totalLevels,
                  ),
                  textAlign: TextAlign.center,
                  style: AppFonts.style(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: MediaQuery.sizeOf(context).width >= 700
                      ? 8
                      : MediaQuery.sizeOf(context).width >= 420
                          ? 6
                          : 5,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemCount: game.totalLevels,
                itemBuilder: (context, index) {
                  final level = index + 1;
                  final unlocked = progress.isUnlocked(level);
                  final completed = progress.isCompleted(level);
                  final difficulty = game.difficultyFor(level);
                  final bestScore = progress.bestScores[level];
                  final bestTime = progress.bestTimes[level];

                  final cell = _LevelCell(
                    level: level,
                    unlocked: unlocked,
                    completed: completed,
                    difficulty: difficulty,
                    onTap: unlocked ? () => _openLevel(context, level) : null,
                  );

                  final labeled = Semantics(
                    button: true,
                    enabled: unlocked,
                    label: unlocked
                        ? l10n.levelLabel(level)
                        : '${l10n.levelLabel(level)}, ${l10n.locked}',
                    child: cell,
                  );

                  if (!unlocked) return labeled;

                  final isApple = !kIsWeb &&
                      (defaultTargetPlatform == TargetPlatform.iOS ||
                          defaultTargetPlatform == TargetPlatform.macOS);

                  if (isApple) {
                    return CupertinoContextMenu.builder(
                      actions: [
                        CupertinoContextMenuAction(
                          onPressed: () {
                            Navigator.of(context, rootNavigator: true).pop();
                            _openLevel(context, level);
                          },
                          trailingIcon: AdaptiveIcons.play,
                          child: Text(l10n.play),
                        ),
                        if (bestScore != null)
                          CupertinoContextMenuAction(
                            onPressed: () {
                              Navigator.of(context, rootNavigator: true).pop();
                            },
                            child: Text(l10n.scoreStat(bestScore)),
                          ),
                        if (bestTime != null)
                          CupertinoContextMenuAction(
                            onPressed: () {
                              Navigator.of(context, rootNavigator: true).pop();
                            },
                            child: Text(
                              l10n.timeStat(_formatTime(bestTime)),
                            ),
                          ),
                      ],
                      builder: (context, animation) => labeled,
                    );
                  }

                  return GestureDetector(
                    onLongPressStart: (details) async {
                      AppHaptics.selection();
                      final items = <PopupMenuEntry<String>>[
                        PopupMenuItem(
                          value: 'play',
                          child: Text(l10n.play),
                        ),
                        if (bestScore != null)
                          PopupMenuItem(
                            value: 'score',
                            child: Text(l10n.scoreStat(bestScore)),
                          ),
                        if (bestTime != null)
                          PopupMenuItem(
                            value: 'time',
                            child: Text(l10n.timeStat(_formatTime(bestTime))),
                          ),
                      ];
                      final selected = await showMenu<String>(
                        context: context,
                        position: RelativeRect.fromLTRB(
                          details.globalPosition.dx,
                          details.globalPosition.dy,
                          details.globalPosition.dx,
                          details.globalPosition.dy,
                        ),
                        items: items,
                      );
                      if (selected == 'play' && context.mounted) {
                        await _openLevel(context, level);
                      }
                    },
                    child: labeled,
                  );
                },
              ),
            ),
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }

  static String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

class _LevelCell extends StatelessWidget {
  const _LevelCell({
    required this.level,
    required this.unlocked,
    required this.completed,
    required this.difficulty,
    this.onTap,
  });

  final int level;
  final bool unlocked;
  final bool completed;
  final Difficulty difficulty;
  final VoidCallback? onTap;

  Color get _tint {
    if (!unlocked) return AppColors.surfaceMuted;
    return switch (difficulty) {
      Difficulty.easy => const Color(0xFFC5E1A5),
      Difficulty.medium => const Color(0xFFFFE082),
      Difficulty.hard => const Color(0xFFFFAB91),
      Difficulty.expert => const Color(0xFFCE93D8),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Pressable(
      enabled: unlocked,
      onPressed: onTap,
      scale: AppMotion.softPressScale,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.standard,
        decoration: BoxDecoration(
          color: _tint,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Stack(
          children: [
            Center(
              child: unlocked
                  ? Text(
                      '$level',
                      style: AppFonts.style(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    )
                  : Icon(
                      AdaptiveIcons.lock,
                      size: 18,
                      color: AppColors.textSecondary.withValues(alpha: 0.55),
                    ),
            ),
            if (completed)
              Positioned(
                right: 5,
                top: 5,
                child: Icon(
                  AdaptiveIcons.checkCircle,
                  size: 14,
                  color: AppColors.progress,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
