/// Design tokens matching the Pawdoku / Meowdoku screenshot palette.
library;

import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color background = Color(0xFFFDF8F5);
  static const Color backgroundAlt = Color(0xFFFCF8F4);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF8F0EA);

  static const Color textPrimary = Color(0xFF7C645B);
  static const Color textSecondary = Color(0xFF9A8078);
  static const Color textOnAccent = Color(0xFFFFFFFF);

  static const Color accent = Color(0xFF7C645B);
  static const Color progress = Color(0xFF4CAF50);
  static const Color heart = Color(0xFFE53935);
  static const Color heartEmpty = Color(0xFFE0C8C4);
  static const Color fishGold = Color(0xFFFFB300);
  static const Color fishEmpty = Color(0xFFE8D5C4);
  static const Color scorePop = Color(0xFFFFA000);
  static const Color badge = Color(0xFFE53935);

  static const Color footerBlue = Color(0xFF98D8FF);
  static const Color footerBlueDeep = Color(0xFF7BC4F5);
  static const Color footerPaw = Color(0xFF7AB8E8);
  static const Color glowBlue = Color(0xFF81D4FA);
  static const Color glowSuccess = Color(0xFFFFF59D);

  static const Color borderSoft = Color(0xFFE8DDD6);
  static const Color ruleHighlight = Color(0xFF7C645B);
  static const Color shadow = Color(0x1A000000);

  /// Pastel region colors — soft Meowdoku-style board palette.
  static const List<Color> regionPalette = [
    Color(0xFFFFD77D), // soft yellow
    Color(0xFF9589D7), // lavender purple
    Color(0xFFE391A4), // rose pink
    Color(0xFFE8B86D), // mustard
    Color(0xFFD4A5C0), // mauve
    Color(0xFFC5E1A5), // light green
    Color(0xFF81D4FA), // light blue
    Color(0xFFFFAB91), // peach
    Color(0xFFCE93D8), // purple
    Color(0xFFF48FB1), // pink
    Color(0xFFFFC54D), // golden
    Color(0xFF64D2C3), // seafoam
    Color(0xFFA1887F), // muted brown
    Color(0xFF90A4AE), // blue grey
    Color(0xFFAED581), // olive
    Color(0xFF80CBC4), // mint
    Color(0xFFF06292), // deep pink
    Color(0xFFFFD54F), // soft amber
    Color(0xFFB5825B), // tan
    Color(0xFF4EC9B0), // teal
  ];
}
