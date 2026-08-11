import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../../core/services/share_service.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/utils/adaptive_icons.dart';
import '../../domain/models/game_models.dart';
import '../../l10n/app_localizations.dart';
import 'animated_mascot.dart';

/// Full-screen win celebration matching the reference overlay.
class WinCelebrationOverlay extends StatefulWidget {
  const WinCelebrationOverlay({
    super.key,
    required this.level,
    required this.perfect,
    required this.onPrimary,
    this.nextLevel,
    this.onReplay,
    this.onHome,
    this.result,
  });

  final int level;
  /// When set, primary CTA reads "Level N"; otherwise "Continue".
  final int? nextLevel;
  final bool perfect;
  final VoidCallback onPrimary;
  final VoidCallback? onReplay;
  final VoidCallback? onHome;
  final LevelResult? result;

  @override
  State<WinCelebrationOverlay> createState() => _WinCelebrationOverlayState();
}

class _WinCelebrationOverlayState extends State<WinCelebrationOverlay>
    with TickerProviderStateMixin {
  static const _mascotAsset = 'assets/images/win_cat_trumpet.png';

  late final AnimationController _enter;
  late final AnimationController _burst;
  late final ConfettiController _confetti;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _burst = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _reduceMotion = MediaQuery.disableAnimationsOf(context);
      if (_reduceMotion) {
        _enter.value = 1;
        _burst.value = 1;
      } else {
        _enter.forward();
        _burst.forward();
        _confetti.play();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _enter.dispose();
    _burst.dispose();
    _confetti.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context);
    final result = widget.result;
    final score = result?.score ?? 0;
    final time = result?.formattedTime ?? '0:00';
    await ShareService.shareWin(
      text: l10n.shareWinText(widget.level, score, time),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = widget.result;
    final title = widget.perfect
        ? l10n.surgical
        : [
            l10n.purrfect,
            l10n.brilliant,
            l10n.clawtastic,
            l10n.meowvelous,
          ][widget.level % 4];
    final subtitle = widget.perfect
        ? l10n.precisionZero
        : l10n.crackedLevel(widget.level);
    final buttonLabel = widget.nextLevel != null
        ? l10n.levelLabel(widget.nextLevel!)
        : l10n.continueBtn;

    return Material(
      color: Colors.black.withValues(alpha: 0.72),
      child: SafeArea(
        child: Stack(
          children: [
            if (!_reduceMotion)
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confetti,
                  blastDirectionality: BlastDirectionality.explosive,
                  emissionFrequency: 0.07,
                  numberOfParticles: 16,
                  maxBlastForce: 26,
                  minBlastForce: 10,
                  gravity: 0.18,
                  colors: const [
                    Color(0xFFFF5252),
                    Color(0xFFFF80AB),
                    Color(0xFFFFD54F),
                    Color(0xFFFF8A65),
                    Colors.white,
                  ],
                ),
              ),
            if (!_reduceMotion) ..._fallingConfettiBits(),
            FadeTransition(
              opacity: CurvedAnimation(parent: _enter, curve: Curves.easeOut),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: _enter,
                    curve: Curves.easeOutCubic,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                          tooltip: l10n.share,
                          onPressed: _share,
                          icon: Icon(
                            AdaptiveIcons.share,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                      const Spacer(flex: 2),
                      _StrokedTitle(text: title),
                      const SizedBox(height: 8),
                      Expanded(
                        flex: 7,
                        child: Center(
                          child: AnimatedBuilder(
                            animation: _burst,
                            builder: (context, child) {
                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  Transform.rotate(
                                    angle: _burst.value * math.pi * 2 * 0.08,
                                    child: CustomPaint(
                                      size: const Size(280, 280),
                                      painter: _SunburstPainter(
                                        pulse: 0.85 +
                                            0.15 *
                                                math.sin(
                                                  _burst.value * math.pi * 2,
                                                ),
                                      ),
                                    ),
                                  ),
                                  child!,
                                ],
                              );
                            },
                            child: AnimatedMascot(
                              asset: _mascotAsset,
                              height: 260,
                              kind: MascotMotionKind.celebrate,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: AppFonts.style(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                          color: const Color(0xFFFFD54F),
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      if (result != null) ...[
                        const SizedBox(height: 14),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _StatChip(label: l10n.scoreStat(result.score)),
                            _StatChip(
                              label: l10n.timeStat(result.formattedTime),
                            ),
                          ],
                        ),
                        if (result.isNewBestScore || result.isNewBestTime) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (result.isNewBestScore)
                                _BadgeChip(label: l10n.newBestScore),
                              if (result.isNewBestTime)
                                _BadgeChip(label: l10n.newBestTime),
                            ],
                          ),
                        ],
                      ],
                      const Spacer(flex: 2),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: widget.onPrimary,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF39221),
                            foregroundColor: Colors.white,
                            elevation: 6,
                            shadowColor:
                                const Color(0xFFF39221).withValues(alpha: 0.5),
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(40),
                            ),
                            textStyle: AppFonts.style(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          child: Text(buttonLabel),
                        ),
                      ),
                      if (widget.onReplay != null || widget.onHome != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (widget.onReplay != null)
                              TextButton(
                                onPressed: widget.onReplay,
                                child: Text(
                                  l10n.replay,
                                  style: AppFonts.style(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                            if (widget.onHome != null)
                              TextButton(
                                onPressed: widget.onHome,
                                child: Text(
                                  l10n.home,
                                  style: AppFonts.style(
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _fallingConfettiBits() {
    const bits = [
      (0.12, 0.18, Color(0xFFFF5252), 12.0, 0.4),
      (0.78, 0.22, Color(0xFFFF80AB), 14.0, 0.7),
      (0.22, 0.55, Color(0xFFE53935), 10.0, 1.1),
      (0.85, 0.48, Color(0xFFFF8A80), 11.0, 0.9),
      (0.08, 0.72, Color(0xFFFF4081), 9.0, 1.4),
      (0.9, 0.68, Color(0xFFFFCDD2), 13.0, 0.6),
    ];
    return [
      for (final b in bits)
        AnimatedBuilder(
          animation: _enter,
          builder: (context, _) {
            final drop = 24 * (1 - _enter.value) + b.$5 * 8;
            return Positioned(
              left: MediaQuery.sizeOf(context).width * b.$1,
              top: MediaQuery.sizeOf(context).height * b.$2 + drop,
              child: Transform.rotate(
                angle: b.$1 * math.pi + _enter.value,
                child: Opacity(
                  opacity: 0.85,
                  child: Container(
                    width: b.$4,
                    height: b.$4 * 0.55,
                    decoration: BoxDecoration(
                      color: b.$3,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
    ];
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(
        label,
        style: AppFonts.style(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD54F).withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: const Color(0xFFFFD54F).withValues(alpha: 0.65)),
      ),
      child: Text(
        label,
        style: AppFonts.style(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: const Color(0xFFFFD54F),
        ),
      ),
    );
  }
}

class _StrokedTitle extends StatelessWidget {
  const _StrokedTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final base = AppFonts.style(
      fontSize: 44,
      fontWeight: FontWeight.w900,
      letterSpacing: -0.5,
      height: 1,
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: base.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 8
              ..color = const Color(0xFF5D4037),
          ),
        ),
        Text(
          text,
          textAlign: TextAlign.center,
          style: base.copyWith(
            color: Colors.white,
            shadows: [
              Shadow(
                color: const Color(0xFFFF9800).withValues(alpha: 0.55),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SunburstPainter extends CustomPainter {
  _SunburstPainter({required this.pulse});

  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.48 * pulse;

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF59D).withValues(alpha: 0.95),
          const Color(0xFFFFCA28).withValues(alpha: 0.55),
          const Color(0x00FF9800),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, glow);

    final ray = Paint()
      ..color = const Color(0xFFFFE082).withValues(alpha: 0.55)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 16; i++) {
      final a = i * (math.pi * 2 / 16);
      final inner = r * 0.35;
      final outer = r * 0.92;
      canvas.drawLine(
        c + Offset(math.cos(a) * inner, math.sin(a) * inner),
        c + Offset(math.cos(a) * outer, math.sin(a) * outer),
        ray,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SunburstPainter oldDelegate) =>
      oldDelegate.pulse != pulse;
}
