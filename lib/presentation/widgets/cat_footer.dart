import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';

/// Decorative blue cat-ear footer with slogan, matching screenshots.
class CatFooter extends StatelessWidget {
  const CatFooter({
    super.key,
    required this.slogan,
    this.height = 118,
  });

  final String slogan;
  final double height;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final totalHeight = height + bottomInset;

    return SizedBox(
      height: totalHeight,
      width: double.infinity,
      child: CustomPaint(
        painter: _CatFooterPainter(),
        child: Align(
          alignment: Alignment(0, bottomInset > 0 ? -0.05 : 0.2),
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, bottomInset * 0.35),
            child: Text(
              slogan,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.style(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.2,
                shadows: [
                  Shadow(
                    color: AppColors.footerBlueDeep.withValues(alpha: 0.9),
                    blurRadius: 12,
                  ),
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    offset: const Offset(0, 2),
                    blurRadius: 4,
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

class _CatFooterPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.footerBlue
      ..style = PaintingStyle.fill;

    final path = Path();
    final earW = size.width * 0.055;
    final earH = size.height * 0.28;
    final centerX = size.width / 2;
    final topY = size.height * 0.22;

    path.moveTo(0, size.height);
    path.lineTo(0, topY + 18);

    // Left curve up to left ear
    path.quadraticBezierTo(
      size.width * 0.25,
      topY - 4,
      centerX - earW * 2.2,
      topY,
    );

    // Left ear
    path.lineTo(centerX - earW * 1.15, topY - earH);
    path.lineTo(centerX - earW * 0.15, topY);

    // Right ear
    path.lineTo(centerX + earW * 0.15, topY);
    path.lineTo(centerX + earW * 1.15, topY - earH);
    path.lineTo(centerX + earW * 2.2, topY);

    // Right curve down
    path.quadraticBezierTo(
      size.width * 0.75,
      topY - 4,
      size.width,
      topY + 18,
    );
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);

    // Paw print pattern
    final pawPaint = Paint()
      ..color = AppColors.footerPaw.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;

    final rng = math.Random(7);
    for (var i = 0; i < 14; i++) {
      final x = rng.nextDouble() * size.width;
      final y = topY + 28 + rng.nextDouble() * (size.height - topY - 36);
      final s = 7.0 + rng.nextDouble() * 6;
      _drawPaw(canvas, Offset(x, y), s, pawPaint, rng.nextDouble() * 0.6);
    }
  }

  void _drawPaw(
    Canvas canvas,
    Offset center,
    double scale,
    Paint paint,
    double rotation,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    // Main pad
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: scale * 1.3, height: scale),
      paint,
    );
    // Toes
    for (final dx in [-0.7, -0.25, 0.25, 0.7]) {
      canvas.drawCircle(
        Offset(scale * dx, -scale * 0.85),
        scale * 0.28,
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
