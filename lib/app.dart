import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/ads/ad_route_observer.dart';
import 'core/animation/animation_manager.dart';
import 'core/audio/audio_manager.dart';
import 'core/l10n/app_locales.dart';
import 'core/theme/app_theme.dart';
import 'data/levels/level_catalog.dart';
import 'data/repositories/progress_repository.dart';
import 'funnel/core/ads/ad_manager.dart' as funnel_ads;
import 'funnel/core/storage/app_state.dart' as funnel_state;
import 'l10n/app_localizations.dart';
import 'presentation/providers/game_controller.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/widgets/effects/animation_host.dart';

class PawdokuApp extends StatefulWidget {
  const PawdokuApp({
    super.key,
    required this.controller,
    required this.funnelState,
    required this.funnelAds,
  });

  final GameController controller;
  final funnel_state.AppState funnelState;
  final funnel_ads.AdManager funnelAds;

  @override
  State<PawdokuApp> createState() => _PawdokuAppState();
}

class _PawdokuAppState extends State<PawdokuApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<GameController>.value(value: widget.controller),
        ChangeNotifierProvider<AnimationManager>.value(
          value: AnimationManager.instance,
        ),
        ChangeNotifierProvider<funnel_state.AppState>.value(
          value: widget.funnelState,
        ),
        ChangeNotifierProvider<funnel_ads.AdManager>.value(
          value: widget.funnelAds,
        ),
      ],
      // Rebuild MaterialApp only when locale changes — not every game tick.
      child: Selector<GameController, String>(
        selector: (_, game) => game.settings.localeCode,
        builder: (context, localeCode, _) {
          final locale = AppLocales.resolve(localeCode);
          return MaterialApp(
            navigatorKey: _navigatorKey,
            navigatorObservers: [AdRouteObserver.instance],
            title: 'Pawdoku',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              return MediaQuery(
                data: mq.copyWith(
                  textScaler: mq.textScaler.clamp(
                    minScaleFactor: 0.85,
                    maxScaleFactor: 1.35,
                  ),
                ),
                child: AnimationHost(child: child ?? const SizedBox.shrink()),
              );
            },
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}

Future<GameController> createController() async {
  final repository = ProgressRepository();
  final catalog = LevelCatalog();
  final audio = AudioManager.instance;
  final anims = AnimationManager.instance;

  await audio.init();
  unawaitedPreload(audio, anims);

  return GameController(
    catalog: catalog,
    repository: repository,
    audio: audio,
  );
}

void unawaitedPreload(AudioManager audio, AnimationManager anims) {
  audio.preload();
  anims.preload();
}

Future<void> configureSystemUi() async {
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
}
