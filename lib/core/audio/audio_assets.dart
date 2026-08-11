/// Paths and catalogs for royalty-free audio assets.
///
/// Formats chosen for iOS/Android AVPlayer compatibility (MP3 / AAC).
abstract final class AudioAssets {
  static const String menuMusic = 'audio/music/menu_loop.mp3';
  static const String gameplayMusic = 'audio/music/gameplay_loop.mp3';
  static const String relaxMusic = 'audio/music/relax_loop.mp3';

  /// Short celebratory theme played on level clear.
  static const String winTheme = 'audio/music/win_theme.mp3';

  /// Short melancholic theme played on out-of-fish.
  static const String loseTheme = 'audio/music/lose_theme.mp3';

  static const String tap = 'audio/sfx/tap.m4a';
  static const String button = 'audio/sfx/button.m4a';
  static const String mark = 'audio/sfx/mark.m4a';
  static const String placeCat = 'audio/sfx/place_cat.m4a';
  static const String error = 'audio/sfx/error.m4a';
  static const String win = 'audio/sfx/win.m4a';
  static const String lose = 'audio/sfx/error.m4a';
  static const String unlock = 'audio/sfx/unlock.m4a';

  static const List<String> allMusic = [
    menuMusic,
    gameplayMusic,
    relaxMusic,
    winTheme,
    loseTheme,
  ];

  static const List<String> allSfx = [
    tap,
    button,
    mark,
    placeCat,
    error,
    win,
    unlock,
  ];

  static const List<String> all = [...allMusic, ...allSfx];
}
