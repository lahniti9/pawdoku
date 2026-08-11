import 'package:flutter/foundation.dart';

/// Debug-only AdMob logging (silent in release / profile).
abstract final class AdLogger {
  static void d(String message) {
    if (kDebugMode) debugPrint('[AdMob] $message');
  }

  static void e(String message, [Object? error, StackTrace? stack]) {
    if (kDebugMode) {
      debugPrint('[AdMob][ERROR] $message');
      if (error != null) debugPrint('  $error');
      if (stack != null) debugPrint('$stack');
    }
  }
}
