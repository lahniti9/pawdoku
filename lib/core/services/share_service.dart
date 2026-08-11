import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

/// Shares win celebration text via the system share sheet.
abstract final class ShareService {
  static Future<void> shareWin({
    required String text,
  }) async {
    try {
      await Share.share(text);
    } catch (e, st) {
      debugPrint('ShareService.shareWin failed: $e\n$st');
    }
  }
}
