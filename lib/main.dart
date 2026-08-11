import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'funnel/core/ads/ad_manager.dart' as funnel_ads;
import 'funnel/core/storage/app_state.dart' as funnel_state;

Future<void> main() async {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exceptionAsString()}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught platform error: $error\n$stack');
    return true;
  };

  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await configureSystemUi();

      final prefs = await SharedPreferences.getInstance();
      final funnelAppState = funnel_state.AppState(prefs);
      await funnelAppState.load();

      final funnelAdManager = funnel_ads.AdManager();
      await funnelAdManager.bootstrap();
      funnelAdManager.setPremium(false);

      final controller = await createController();
      runApp(
        PawdokuApp(
          controller: controller,
          funnelState: funnelAppState,
          funnelAds: funnelAdManager,
        ),
      );
    },
    (error, stack) {
      debugPrint('Zone error: $error\n$stack');
    },
  );
}
