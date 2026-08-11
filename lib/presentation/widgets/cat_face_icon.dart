import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Tuxedo cat face — opens its eyes, gently tilts/bobs, optional glow.
class CatFaceIcon extends StatefulWidget {
  const CatFaceIcon({
    super.key,
    this.size = 28,
    this.glow = false,
    this.animated = true,
  });

  final double size;
  final bool glow;
  /// Idle blink + head motion. Honors Reduce Motion.
  final bool animated;

  @override
  State<CatFaceIcon> createState() => _CatFaceIconState();
}

class _CatFaceIconState extends State<CatFaceIcon>
    with TickerProviderStateMixin {
  late final AnimationController _idle;
  late final AnimationController _blink;
  late final double _phase;

  @override
  void initState() {
    super.initState();
    _phase = (hashCode % 1000) / 1000.0;
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reduce = MediaQuery.disableAnimationsOf(context);
      if (!widget.animated || reduce) {
        _idle.value = 0.5;
        _blink.value = 0;
        return;
      }
      _idle.repeat(reverse: true);
      _blink.repeat();
    });
  }

  @override
  void dispose() {
    _idle.dispose();
    _blink.dispose();
    super.dispose();
  }

  /// Most of the cycle eyes stay open; brief blink near the end.
  double get _eyeOpen {
    final t = (_blink.value + _phase) % 1.0;
    if (t < 0.82) return 1.0;
    if (t < 0.88) return 1.0 - ((t - 0.82) / 0.06);
    if (t < 0.94) return (t - 0.88) / 0.06;
    return 1.0;
  }

  @override
  Widget build(BuildContext context) {
    final face = AnimatedBuilder(
      animation: Listenable.merge([_idle, _blink]),
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_idle.value);
        final bob = math.sin((t + _phase) * math.pi) * widget.size * 0.04;
        final tilt = math.sin((t + _phase) * math.pi * 2) * 0.08;

        return Transform.translate(
          offset: Offset(0, -bob),
          child: Transform.rotate(
            angle: tilt,
            child: CustomPaint(
              size: Size.square(widget.size),
              painter: _CatFacePainter(eyeOpen: _eyeOpen),
            ),
          ),
        );
      },
    );

    if (!widget.glow) return face;

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.glowSuccess.withValues(alpha: 0.35),
            blurRadius: widget.size * 0.4,
            spreadRadius: widget.size * 0.04,
          ),
        ],
      ),
      child: face,
    );
  }
}

class _CatFacePainter extends CustomPainter {
  _CatFacePainter({required this.eyeOpen});

  /// 0 = closed slits, 1 = wide open.
  final double eyeOpen;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    final black = Paint()..color = const Color(0xFF1A1A1A);
    final white = Paint()..color = Colors.white;
    final nose = Paint()..color = const Color(0xFFFF8A80);
    final blush = Paint()..color = const Color(0xFFFFB0C4).withValues(alpha: 0.55);
    final pupil = Paint()..color = const Color(0xFF111111);
    final shine = Paint()..color = Colors.white;

    // Left ear
    final leftEar = Path()
      ..moveTo(w * 0.10, h * 0.42)
      ..lineTo(w * 0.16, h * 0.02)
      ..lineTo(w * 0.42, h * 0.28)
      ..close();
    canvas.drawPath(leftEar, black);

    // Right ear
    final rightEar = Path()
      ..moveTo(w * 0.90, h * 0.42)
      ..lineTo(w * 0.84, h * 0.02)
      ..lineTo(w * 0.58, h * 0.28)
      ..close();
    canvas.drawPath(rightEar, black);

    // Inner ear pink
    final innerEar = Paint()..color = const Color(0xFFFFCDD2);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.16, h * 0.38)
        ..lineTo(w * 0.20, h * 0.14)
        ..lineTo(w * 0.34, h * 0.30)
        ..close(),
      innerEar,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.84, h * 0.38)
        ..lineTo(w * 0.80, h * 0.14)
        ..lineTo(w * 0.66, h * 0.30)
        ..close(),
      innerEar,
    );

    // Head
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy * 1.08),
        width: w * 0.94,
        height: h * 0.80,
      ),
      black,
    );

    // White muzzle / face blaze
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy * 1.16),
        width: w * 0.66,
        height: h * 0.58,
      ),
      white,
    );

    // Soft blush
    canvas.drawCircle(Offset(cx - w * 0.22, cy * 1.22), w * 0.10, blush);
    canvas.drawCircle(Offset(cx + w * 0.22, cy * 1.22), w * 0.10, blush);

    // Eyes — scale open amount vertically for blink
    final eyeY = cy * 0.92;
    final eyeRx = w * 0.125;
    final eyeRy = w * 0.135 * eyeOpen.clamp(0.05, 1.0);
    final left = Offset(cx - w * 0.18, eyeY);
    final right = Offset(cx + w * 0.18, eyeY);

    if (eyeOpen < 0.15) {
      // Closed line
      final lid = Paint()
        ..color = const Color(0xFF1A1A1A)
        ..strokeWidth = w * 0.045
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(left.dx - eyeRx * 0.7, eyeY),
        Offset(left.dx + eyeRx * 0.7, eyeY),
        lid,
      );
      canvas.drawLine(
        Offset(right.dx - eyeRx * 0.7, eyeY),
        Offset(right.dx + eyeRx * 0.7, eyeY),
        lid,
      );
    } else {
      canvas.drawOval(
        Rect.fromCenter(center: left, width: eyeRx * 2, height: eyeRy * 2),
        white,
      );
      canvas.drawOval(
        Rect.fromCenter(center: right, width: eyeRx * 2, height: eyeRy * 2),
        white,
      );

      // Soft outline
      final outline = Paint()
        ..color = const Color(0xFF1A1A1A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.02;
      canvas.drawOval(
        Rect.fromCenter(center: left, width: eyeRx * 2, height: eyeRy * 2),
        outline,
      );
      canvas.drawOval(
        Rect.fromCenter(center: right, width: eyeRx * 2, height: eyeRy * 2),
        outline,
      );

      final pupilR = eyeRx * 0.58 * eyeOpen.clamp(0.4, 1.0);
      canvas.drawCircle(left, pupilR, pupil);
      canvas.drawCircle(right, pupilR, pupil);

      final shineR = eyeRx * 0.28 * eyeOpen;
      canvas.drawCircle(
        Offset(left.dx + eyeRx * 0.22, eyeY - eyeRy * 0.28),
        shineR,
        shine,
      );
      canvas.drawCircle(
        Offset(right.dx + eyeRx * 0.22, eyeY - eyeRy * 0.28),
        shineR,
        shine,
      );
    }

    // Nose
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy * 1.30),
        width: w * 0.13,
        height: h * 0.085,
      ),
      nose,
    );

    // Tiny smile
    final smile = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.028
      ..strokeCap = StrokeCap.round;
    final smilePath = Path()
      ..moveTo(cx - w * 0.06, cy * 1.42)
      ..quadraticBezierTo(cx, cy * 1.48, cx + w * 0.06, cy * 1.42);
    canvas.drawPath(smilePath, smile);
  }

  @override
  bool shouldRepaint(covariant _CatFacePainter oldDelegate) =>
      oldDelegate.eyeOpen != eyeOpen;
}
