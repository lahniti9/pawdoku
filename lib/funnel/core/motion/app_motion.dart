import 'package:flutter/material.dart';

/// Shared motion tokens. Respects Reduce Motion accessibility settings.
abstract final class AppMotion {
  static const Duration instant = Duration.zero;
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration page = Duration(milliseconds: 320);

  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve easeInOut = Curves.easeInOutCubic;
  static const Curve springy = Curves.easeOutBack;

  static bool reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static Duration of(
    BuildContext context, {
    Duration duration = normal,
  }) {
    if (reduceMotion(context)) return instant;
    return duration;
  }

  static Duration stagger(BuildContext context, int index, {int stepMs = 45}) {
    if (reduceMotion(context)) return instant;
    return Duration(milliseconds: (index * stepMs).clamp(0, 360));
  }

  static Curve curve(BuildContext context, [Curve preferred = easeOut]) {
    if (reduceMotion(context)) return Curves.linear;
    return preferred;
  }
}
