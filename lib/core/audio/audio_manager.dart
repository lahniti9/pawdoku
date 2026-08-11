import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'audio_assets.dart';

/// Production audio hub: preload/cache, looping BGM, pooled SFX, volumes, mute,
/// and app-lifecycle pause/resume.
class AudioManager with WidgetsBindingObserver {
  AudioManager._();

  static final AudioManager instance = AudioManager._();

  final AudioPlayer _music = AudioPlayer(playerId: 'pawdoku_music');
  final List<AudioPlayer> _sfxPool = [
    AudioPlayer(playerId: 'pawdoku_sfx_0'),
    AudioPlayer(playerId: 'pawdoku_sfx_1'),
    AudioPlayer(playerId: 'pawdoku_sfx_2'),
  ];
  int _sfxIndex = 0;

  /// Cached asset bytes for low-latency SFX playback.
  final Map<String, Uint8List> _cache = {};

  bool _ready = false;
  bool _lifecycleAttached = false;
  bool _muted = false;
  bool musicEnabled = true;
  bool sfxEnabled = true;
  double musicVolume = 0.45;
  double sfxVolume = 0.75;

  String? _currentMusicAsset;
  bool _wasPlayingBeforePause = false;
  StreamSubscription<void>? _musicCompleteSub;
  bool _resultThemeActive = false;

  /// Full-screen ads hold music so [play] never races the ad audio session.
  bool _adHold = false;
  int _musicPlayEpoch = 0;

  bool get isReady => _ready;
  bool get isMuted => _muted;
  bool get isMusicPlaying => _music.state == PlayerState.playing;

  double get effectiveMusicVolume =>
      (_muted || !musicEnabled) ? 0 : musicVolume.clamp(0.0, 1.0);

  double get effectiveSfxVolume =>
      (_muted || !sfxEnabled) ? 0 : sfxVolume.clamp(0.0, 1.0);

  Future<void> init() async {
    if (_ready) return;

    final ctx = AudioContext(
      iOS: AudioContextIOS(
        category: AVAudioSessionCategory.ambient,
      ),
      android: const AudioContextAndroid(
        isSpeakerphoneOn: false,
        stayAwake: false,
        contentType: AndroidContentType.music,
        usageType: AndroidUsageType.game,
        audioFocus: AndroidAudioFocus.none,
      ),
    );
    await AudioPlayer.global.setAudioContext(ctx);

    await _music.setReleaseMode(ReleaseMode.loop);
    await _music.setVolume(effectiveMusicVolume);
    for (final p in _sfxPool) {
      await p.setReleaseMode(ReleaseMode.stop);
      await p.setVolume(effectiveSfxVolume);
    }

    if (!_lifecycleAttached) {
      WidgetsBinding.instance.addObserver(this);
      _lifecycleAttached = true;
    }

    _ready = true;
  }

  Future<void> preload() async {
    await init();
    await Future.wait(AudioAssets.all.map(_cacheAsset));
  }

  Future<void> _cacheAsset(String path) async {
    if (_cache.containsKey(path)) return;
    try {
      final data = await rootBundle.load('assets/$path');
      _cache[path] = data.buffer.asUint8List();
    } catch (e, st) {
      debugPrint('AudioManager preload failed for $path: $e\n$st');
    }
  }

  Future<void> applySettings({
    bool? musicEnabled,
    bool? sfxEnabled,
    bool? muted,
    double? musicVolume,
    double? sfxVolume,
  }) async {
    await init();
    if (musicEnabled != null) this.musicEnabled = musicEnabled;
    if (sfxEnabled != null) this.sfxEnabled = sfxEnabled;
    if (muted != null) _muted = muted;
    if (musicVolume != null) this.musicVolume = musicVolume.clamp(0.0, 1.0);
    if (sfxVolume != null) this.sfxVolume = sfxVolume.clamp(0.0, 1.0);

    await _music.setVolume(effectiveMusicVolume);
    for (final p in _sfxPool) {
      await p.setVolume(effectiveSfxVolume);
    }

    if (!this.musicEnabled || _muted) {
      await _music.pause();
    } else if (_currentMusicAsset != null && !_adHold) {
      if (_music.state == PlayerState.paused) {
        await _music.resume();
      } else if (_music.state != PlayerState.playing) {
        await playMusic(_currentMusicAsset!);
      }
    }
  }

