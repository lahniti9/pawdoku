import 'package:flutter/material.dart';

/// Offline Quicksand text styles (bundled fonts — no runtime fetch).
abstract final class AppFonts {
  static const String family = 'Quicksand';

  static TextStyle style({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    List<Shadow>? shadows,
    TextDecoration? decoration,
    Paint? foreground,
    FontStyle? fontStyle,
    TextBaseline? textBaseline,
    Locale? locale,
    double? wordSpacing,
    TextOverflow? overflow,
    String? package,
    TextLeadingDistribution? leadingDistribution,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      shadows: shadows,
      decoration: decoration,
      foreground: foreground,
      fontStyle: fontStyle,
      textBaseline: textBaseline,
      locale: locale,
      wordSpacing: wordSpacing,
      overflow: overflow,
      package: package,
      leadingDistribution: leadingDistribution,
    );
  }

  static TextTheme textTheme([TextTheme? base]) {
    final source = base ?? ThemeData.light().textTheme;
    return source.apply(fontFamily: family);
  }
}
