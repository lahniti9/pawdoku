import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ads/ad_manager.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/utils/haptics.dart';
import '../../l10n/app_localizations.dart';
import '../providers/game_controller.dart';
import '../widgets/ads/banner_ad_widget.dart';
import '../widgets/cat_face_icon.dart';
import '../widgets/effects/animation_host.dart';
import '../widgets/tutorial/tutorial_kit.dart';
import 'beginner_tutorial_screen.dart';

/// Soft intro shown once before the interactive beginner tutorial.
class TutorialWelcomeScreen extends StatefulWidget {
  const TutorialWelcomeScreen({super.key, this.isFirstLaunch = true});

  final bool isFirstLaunch;

  @override
  State<TutorialWelcomeScreen> createState() => _TutorialWelcomeScreenState();
}

class _TutorialWelcomeScreenState extends State<TutorialWelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..forward();
    // Warm interstitial for the continue natural break.
    AdManager.instance.loadInterstitial();
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_busy) return;
    setState(() => _busy = true);
    AppHaptics.selection();
    context.read<GameController>().audio.tap();

    // Same sparse initial-ad pattern as onboarding language / boost breaks.
    await AdManager.instance.showInterstitialAtNaturalBreak(
      reason: 'tutorial_welcome_continue',
      maxCooldownWait: const Duration(seconds: 4),
      fillWait: const Duration(milliseconds: 1200),
    );
    if (!mounted) return;

    await Navigator.of(context).pushReplacement(
      FadeSlidePageRoute(
        page: BeginnerTutorialScreen(isFirstLaunch: widget.isFirstLaunch),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final curved = CurvedAnimation(parent: _enter, curve: Curves.easeOutCubic);

    return Scaffold(
      backgroundColor: TutorialPalette.cream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.05),
                end: Offset.zero,
              ).animate(curved),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(flex: 2),
                  Center(
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const CatFaceIcon(size: 64),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l10n.tutorialWelcomeTitle,
                    textAlign: TextAlign.center,
                    style: AppFonts.style(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: TutorialPalette.text,
                      letterSpacing: -0.4,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.tutorialWelcomeBody,
                    textAlign: TextAlign.center,
                    style: AppFonts.style(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: TutorialPalette.text.withValues(alpha: 0.78),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _RuleChip(label: l10n.ruleColor),
                  const SizedBox(height: 10),
                  _RuleChip(label: l10n.ruleRowCol),
                  const SizedBox(height: 10),
                  _RuleChip(label: l10n.ruleTouch),
                  const Spacer(flex: 3),
                  TutorialPillButton(
                    label: l10n.tutorialWelcomeCta,
                    onPressed: _busy ? null : _continue,
                  ),
                  // Banner below the primary CTA (≥16px) to avoid accidental taps.
                  const BannerAdWidget(
                    padding: EdgeInsets.fromLTRB(0, 16, 0, 8),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: TutorialPalette.button,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppFonts.style(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: TutorialPalette.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