  Future<void> setMuted(bool value) => applySettings(muted: value);

  Future<void> toggleMute() => setMuted(!_muted);

  Future<void> playMenuMusic() => playMusic(AudioAssets.menuMusic);

  Future<void> playGameplayMusic() => playMusic(AudioAssets.gameplayMusic);

  Future<void> playRelaxMusic() => playMusic(AudioAssets.relaxMusic);

  /// Pause BGM while a full-screen ad owns the audio session.
  Future<void> beginAdHold() async {
    if (_adHold) return;
    _adHold = true;
    _musicPlayEpoch++; // cancel in-flight play waiters
    if (_music.state == PlayerState.playing) {
      _wasPlayingBeforePause = true;
    }
    try {
      await _music.pause();
    } catch (_) {}
  }

  /// Resume BGM after the full-screen ad dismisses.
  Future<void> endAdHold() async {
    if (!_adHold) return;
    _adHold = false;
    if (!musicEnabled || _muted || _currentMusicAsset == null) return;
    try {
      if (_wasPlayingBeforePause || _music.state == PlayerState.paused) {
        _wasPlayingBeforePause = false;
        await _music.resume().timeout(const Duration(seconds: 2));
      } else if (_music.state != PlayerState.playing) {
        await playMusic(_currentMusicAsset!);
      }
    } on TimeoutException {
      debugPrint('AudioManager resume after ad timed out');
      unawaited(playMusic(_currentMusicAsset!));
    } catch (_) {
      unawaited(playMusic(_currentMusicAsset!));
    }
  }

  /// Bright win jingle, then cozy menu loop while the celebration stays up.
  Future<void> playWinTheme() async {
    await init();
    unawaited(win());
    await _playResultTheme(
      jingle: AudioAssets.winTheme,
      followUpLoop: AudioAssets.menuMusic,
    );
  }

  /// Soft lose jingle, then calm loop while the lose overlay stays up.
  Future<void> playLoseTheme() async {
    await init();
    unawaited(lose());
    await _playResultTheme(
      jingle: AudioAssets.loseTheme,
      followUpLoop: AudioAssets.relaxMusic,
    );
  }

  Future<void> _playResultTheme({
    required String jingle,
    required String followUpLoop,
  }) async {
    if (!musicEnabled || _muted) {
      _currentMusicAsset = followUpLoop;
      return;
    }
    if (_adHold) {
      _currentMusicAsset = followUpLoop;
      return;
    }

    await _musicCompleteSub?.cancel();
    _musicCompleteSub = null;
    _resultThemeActive = true;
    _currentMusicAsset = jingle;

    try {
      await _music.stop();
      await _music.setReleaseMode(ReleaseMode.stop);
      await _safePlay(AssetSource(jingle), volume: effectiveMusicVolume);

      _musicCompleteSub = _music.onPlayerComplete.listen((_) async {
        if (!_resultThemeActive) return;
        _resultThemeActive = false;
        await _musicCompleteSub?.cancel();
        _musicCompleteSub = null;
        await _music.setReleaseMode(ReleaseMode.loop);
        await playMusic(followUpLoop);
      });
    } catch (e, st) {
      debugPrint('AudioManager result theme failed: $e\n$st');
      _resultThemeActive = false;
      await _music.setReleaseMode(ReleaseMode.loop);
      await playMusic(followUpLoop);
    }
  }

