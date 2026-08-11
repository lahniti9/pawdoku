import 'package:flutter/foundation.dart';

/// Debug-only AdMob logging. Silent in release / profile.
abstract final class AdLog {
  static void d(String message) {
    if (kDebugMode) {
      debugPrint('[AdManager] $message');
    }
  }

  static void e(String message, [Object? error]) {
    if (kDebugMode) {
      debugPrint('[AdManager] ERROR $message${_formatError(error)}');
    }
  }

  static String _formatError(Object? error) {
    if (error == null) return '';
    // FormError has errorCode + message but no useful toString().
    try {
      final dynamic e = error;
      final code = e.errorCode;
      final msg = e.message;
      if (code is int && msg is String) {
        return ': ($code) $msg';
      }
    } catch (_) {}
    return ': $error';
  }
}
