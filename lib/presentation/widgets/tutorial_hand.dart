import 'package:flutter/material.dart';

/// Cartoon hand cursor used during the Level 1 tutorial.
class TutorialHand extends StatelessWidget {
  const TutorialHand({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _HandPainter()),
    );
  }
}

class _HandPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = Colors.white;
    final stroke = Paint()
      ..color = const Color(0xFFE0E0E0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final w = size.width;
    final h = size.height;

    final palm = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.35, w * 0.45, h * 0.5),
      const Radius.circular(14),
    );
    canvas.drawRRect(palm, fill);
    canvas.drawRRect(palm, stroke);

    final finger = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.08, w * 0.2, h * 0.4),
      const Radius.circular(10),
    );
    canvas.drawRRect(finger, fill);
    canvas.drawRRect(finger, stroke);

    final sparkle = Paint()..color = const Color(0xFFFFFDE7);
    _drawSpark(canvas, Offset(w * 0.12, h * 0.18), 5, sparkle);
    _drawSpark(canvas, Offset(w * 0.55, h * 0.1), 4, sparkle);
    _drawSpark(canvas, Offset(w * 0.08, h * 0.42), 3.5, sparkle);
  }

  void _drawSpark(Canvas canvas, Offset c, double s, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - s)
      ..lineTo(c.dx + s * 0.25, c.dy - s * 0.25)
      ..lineTo(c.dx + s, c.dy)
      ..lineTo(c.dx + s * 0.25, c.dy + s * 0.25)
      ..lineTo(c.dx, c.dy + s)
      ..lineTo(c.dx - s * 0.25, c.dy + s * 0.25)
      ..lineTo(c.dx - s, c.dy)
      ..lineTo(c.dx - s * 0.25, c.dy - s * 0.25)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
