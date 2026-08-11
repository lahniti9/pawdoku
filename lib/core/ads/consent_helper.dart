import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Shared UMP consent gathering for gameplay + funnel ad managers.
///
/// Important: if AdMob Privacy & messaging has **no consent form** configured,
/// `requestConsentInfoUpdate` fails and `canRequestAds()` can stay `false` on
/// a fresh install — which blocks **all** production ads. In that case we
/// allow requests so limited / non-personalized ads can still serve (ATT still
/// gates IDFA separately).
abstract final class ConsentHelper {
  static bool _attempted = false;
  static bool? _lastResult;

  /// Runs once per process. Safe to call from multiple AdManagers.
  static Future<bool> gather({void Function(String message)? log}) async {
    if (_attempted && _lastResult != null) return _lastResult!;
    _attempted = true;

    void d(String m) {
      log?.call(m);
      if (kDebugMode) debugPrint('[Consent] $m');
    }

    var updateSucceeded = false;
    FormError? updateError;

    try {
      final completer = Completer<void>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          updateSucceeded = true;
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((formError) {
              if (formError != null) {
                d(
                  'Consent form: (${formError.errorCode}) ${formError.message}',
                );
              }
            });
          } catch (e) {
            d('Consent form exception: $e');
          } finally {
            if (!completer.isCompleted) completer.complete();
          }
        },
        (FormError error) {
          updateError = error;
          d(
            'Consent info update failed: (${error.errorCode}) ${error.message}',
          );
          if (!completer.isCompleted) completer.complete();
        },
      );

      await completer.future.timeout(
        const Duration(seconds: 12),
        onTimeout: () => d('Consent gathering timed out'),
      );

      final canRequest = await ConsentInformation.instance.canRequestAds();
      final status = await ConsentInformation.instance.getConsentStatus();
      d('canRequestAds=$canRequest status=$status updateOk=$updateSucceeded');

      if (canRequest) {
        _lastResult = true;
        return true;
      }

      // No UMP message / server misconfig / unknown → do not kill monetization.
      // Respect an explicit "required but not obtained" only when update worked.
      if (!updateSucceeded || updateError != null) {
        d('UMP unavailable — allowing ad requests');
        _lastResult = true;
        return true;
      }

      if (status == ConsentStatus.notRequired ||
          status == ConsentStatus.unknown) {
        d('Consent status $status — allowing ad requests');
        _lastResult = true;
        return true;
      }

      // Consent still required and user has not completed the form.
      d('Ads blocked until consent is obtained');
      _lastResult = false;
      return false;
    } catch (e) {
      d('Consent flow error: $e — allowing ad requests');
      _lastResult = true;
      return true;
    }
  }

  /// Test / debug reset only.
  static void reset() {
    _attempted = false;
    _lastResult = null;
  }
}
