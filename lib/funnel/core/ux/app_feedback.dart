import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../theme/app_colors.dart';

/// Centralized haptics, clipboard, share, and snackbars.
/// Skips haptics when the user prefers reduced motion.
abstract final class AppFeedback {
  static bool _reduceMotion(BuildContext? context) {
    if (context == null) return false;
    return MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  }

  static Future<void> lightTap([BuildContext? context]) async {
    if (_reduceMotion(context)) return;
    await HapticFeedback.lightImpact();
  }

  static Future<void> mediumTap([BuildContext? context]) async {
    if (_reduceMotion(context)) return;
    await HapticFeedback.mediumImpact();
  }

  static Future<void> success([BuildContext? context]) async {
    if (_reduceMotion(context)) return;
    await HapticFeedback.mediumImpact();
  }

  static Future<void> warning([BuildContext? context]) async {
    if (_reduceMotion(context)) return;
    await HapticFeedback.heavyImpact();
  }

  static Future<void> selection([BuildContext? context]) async {
    if (_reduceMotion(context)) return;
    await HapticFeedback.selectionClick();
  }

  static void snack(
    BuildContext context,
    String message, {
    SnackBarAction? action,
    Duration duration = const Duration(seconds: 2),
    IconData? icon,
    Color? iconColor,
  }) {
    final colors = AppColors.of(context);
    final accent = iconColor ?? AppColors.accent;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: colors.cardElevated,
          elevation: 0,
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          duration: duration,
          action: action,
          dismissDirection: DismissDirection.down,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: colors.borderAccent),
          ),
          content: Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: accent),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  static Future<void> copy(
    BuildContext context,
    String text, {
    String confirmation = 'Copied',
  }) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    await lightTap(context);
    if (!context.mounted) return;
    snack(context, confirmation);
  }

  /// iOS requires a non-zero [sharePositionOrigin] for the share sheet popover.
  static Rect _shareOrigin(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize && box.size.width > 0 && box.size.height > 0) {
      return box.localToGlobal(Offset.zero) & box.size;
    }
    final size = MediaQuery.sizeOf(context);
    return Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: 1,
      height: 1,
    );
  }

  static Future<void> shareText(
    BuildContext context,
    String text, {
    String? subject,
  }) async {
    await Share.share(
      text,
      subject: subject,
      sharePositionOrigin: _shareOrigin(context),
    );
  }
}
