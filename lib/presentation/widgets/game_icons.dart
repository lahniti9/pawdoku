import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Golden fish cracker used for lives.
class FishIcon extends StatelessWidget {
  const FishIcon({
    super.key,
    this.size = 26,
    this.filled = true,
    this.sparkle = false,
  });

  final double size;
  final bool filled;
  final bool sparkle;

  @override
  Widget build(BuildContext context) {
    final fish = CustomPaint(
      size: Size(size * 1.15, size),
      painter: _FishPainter(filled: filled),
    );
    if (!sparkle || !filled) return fish;
    return _SparkleFish(size: size, child: fish);
  }
}

class _SparkleFish extends StatefulWidget {
  const _SparkleFish({required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  State<_SparkleFish> createState() => _SparkleFishState();
}

class _SparkleFishState extends State<_SparkleFish>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            child!,
            Positioned(
              top: -2,
              right: -2,
              child: Opacity(
                opacity: (math.sin(t * math.pi * 2) * 0.5 + 0.5).clamp(0.2, 1),
                child: Icon(
                  Icons.star_rounded,
                  size: widget.size * 0.38,
                  color: const Color(0xFFFFF59D),
                ),
              ),
            ),
            Positioned(
              top: 2,
              left: -4,
              child: Opacity(
                opacity: (math.cos(t * math.pi * 2) * 0.5 + 0.5).clamp(0.15, 0.9),
                child: Icon(
                  Icons.star_rounded,
                  size: widget.size * 0.28,
                  color: const Color(0xFFFFECB3),
                ),
              ),
            ),
          ],
        );
      },
      child: widget.child,
    );
  }
}

class _FishPainter extends CustomPainter {
  _FishPainter({required this.filled});

  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bodyColor = filled ? AppColors.fishGold : AppColors.fishEmpty;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: filled
            ? const [Color(0xFFFFE082), Color(0xFFFFA000), Color(0xFFF57C00)]
            : [AppColors.fishEmpty, AppColors.fishEmpty],
      ).createShader(Offset.zero & size);

    final body = Path()
      ..moveTo(w * 0.12, h * 0.5)
      ..quadraticBezierTo(w * 0.35, h * 0.08, w * 0.68, h * 0.28)
      ..quadraticBezierTo(w * 0.86, h * 0.38, w * 0.88, h * 0.5)
      ..quadraticBezierTo(w * 0.86, h * 0.62, w * 0.68, h * 0.72)
      ..quadraticBezierTo(w * 0.35, h * 0.92, w * 0.12, h * 0.5)
      ..close();
    canvas.drawPath(body, paint);

    final tail = Path()
      ..moveTo(w * 0.12, h * 0.5)
      ..lineTo(w * 0.0, h * 0.22)
      ..lineTo(w * 0.02, h * 0.5)
      ..lineTo(w * 0.0, h * 0.78)
      ..close();
    canvas.drawPath(tail, Paint()..color = bodyColor);

    if (filled) {
      canvas.drawCircle(
        Offset(w * 0.62, h * 0.42),
        w * 0.06,
        Paint()..color = const Color(0xFF5D4037),
      );
      canvas.drawCircle(
        Offset(w * 0.64, h * 0.4),
        w * 0.025,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FishPainter oldDelegate) =>
      oldDelegate.filled != filled;
}

/// Soft 3D lightbulb for the hint button.
class LightbulbIcon extends StatelessWidget {
  const LightbulbIcon({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _BulbPainter(),
    );
  }
}

class _BulbPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final glow = Paint()
      ..color = const Color(0xFFFFF59D).withValues(alpha: 0.55)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(Offset(w * 0.5, h * 0.42), w * 0.38, glow);

    final bulb = Path()
      ..moveTo(w * 0.32, h * 0.48)
      ..quadraticBezierTo(w * 0.28, h * 0.18, w * 0.5, h * 0.12)
      ..quadraticBezierTo(w * 0.72, h * 0.18, w * 0.68, h * 0.48)
      ..quadraticBezierTo(w * 0.68, h * 0.62, w * 0.58, h * 0.68)
      ..lineTo(w * 0.42, h * 0.68)
      ..quadraticBezierTo(w * 0.32, h * 0.62, w * 0.32, h * 0.48)
      ..close();
    canvas.drawPath(
      bulb,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF59D), Color(0xFFFFCA28), Color(0xFFFFA000)],
        ).createShader(Offset.zero & size),
    );

    final base = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.38, h * 0.68, w * 0.24, h * 0.18),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(base, Paint()..color = const Color(0xFFB0BEC5));
    canvas.drawLine(
      Offset(w * 0.4, h * 0.74),
      Offset(w * 0.6, h * 0.74),
      Paint()
        ..color = const Color(0xFF90A4AE)
        ..strokeWidth = 1.2,
    );
    canvas.drawLine(
      Offset(w * 0.4, h * 0.8),
      Offset(w * 0.6, h * 0.8),
      Paint()
        ..color = const Color(0xFF90A4AE)
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Broken heart shown on a mistaken tile.
class BrokenHeartIcon extends StatelessWidget {
  const BrokenHeartIcon({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.heart_broken_rounded,
      size: size,
      color: AppColors.heart,
      shadows: [
        Shadow(
          color: AppColors.heart.withValues(alpha: 0.45),
          blurRadius: 8,
        ),
      ],
    );
  }
}
