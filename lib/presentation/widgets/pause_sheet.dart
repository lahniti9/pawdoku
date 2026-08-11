import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/haptics.dart';
import '../../l10n/app_localizations.dart';
import '../providers/game_controller.dart';
import 'pressable.dart';

/// In-game pause sheet: Resume / Restart / Home.
Future<void> showPauseSheet(
  BuildContext context, {
  required VoidCallback onHome,
}) {
  final game = context.read<GameController>();
  AppHaptics.selection();

  if (Platform.isIOS) {
    return showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx);
        return CupertinoActionSheet(
          title: Text(l10n.paused),
          actions: [
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(ctx);
                game.resumeGame();
              },
              child: Text(l10n.resume),
            ),
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.pop(ctx);
                game.restartLevel();
              },
              child: Text(l10n.restart),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(ctx);
              onHome();
            },
            child: Text(l10n.home),
          ),
        );
      },
    );
  }

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration: AppMotion.fast + const Duration(milliseconds: 80),
    pageBuilder: (ctx, animation, secondary) {
      return const SizedBox.shrink();
    },
    transitionBuilder: (ctx, animation, secondary, child) {
      final reduce = MediaQuery.disableAnimationsOf(ctx);
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.standard,
      );
      final body = _PauseSheetBody(
        onResume: () {
          Navigator.pop(ctx);
          game.resumeGame();
        },
        onRestart: () {
          Navigator.pop(ctx);
          game.restartLevel();
        },
        onHome: () {
          Navigator.pop(ctx);
          onHome();
        },
      );
      if (reduce) return body;
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: body,
        ),
      );
    },
  );
}

class _PauseSheetBody extends StatelessWidget {
  const _PauseSheetBody({
    required this.onResume,
    required this.onRestart,
    required this.onHome,
  });

  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: MediaQuery.sizeOf(context).width * 0.82,
          child: SoftSurface(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xxl,
              28,
              AppSpacing.xxl,
              AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.paused,
                  style: AppFonts.style(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onResume,
                    child: Text(l10n.resume),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onRestart,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.borderSoft),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusPill),
                      ),
                    ),
                    child: Text(
                      l10n.restart,
                      style: AppFonts.style(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onHome,
                  child: Text(
                    l10n.home,
                    style: AppFonts.style(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
