import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_feedback.dart';

/// Opens https links in an in-app browser (SFSafariViewController on iOS).
abstract final class LinkOpener {
  static Future<void> open(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final ok = await launchUrl(
      uri,
      mode: LaunchMode.inAppBrowserView,
    );
    if (!ok && context.mounted) {
      // Fallback to external browser.
      final external = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!external && context.mounted) {
        AppFeedback.snack(context, 'Could not open link.');
      }
    }
  }

  static Future<void> email(
    BuildContext context, {
    required String to,
    String subject = 'Pawdoku Support',
  }) async {
    final uri = Uri(
      scheme: 'mailto',
      path: to,
      query: 'subject=${Uri.encodeComponent(subject)}',
    );
    final ok = await launchUrl(uri);
    if (!ok && context.mounted) {
      AppFeedback.snack(context, 'No mail app available.');
    }
  }
}
