import 'package:flutter/material.dart';

/// Global navigation helpers (stubbed — Pawdoku uses its own navigator).
abstract final class AppNavigator {
  static final navigatorKey = GlobalKey<NavigatorState>();

  static String? pendingShortcut;

  static void queueShortcut(String type) {
    pendingShortcut = type;
  }

  static void tryHandlePending() {
    pendingShortcut = null;
  }
}
