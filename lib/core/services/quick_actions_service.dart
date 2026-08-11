import 'package:flutter/foundation.dart';
import 'package:quick_actions/quick_actions.dart';

import '../constants/app_constants.dart';

/// Home-screen quick actions: Continue puzzle / Daily streak.
abstract final class QuickActionsService {
  static const continueRoute = 'continue';
  static const streakRoute = 'streak';

  static String? pendingRoute;
  static final QuickActions _actions = QuickActions();
  static bool _initialized = false;

  static Future<void> init({
    void Function(String route)? onAction,
    String continueTitle = 'Continue',
    String streakTitle = 'Daily Streak',
  }) async {
    try {
      if (!_initialized) {
        await _actions.initialize((type) {
          final route = switch (type) {
            AppConstants.quickActionContinue => continueRoute,
            AppConstants.quickActionStreak => streakRoute,
            _ => null,
          };
          if (route == null) return;
          pendingRoute = route;
          onAction?.call(route);
        });
        _initialized = true;
      }
      await updateTitles(
        continueTitle: continueTitle,
        streakTitle: streakTitle,
      );
    } catch (e, st) {
      debugPrint('QuickActionsService.init failed: $e\n$st');
    }
  }

  static Future<void> updateTitles({
    required String continueTitle,
    required String streakTitle,
  }) async {
    try {
      await _actions.setShortcutItems([
        ShortcutItem(
          type: AppConstants.quickActionContinue,
          localizedTitle: continueTitle,
          icon: 'shortcut_continue',
        ),
        ShortcutItem(
          type: AppConstants.quickActionStreak,
          localizedTitle: streakTitle,
          icon: 'shortcut_streak',
        ),
      ]);
    } catch (e, st) {
      debugPrint('QuickActionsService.updateTitles failed: $e\n$st');
    }
  }

  /// Consume and clear any pending deep route from a quick action.
  static String? takePendingRoute() {
    final route = pendingRoute;
    pendingRoute = null;
    return route;
  }
}
