import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../core/theme/app_fonts.dart';
import 'animated_mascot.dart';

/// Full-screen lose overlay — same energy as [WinCelebrationOverlay], sad edition.
class LoseCelebrationOverlay extends StatefulWidget {
  const LoseCelebrationOverlay({
    super.key,
    required this.level,
    required this.onRetry,
    required this.onHome,
    this.score = 0,
  });

  final int level;
  final int score;
  final VoidCallback onRetry;
  final VoidCallback onHome;

  @override
  State<LoseCelebrationOverlay> createState() => _LoseCelebrationOverlayState();
}

class _LoseCelebrationOverlayState extends State<LoseCelebrationOverlay>
    with TickerProviderStateMixin {
  static const _mascotAsset = 'assets/images/lose_cat_sad.png';

  late final AnimationController _enter;
  late final AnimationController _burst;
  late final AnimationController _shake;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _burst = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..forward();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    )..forward();
  }

  @override
  void dispose() {
    _enter.dispose();
    _burst.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Colors.black.withValues(alpha: 0.72),
      child: SafeArea(
        child: Stack(
          children: [
            ..._floatingMarks(),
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
                      const Spacer(flex: 2),
                      _StrokedTitle(text: l10n.outOfFish),
                      const SizedBox(height: 8),
                      Expanded(
                        flex: 7,
                        child: Center(
                          child: AnimatedBuilder(
                            animation: Listenable.merge([_burst, _shake]),
                            builder: (context, child) {
                              final shake = math.sin(_shake.value * math.pi * 5) *
                                  6 *
                                  (1 - _shake.value);
                              return Transform.translate(
                                offset: Offset(shake, 0),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Transform.rotate(
                                      angle: -_burst.value * math.pi * 2 * 0.06,
                                      child: CustomPaint(
                                        size: const Size(280, 280),
                                        painter: _RedBurstPainter(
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
                                ),
                              );
                            },
                                    child: AnimatedMascot(
                                      asset: _mascotAsset,
                                      height: 260,
                                      kind: MascotMotionKind.sad,
                                    ),
                          ),
                        ),
                      ),
                      Text(
                        l10n.everyMoveCounts,
                        textAlign: TextAlign.center,
                        style: AppFonts.style(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                          color: const Color(0xFFFFCDD2),
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.35),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.levelLabel(widget.level),
                        style: AppFonts.style(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white54,
                        ),
                      ),
                      if (widget.score > 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          l10n.scoreStat(widget.score),
                          style: AppFonts.style(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                      const Spacer(flex: 2),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: widget.onRetry,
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
                          child: Text(l10n.tryAgain),
                        ),
                      ),
                      const SizedBox(height: 8),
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
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _floatingMarks() {
    const bits = [
      (0.14, 0.2, 18.0, 0.3),
      (0.82, 0.24, 22.0, 0.8),
      (0.2, 0.58, 16.0, 1.2),
      (0.88, 0.52, 20.0, 0.5),
      (0.1, 0.74, 14.0, 1.5),
      (0.78, 0.7, 18.0, 0.9),
    ];
    return [
      for (final b in bits)
        AnimatedBuilder(
          animation: _enter,
          builder: (context, _) {
            final drop = 20 * (1 - _enter.value) + b.$4 * 6;
            return Positioned(
              left: MediaQuery.sizeOf(context).width * b.$1,
              top: MediaQuery.sizeOf(context).height * b.$2 + drop,
              child: Opacity(
                opacity: 0.55 + 0.35 * _enter.value,
                child: Transform.rotate(
                  angle: b.$1 * math.pi,
                  child: Text(
                    '✕',
                    style: TextStyle(
                      fontSize: b.$3,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFFF5252).withValues(alpha: 0.85),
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

class _StrokedTitle extends StatelessWidget {
  const _StrokedTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final base = AppFonts.style(
      fontSize: 40,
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
                color: const Color(0xFFE53935).withValues(alpha: 0.55),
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

class _RedBurstPainter extends CustomPainter {
  _RedBurstPainter({required this.pulse});

  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.48 * pulse;

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFCDD2).withValues(alpha: 0.85),
          const Color(0xFFEF5350).withValues(alpha: 0.45),
          const Color(0x00C62828),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, glow);

    final ray = Paint()
      ..color = const Color(0xFFFF8A80).withValues(alpha: 0.5)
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
  bool shouldRepaint(covariant _RedBurstPainter oldDelegate) =>
      oldDelegate.pulse != pulse;
}
