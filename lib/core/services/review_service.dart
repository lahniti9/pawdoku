import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/progress_repository.dart';

/// Requests an in-app review after meaningful wins, with a cooldown.
abstract final class ReviewService {
  static const _lastPromptKey = 'review_last_prompt_ms';
  static const _cooldown = Duration(days: 45);

  static final InAppReview _review = InAppReview.instance;

  /// Call after a win only — never on lose.
  static Future<void> maybeRequest({
    required PlayerProgress progress,
    required AppSettings settings,
    required bool perfect,
    required Future<void> Function(AppSettings) saveSettings,
  }) async {
    if (!perfect && progress.totalWins < 3) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final lastMs = prefs.getInt(_lastPromptKey);
      if (lastMs != null) {
        final elapsed = DateTime.now().millisecondsSinceEpoch - lastMs;
        if (elapsed < _cooldown.inMilliseconds) return;
      }

      if (!await _review.isAvailable()) return;

      await prefs.setInt(
        _lastPromptKey,
        DateTime.now().millisecondsSinceEpoch,
      );
      await saveSettings(
        settings.copyWith(reviewPromptCount: settings.reviewPromptCount + 1),
      );
      await _review.requestReview();
    } catch (e, st) {
      debugPrint('ReviewService.maybeRequest failed: $e\n$st');
    }
  }
}
