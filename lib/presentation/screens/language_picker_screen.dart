import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_locales.dart';
import '../../core/services/quick_actions_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/adaptive_icons.dart';
import '../../l10n/app_localizations.dart';
import '../providers/game_controller.dart';
import '../widgets/circular_icon_button.dart';
import '../widgets/pressable.dart';
import 'daily_streak_screen.dart';
import 'home_screen.dart';
import 'tutorial_welcome_screen.dart';

/// First-launch language selection (also reusable from Settings).
class LanguagePickerScreen extends StatefulWidget {
  const LanguagePickerScreen({
    super.key,
    this.isOnboarding = true,
  });

  /// When true, continues into tutorial / streak / home after confirm.
  final bool isOnboarding;

  @override
  State<LanguagePickerScreen> createState() => _LanguagePickerScreenState();
}

class _LanguagePickerScreenState extends State<LanguagePickerScreen> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    final current = context.read<GameController>().settings.localeCode;
    _selected = AppLocales.byCode(current)?.code ?? 'en';
  }

  Future<void> _confirm() async {
    final game = context.read<GameController>();
    await game.setLocale(_selected, markChosen: true);
    if (!mounted) return;

    final l10n = AppLocalizations.of(context);
    await QuickActionsService.updateTitles(
      continueTitle: l10n.continueShortcut,
      streakTitle: l10n.streakShortcut,
    );
    if (!mounted) return;

    if (!widget.isOnboarding) {
      Navigator.of(context).pop();
      return;
    }

    final Widget next;
    if (!game.progress.hasSeenTutorial) {
      next = const TutorialWelcomeScreen(isFirstLaunch: true);
    } else if (!game.hasCheckedInToday) {
      next = const DailyStreakScreen(isLaunchGate: true);
    } else {
      next = const HomeScreen();
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => next,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: AppMotion.slow,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: DecoratedBox(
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
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!widget.isOnboarding)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: CircularIconButton(
                      icon: AdaptiveIcons.back,
                      onPressed: () => Navigator.pop(context),
                      tooltip: l10n.back,
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.chooseLanguage,
                  textAlign: TextAlign.center,
                  style: AppFonts.style(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs + 2),
                Text(
                  l10n.languageSubtitle,
                  textAlign: TextAlign.center,
                  style: AppFonts.style(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),
                Expanded(
                  child: ListView.separated(
                    itemCount: AppLocales.all.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final option = AppLocales.all[index];
                      final selected = option.code == _selected;
                      return Pressable(
                        onPressed: () async {
                          setState(() => _selected = option.code);
                          // Preview locale immediately while choosing.
                          await context.read<GameController>().setLocale(
                                option.code,
                                markChosen: false,
                              );
                        },
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        child: SoftSurface(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: 14,
                          ),
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          color: selected
                              ? AppColors.accent.withValues(alpha: 0.10)
                              : AppColors.surfaceMuted,
                          child: Row(
                            children: [
                              Text(
                                option.flag,
                                style: const TextStyle(fontSize: 28),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  option.nativeName,
                                  style: AppFonts.style(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (selected)
                                Icon(
                                  AdaptiveIcons.checkCircle,
                                  color: AppColors.accent,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _confirm,
                    child: Text(l10n.confirmLanguage),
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