  Future<void> playMusic(String assetPath) async {
    await init();
    _resultThemeActive = false;
    await _musicCompleteSub?.cancel();
    _musicCompleteSub = null;
    _currentMusicAsset = assetPath;
    if (!musicEnabled || _muted) return;

    // Remember track for after the ad — never start play under an ad session.
    if (_adHold) return;

    try {
      await _music.setReleaseMode(ReleaseMode.loop);
      final current = _music.source;
      if (_music.state == PlayerState.playing &&
          current is AssetSource &&
          current.path == assetPath) {
        return;
      }
      await _music.stop();
      await _safePlay(AssetSource(assetPath), volume: effectiveMusicVolume);
    } on TimeoutException {
      debugPrint('AudioManager playMusic timed out for $assetPath');
    } catch (e, st) {
      debugPrint('AudioManager playMusic failed: $e\n$st');
    }
  }

  /// Plays audio and always attaches an error sink so abandoned futures
  /// (timeout / ad interruption) never become Zone errors.
  Future<void> _safePlay(Source source, {required double volume}) async {
    final epoch = ++_musicPlayEpoch;
    final playFuture = _music.play(source, volume: volume);
    // Keep a listener for the full lifetime of the native prepare call.
    unawaited(
      playFuture.then<void>(
        (_) {},
        onError: (Object e, StackTrace st) {
          if (kDebugMode && epoch == _musicPlayEpoch) {
            debugPrint('AudioManager play settled with error: $e');
          }
        },
      ),
    );
    try {
      await playFuture.timeout(const Duration(seconds: 3));
    } on TimeoutException {
      if (epoch != _musicPlayEpoch) return;
      try {
        await _music.stop();
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> stopMusic() async {
    _resultThemeActive = false;
    _musicPlayEpoch++;
    await _musicCompleteSub?.cancel();
    _musicCompleteSub = null;
    _currentMusicAsset = null;
    _wasPlayingBeforePause = false;
    try {
      await _music.stop();
    } catch (_) {}
  }

  Future<void> pauseMusic() async {
    _wasPlayingBeforePause = _music.state == PlayerState.playing;
    try {
      await _music.pause();
    } catch (_) {}
  }

  Future<void> resumeMusic() async {
    if (_adHold) return;
    if (!musicEnabled || _muted || _currentMusicAsset == null) return;
    try {
      if (_wasPlayingBeforePause || _music.state == PlayerState.paused) {
        await _music.resume();
      } else if (_music.state != PlayerState.playing) {
        await playMusic(_currentMusicAsset!);
      }
    } catch (_) {}
  }

  Future<void> _playSfx(String assetPath) async {
    await init();
    if (!sfxEnabled || _muted || _adHold) return;
    try {
      final player = _sfxPool[_sfxIndex % _sfxPool.length];
      _sfxIndex++;
      unawaited(
        player
            .play(
              AssetSource(assetPath),
              volume: effectiveSfxVolume,
            )
            .timeout(const Duration(seconds: 3))
            .then<void>((_) {}, onError: (Object _) {}),
      );
    } catch (e, st) {
      debugPrint('AudioManager sfx failed: $e\n$st');
    }
  }

  Future<void> tap() => _playSfx(AudioAssets.tap);
  Future<void> button() => _playSfx(AudioAssets.button);
  Future<void> mark() => _playSfx(AudioAssets.mark);
  Future<void> placeCat() => _playSfx(AudioAssets.placeCat);
  Future<void> error() => _playSfx(AudioAssets.error);
  Future<void> win() => _playSfx(AudioAssets.win);
  Future<void> lose() => _playSfx(AudioAssets.lose);
  Future<void> unlock() => _playSfx(AudioAssets.unlock);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!_adHold) resumeMusic();
    } else {
      pauseMusic();
    }
  }

  Future<void> dispose() async {
    if (_lifecycleAttached) {
      WidgetsBinding.instance.removeObserver(this);
      _lifecycleAttached = false;
    }
    await _musicCompleteSub?.cancel();
    _musicCompleteSub = null;
    await _music.dispose();
    for (final p in _sfxPool) {
      await p.dispose();
    }
    _cache.clear();
    _ready = false;
  }
}
