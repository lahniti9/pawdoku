import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import 'animation_assets.dart';

export 'animation_assets.dart' show GameAnimEvent, AnimationAssets;

/// Motion flavor layered on top of Lottie playback.
enum MotionPreset {
  none,
  fade,
  scale,
  bounce,
  fadeScale,
}

/// Active overlay request consumed by [AnimationHost].
class AnimationRequest {
  const AnimationRequest({
    required this.id,
    required this.event,
    this.preset = MotionPreset.fadeScale,
    this.loop = false,
    this.showConfetti = false,
    this.size = 220,
    this.duration,
    this.message,
    this.onCompleted,
  });

  final int id;
  final GameAnimEvent event;
  final MotionPreset preset;
  final bool loop;
  final bool showConfetti;
  final double size;
  final Duration? duration;
  final String? message;
  final VoidCallback? onCompleted;
}

/// Central Lottie cache + overlay controller.
class AnimationManager extends ChangeNotifier {
  AnimationManager._();

  static final AnimationManager instance = AnimationManager._();

  final Map<String, LottieComposition> _compositions = {};
  AnimationRequest? _overlay;
  int _nextId = 0;
  bool _ready = false;

  bool get isReady => _ready;
  AnimationRequest? get overlay => _overlay;
  bool get hasOverlay => _overlay != null;

  LottieComposition? compositionFor(String assetPath) =>
      _compositions[assetPath];

  Future<void> preload() async {
    await Future.wait(AnimationAssets.all.map((path) async {
      if (_compositions.containsKey(path)) return;
      try {
        final comp = await AssetLottie(path).load();
        _compositions[path] = comp;
      } catch (e, st) {
        debugPrint('AnimationManager preload failed for $path: $e\n$st');
      }
    }));
    _ready = true;
    notifyListeners();
  }

  /// Show a full-screen-ish event overlay. Returns when dismissed.
  Future<void> play(
    GameAnimEvent event, {
    MotionPreset preset = MotionPreset.fadeScale,
    bool loop = false,
    bool showConfetti = false,
    double size = 220,
    Duration? duration,
    String? message,
  }) {
    // Replace any in-flight overlay so its completer resolves and the old
    // widget is torn down cleanly (avoids stacked / stuck dim layers).
    if (_overlay != null) {
      final previous = _overlay!.onCompleted;
      _overlay = null;
      previous?.call();
    }

    final completer = Completer<void>();
    final id = ++_nextId;
    _overlay = AnimationRequest(
      id: id,
      event: event,
      preset: preset,
      loop: loop,
      showConfetti: showConfetti ||
          event == GameAnimEvent.success ||
          event == GameAnimEvent.reward ||
          event == GameAnimEvent.achievement,
      size: size,
      duration: duration ?? _defaultDuration(event),
      message: message,
      onCompleted: () {
        if (!completer.isCompleted) completer.complete();
      },
    );
    notifyListeners();
    return completer.future;
  }

  void dismiss([int? id]) {
    if (_overlay == null) return;
    if (id != null && _overlay!.id != id) return;
    final cb = _overlay!.onCompleted;
    _overlay = null;
    notifyListeners();
    cb?.call();
  }

  Duration _defaultDuration(GameAnimEvent event) => switch (event) {
        GameAnimEvent.launch => const Duration(milliseconds: 2200),
        GameAnimEvent.levelStart => const Duration(milliseconds: 1400),
        GameAnimEvent.success => const Duration(milliseconds: 2200),
        GameAnimEvent.failure => const Duration(milliseconds: 1800),
        GameAnimEvent.reward => const Duration(milliseconds: 2200),
        GameAnimEvent.achievement => const Duration(milliseconds: 2400),
        GameAnimEvent.loading => const Duration(days: 1), // until dismissed
        GameAnimEvent.onboarding => const Duration(milliseconds: 2600),
      };

  Widget buildInline(
    GameAnimEvent event, {
    double size = 160,
    bool loop = true,
    BoxFit fit = BoxFit.contain,
  }) {
    final path = AnimationAssets.primaryFor(event);
    final cached = _compositions[path];
    if (cached != null) {
      return Lottie(
        composition: cached,
        width: size,
        height: size,
        fit: fit,
        repeat: loop,
      );
    }
    return Lottie.asset(
      path,
      width: size,
      height: size,
      fit: fit,
      repeat: loop,
      onLoaded: (c) => _compositions[path] = c,
    );
  }
}
