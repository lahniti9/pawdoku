import 'package:flutter/material.dart';

/// Shared motion tokens — keep animations short, soft, and 60fps-friendly.
abstract final class AppMotion {
  static const Duration instant = Duration(milliseconds: 120);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 320);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration page = Duration(milliseconds: 400);
  static const Duration pageReverse = Duration(milliseconds: 300);

  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasize = Curves.easeOutBack;
  static const Curve softSpring = Curves.easeOutCubic;

  /// Subtle press scale for buttons / tiles.
  static const double pressScale = 0.96;
  static const double softPressScale = 0.98;
}

/// Spacing + radius tokens aligned with the soft Pawdoku look.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  static const double pagePadding = 24;
  static const double sectionGap = 20;

  static const double radiusSm = 12;
  static const double radiusMd = 16;
  static const double radiusLg = 20;
  static const double radiusXl = 28;
  static const double radiusPill = 40;

  static const double minTap = 44;
}
