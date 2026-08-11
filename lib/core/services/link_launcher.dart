import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens https links in-app, or mailto for support.
abstract final class LinkLauncher {
  static Future<bool> open(String url) async {
    try {
      final uri = Uri.parse(url);
      final mode = uri.scheme == 'mailto'
          ? LaunchMode.externalApplication
          : LaunchMode.inAppBrowserView;
      if (await canLaunchUrl(uri)) {
        return launchUrl(uri, mode: mode);
      }
      return launchUrl(uri, mode: mode);
    } catch (e, st) {
      debugPrint('LinkLauncher.open failed: $e\n$st');
      return false;
    }
  }

  static Future<bool> emailSupport(String email, {String? subject}) {
    final params = <String, String>{};
    if (subject != null) params['subject'] = subject;
    final uri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: params.isEmpty ? null : params,
    );
    return open(uri.toString());
  }
}
