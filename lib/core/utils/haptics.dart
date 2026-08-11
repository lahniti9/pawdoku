import 'dart:async';

import 'package:flutter/services.dart';

/// Thin wrapper around platform haptics with a global enable switch.
abstract final class AppHaptics {
  static bool enabled = true;

  /// Fire-and-forget — preferred during gameplay so UI never waits on haptics.
  static void light() {
    if (!enabled) return;
    HapticFeedback.lightImpact();
  }

  static void medium() {
    if (!enabled) return;
    HapticFeedback.mediumImpact();
  }

  static void heavy() {
    if (!enabled) return;
    HapticFeedback.heavyImpact();
  }

  static void selection() {
    if (!enabled) return;
    HapticFeedback.selectionClick();
  }

  static void success() {
    if (!enabled) return;
    HapticFeedback.selectionClick();
    HapticFeedback.lightImpact();
  }

  static void notificationSuccess() {
    if (!enabled) return;
    HapticFeedback.selectionClick();
  }

  /// Soft win flourish — light then medium (matches iOS success cadence).
  static void win() {
    if (!enabled) return;
    HapticFeedback.lightImpact();
    Future<void>.delayed(const Duration(milliseconds: 40), () {
      if (!enabled) return;
      HapticFeedback.mediumImpact();
    });
  }

  static void error() {
    if (!enabled) return;
    HapticFeedback.heavyImpact();
  }
}
