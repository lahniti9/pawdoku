import 'dart:async';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Requests App Tracking Transparency only when iOS will show the system dialog.
///
/// Apple requires the app to be in an active / resumed state. Calling ATT before
/// [runApp] or before the first frame fails silently and leads to Guideline 2.1
/// rejections ("ATT framework present but prompt never appeared").
abstract final class AttHelper {
  static bool _requestedThisProcess = false;

  /// Shows the ATT prompt when status is [TrackingStatus.notDetermined].
  ///
  /// Safe to call from splash after the first frame. No-ops on non-iOS and
  /// when already determined / already requested this process.
  static Future<TrackingStatus> requestIfNeeded() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return TrackingStatus.notSupported;
    }

    if (_requestedThisProcess) {
      try {
        return await AppTrackingTransparency.trackingAuthorizationStatus;
      } catch (_) {
        return TrackingStatus.notDetermined;
      }
    }
    _requestedThisProcess = true;

    try {
      var status = await AppTrackingTransparency.trackingAuthorizationStatus;
      debugPrint('ATT current status=$status');
      if (status != TrackingStatus.notDetermined) return status;

      await _waitUntilResumed();
      // Let splash layout settle so the system alert is not stacked behind UI.
      await Future<void>.delayed(const Duration(milliseconds: 500));

      status = await AppTrackingTransparency.trackingAuthorizationStatus;
      if (status != TrackingStatus.notDetermined) return status;

      final result =
          await AppTrackingTransparency.requestTrackingAuthorization();
      debugPrint('ATT result=$result');
      return result;
    } catch (e, st) {
      debugPrint('ATT request failed: $e\n$st');
      return TrackingStatus.notDetermined;
    }
  }

  static Future<void> _waitUntilResumed() async {
    final binding = WidgetsBinding.instance;
    if (binding.lifecycleState == AppLifecycleState.resumed) return;

    final completer = Completer<void>();
    late final _ResumeObserver observer;
    observer = _ResumeObserver(() {
      if (!completer.isCompleted) completer.complete();
      binding.removeObserver(observer);
    });
    binding.addObserver(observer);

    if (binding.lifecycleState == AppLifecycleState.resumed &&
        !completer.isCompleted) {
      completer.complete();
      binding.removeObserver(observer);
    }

    await completer.future.timeout(
      const Duration(seconds: 8),
      onTimeout: () {
        binding.removeObserver(observer);
      },
    );
  }
}

class _ResumeObserver with WidgetsBindingObserver {
  _ResumeObserver(this.onResumed);

  final VoidCallback onResumed;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) onResumed();
  }
}
