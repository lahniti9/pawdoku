import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Idle motion for transparent celebration mascots (bob + sway + soft scale).
class AnimatedMascot extends StatefulWidget {
  const AnimatedMascot({
    super.key,
    required this.asset,
    this.height = 260,
    this.kind = MascotMotionKind.celebrate,
  });

  final String asset;
  final double height;
  final MascotMotionKind kind;

  @override
  State<AnimatedMascot> createState() => _AnimatedMascotState();
}

enum MascotMotionKind { celebrate, sad }

class _AnimatedMascotState extends State<AnimatedMascot>
    with TickerProviderStateMixin {
  late final AnimationController _idle;
  late final AnimationController _sparkle;

  @override
  void initState() {
    super.initState();
    _idle = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: widget.kind == MascotMotionKind.celebrate ? 1400 : 2000,
      ),
    );
    _sparkle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _idle.value = 0.5;
        _sparkle.value = 0;
      } else {
        _idle.repeat(reverse: true);
        if (widget.kind == MascotMotionKind.celebrate) {
          _sparkle.repeat();
        }
      }
    });
  }

  @override
  void dispose() {
    _idle.dispose();
    _sparkle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      widget.asset,
      height: widget.height,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );

    return SizedBox(
      height: widget.height + 24,
      width: widget.height + 40,
      child: AnimatedBuilder(
        animation: Listenable.merge([_idle, _sparkle]),
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_idle.value);
          final celebrate = widget.kind == MascotMotionKind.celebrate;
          final bob = celebrate
              ? math.sin(t * math.pi) * 12.0
              : math.sin(t * math.pi) * 6.0;
          final sway = celebrate
              ? math.sin(t * math.pi * 2) * 0.055
              : math.sin(t * math.pi) * 0.03;
          final scale = celebrate
              ? 1.0 + 0.04 * math.sin(t * math.pi)
              : 1.0 + 0.022 * math.sin(t * math.pi);

          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (celebrate) ..._notes(widget.height),
              Transform.translate(
                offset: Offset(0, -bob),
                child: Transform.rotate(
                  angle: sway,
                  child: Transform.scale(scale: scale, child: child),
                ),
              ),
            ],
          );
        },
        child: image,
      ),
    );
  }

  List<Widget> _notes(double size) {
    const glyphs = ['♪', '♫', '♩'];
    final positions = <(double, double, double, Color)>[
      (0.72, 0.18, 22, const Color(0xFFFFD54F)),
      (0.82, 0.38, 18, const Color(0xFFFF8A65)),
      (0.12, 0.28, 20, const Color(0xFFFF80AB)),
    ];
    return [
      for (var i = 0; i < positions.length; i++)
        Builder(
          builder: (context) {
            final p = positions[i];
            final phase = (_sparkle.value + i * 0.33) % 1.0;
            final rise = (1 - phase) * 28;
            final opacity = math.sin(phase * math.pi).clamp(0.0, 1.0) * 0.9;
            return Positioned(
              left: size * p.$1,
              top: size * p.$2 - rise,
              child: Opacity(
                opacity: opacity,
                child: Transform.rotate(
                  angle: (phase - 0.5) * 0.6,
                  child: Text(
                    glyphs[i % glyphs.length],
                    style: TextStyle(
                      fontSize: p.$3,
                      color: p.$4,
                      fontWeight: FontWeight.w700,
                      shadows: [
                        Shadow(
                          color: p.$4.withValues(alpha: 0.5),
                          blurRadius: 8,
                        ),
                      ],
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
