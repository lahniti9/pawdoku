import 'package:flutter/material.dart';

/// Soft clay-style sun used on the Daily Streak screens.
class StreakSun extends StatelessWidget {
  const StreakSun({
    super.key,
    this.size = 180,
    this.glow = true,
  });

  final double size;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final sun = CustomPaint(
      size: Size.square(size),
      painter: _SunPainter(),
    );
    if (!glow) return sun;
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFB74D).withValues(alpha: 0.45),
            blurRadius: size * 0.28,
            spreadRadius: size * 0.04,
          ),
        ],
      ),
      child: sun,
    );
  }
}

class _SunPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.28;

    final rayPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFE082), Color(0xFFFFA726)],
      ).createShader(Rect.fromCircle(center: c, radius: size.width * 0.48));

    for (var i = 0; i < 10; i++) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(i * (3.1415926535 * 2 / 10));
      final ray = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, -size.width * 0.34),
          width: size.width * 0.12,
          height: size.width * 0.22,
        ),
        Radius.circular(size.width * 0.06),
      );
      canvas.drawRRect(ray, rayPaint);
      canvas.restore();
    }

    final core = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFF8E1), Color(0xFFFFE082), Color(0xFFFFB74D)],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, core);

    final shine = Paint()..color = Colors.white.withValues(alpha: 0.35);
    canvas.drawCircle(
      c.translate(-r * 0.28, -r * 0.3),
      r * 0.22,
      shine,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Compact 3D-ish gift for the weekly reward day.
class StreakGift extends StatelessWidget {
  const StreakGift({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GiftPainter(),
    );
  }
}

class _GiftPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final box = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.32, w * 0.76, h * 0.56),
      Radius.circular(w * 0.1),
    );
    final boxPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: const [Color(0xFFFFCC80), Color(0xFFFF9800)],
      ).createShader(box.outerRect);
    canvas.drawRRect(box, boxPaint);

    final lid = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.22, w * 0.84, h * 0.18),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(
      lid,
      Paint()..color = const Color(0xFFFFB74D),
    );

    final ribbon = Paint()..color = const Color(0xFFE53935);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.44, h * 0.22, w * 0.12, h * 0.66),
        Radius.circular(w * 0.04),
      ),
      ribbon,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.12, h * 0.46, w * 0.76, h * 0.1),
        Radius.circular(w * 0.04),
      ),
      ribbon,
    );

    // Paw seal
    final seal = Paint()..color = const Color(0xFFFFD54F);
    canvas.drawCircle(Offset(w * 0.5, h * 0.58), w * 0.12, seal);
    final paw = Paint()..color = const Color(0xFF6D4C41);
    canvas.drawCircle(Offset(w * 0.5, h * 0.6), w * 0.045, paw);
    canvas.drawCircle(Offset(w * 0.42, h * 0.54), w * 0.025, paw);
    canvas.drawCircle(Offset(w * 0.5, h * 0.52), w * 0.025, paw);
    canvas.drawCircle(Offset(w * 0.58, h * 0.54), w * 0.025, paw);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Faint calendar watermark in the corner.
class StreakCalendarWatermark extends StatelessWidget {
  const StreakCalendarWatermark({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.14,
      child: CustomPaint(
        size: Size(size, size * 1.1),
        painter: _CalendarPainter(),
      ),
    );
  }
}

class _CalendarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final card = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, size.height * 0.12, size.width, size.height * 0.88),
      Radius.circular(size.width * 0.12),
    );
    canvas.drawRRect(card, Paint()..color = Colors.white);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, size.height * 0.12, size.width, size.height * 0.22),
        Radius.circular(size.width * 0.12),
      ),
      Paint()..color = const Color(0xFFFFCC80),
    );

    final tp = TextPainter(
      text: TextSpan(
        text: '7',
        style: TextStyle(
          fontSize: size.width * 0.55,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF8D6E63),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        (size.width - tp.width) / 2,
        size.height * 0.42,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
