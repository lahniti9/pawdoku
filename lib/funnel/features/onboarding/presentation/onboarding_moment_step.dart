import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/rbx_colors.dart';
import '../data/onboarding_moments.dart';

/// Full-bleed animated bridge between questionnaire steps.
class OnboardingMomentStep extends StatefulWidget {
  const OnboardingMomentStep({
    super.key,
    required this.moment,
    required this.canContinue,
  });

  final OnboardingMoment moment;
  final bool canContinue;

  @override
  State<OnboardingMomentStep> createState() => _OnboardingMomentStepState();
}

class _OnboardingMomentStepState extends State<OnboardingMomentStep>
    with TickerProviderStateMixin {
  late final AnimationController _enter;
  late final AnimationController _float;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _enter.dispose();
    _float.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.rbx;
    final curved = CurvedAnimation(parent: _enter, curve: Curves.easeOutCubic);

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(curved),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            ..._floatingDecor(colors),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(flex: 1),
                ScaleTransition(
                  scale: Tween<double>(begin: 0.92, end: 1).animate(
                    CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                  ),
                  child: SizedBox(
                    height: 200,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Lottie.asset(
                          widget.moment.lottieAsset,
                          fit: BoxFit.contain,
                          repeat: true,
                        ),
                        if (widget.moment.secondaryLottieAsset != null)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Opacity(
                                opacity: 0.85,
                                child: Lottie.asset(
                                  widget.moment.secondaryLottieAsset!,
                                  fit: BoxFit.contain,
                                  repeat: true,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.moment.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    height: 1.15,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.moment.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 28),
                _MiniBoardPreview(pulse: _pulse),
                const Spacer(flex: 2),
                AnimatedOpacity(
                  opacity: widget.canContinue ? 1 : 0.55,
                  duration: const Duration(milliseconds: 280),
                  child: Text(
                    widget.canContinue
                        ? 'Tap continue when you are ready'
                        : 'Warming up your board…',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.textMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _floatingDecor(RbxColors colors) {
    const assets = [
      'assets/images/win_cat_trumpet.png',
      'assets/images/pawdoku_app_icon_1024.png',
      'assets/images/lose_cat_sad.png',
    ];
    final specs = <(double, double, double, int)>[
      (0.02, 0.08, 56, 0),
      (0.78, 0.04, 48, 1),
      (0.84, 0.42, 44, 2),
      (0.05, 0.48, 40, 0),
    ];
    return [
      for (final s in specs)
        AnimatedBuilder(
          animation: _float,
          builder: (context, child) {
            final t = _float.value;
            final bob = math.sin((t + s.$4 * 0.2) * math.pi) * 10;
            final spin = (t - 0.5) * 0.12;
            return Positioned(
              left: MediaQuery.sizeOf(context).width * s.$1 - 20,
              top: MediaQuery.sizeOf(context).height * s.$2 + bob,
              child: Transform.rotate(
                angle: spin,
                child: child,
              ),
            );
          },
          child: Opacity(
            opacity: 0.22,
            child: Image.asset(
              assets[s.$4 % assets.length],
              width: s.$3,
              height: s.$3,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
    ];
  }
}

/// Tiny animated 2×2 color board motif (Pawdoku regions).
class _MiniBoardPreview extends StatelessWidget {
  const _MiniBoardPreview({required this.pulse});

  final Animation<double> pulse;

  static const _cells = [
    Color(0xFF7EC8C4),
    Color(0xFFF4A261),
    Color(0xFFE8A0BF),
    Color(0xFFA8D5A2),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulse,
      builder: (context, _) {
        final lift = 1 + (pulse.value * 0.03);
        return Transform.scale(
          scale: lift,
          child: Center(
            child: Container(
              width: 132,
              height: 132,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: context.rbx.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.12),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: GridView.count(
                crossAxisCount: 2,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                children: [
                  for (var i = 0; i < 4; i++)
                    Container(
                      decoration: BoxDecoration(
                        color: _cells[i],
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: Opacity(
                        opacity: ((pulse.value * 4).floor() % 4) == i ? 1 : 0,
                        child: const Icon(
                          Icons.pets_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
