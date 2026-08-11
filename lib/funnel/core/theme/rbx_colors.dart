import 'package:flutter/material.dart';

/// Theme-dependent surface / text colors for light & dark modes.
@immutable
class RbxColors extends ThemeExtension<RbxColors> {
  const RbxColors({
    required this.scaffoldTop,
    required this.scaffoldMid,
    required this.scaffoldBottom,
    required this.accentDim,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.card,
    required this.cardSolid,
    required this.cardElevated,
    required this.field,
    required this.border,
    required this.borderAccent,
    required this.iconTile,
    required this.navBar,
    required this.shadow,
  });

  final Color scaffoldTop;
  final Color scaffoldMid;
  final Color scaffoldBottom;
  final Color accentDim;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color card;
  final Color cardSolid;
  final Color cardElevated;
  final Color field;
  final Color border;
  final Color borderAccent;
  final Color iconTile;
  final Color navBar;
  final Color shadow;

  static const dark = RbxColors(
    scaffoldTop: Color(0xFF040404),
    scaffoldMid: Color(0xFF040404),
    scaffoldBottom: Color(0xFF040404),
    accentDim: Color(0xFF143528),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFB8C5BC),
    textMuted: Color(0xFF8A9A90),
    card: Color(0xE6141414),
    cardSolid: Color(0xFF141414),
    cardElevated: Color(0xFF1A1A1A),
    field: Color(0xFF0E0E0E),
    border: Color(0x14FFFFFF),
    borderAccent: Color(0x4D59C590),
    iconTile: Color(0xFF1C1C1C),
    navBar: Color(0xF2040404),
    shadow: Color(0x40000000),
  );

  static const light = RbxColors(
    // Cleaner cool off-whites — less mint wash, clearer hierarchy.
    scaffoldTop: Color(0xFFF8FAF9),
    scaffoldMid: Color(0xFFF3F6F4),
    scaffoldBottom: Color(0xFFEEF2F0),
    accentDim: Color(0xFFE3F5EC),
    textPrimary: Color(0xFF0C1410),
    textSecondary: Color(0xFF3A4640),
    textMuted: Color(0xFF6A7870),
    card: Color(0xFFFFFFFF),
    cardSolid: Color(0xFFFFFFFF),
    cardElevated: Color(0xFFF4F7F5),
    field: Color(0xFFF1F4F2),
    border: Color(0x1A000000),
    borderAccent: Color(0x6659C590),
    iconTile: Color(0xFFF3F7F5),
    navBar: Color(0xFAFFFFFF),
    shadow: Color(0x1A000000),
  );

  /// Pawdoku's warm pastel palette used by the onboarding kit.
  static const pawdoku = RbxColors(
    scaffoldTop: Color(0xFFFDF8F5),
    scaffoldMid: Color(0xFFFCF8F4),
    scaffoldBottom: Color(0xFFFDF8F5),
    accentDim: Color(0xFFF8F0EA),
    textPrimary: Color(0xFF7C645B),
    textSecondary: Color(0xFF9A8078),
    textMuted: Color(0xFFB39B92),
    card: Color(0xFFFFFFFF),
    cardSolid: Color(0xFFFFFFFF),
    cardElevated: Color(0xFFF8F0EA),
    field: Color(0xFFF8F0EA),
    border: Color(0xFFE8DDD6),
    borderAccent: Color(0x997C645B),
    iconTile: Color(0xFFF8F0EA),
    navBar: Color(0xFAFFFFFF),
    shadow: Color(0x1A000000),
  );

  static RbxColors of(BuildContext context) {
    return Theme.of(context).extension<RbxColors>() ?? dark;
  }

  @override
  RbxColors copyWith({
    Color? scaffoldTop,
    Color? scaffoldMid,
    Color? scaffoldBottom,
    Color? accentDim,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? card,
    Color? cardSolid,
    Color? cardElevated,
    Color? field,
    Color? border,
    Color? borderAccent,
    Color? iconTile,
    Color? navBar,
    Color? shadow,
  }) {
    return RbxColors(
      scaffoldTop: scaffoldTop ?? this.scaffoldTop,
      scaffoldMid: scaffoldMid ?? this.scaffoldMid,
      scaffoldBottom: scaffoldBottom ?? this.scaffoldBottom,
      accentDim: accentDim ?? this.accentDim,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      card: card ?? this.card,
      cardSolid: cardSolid ?? this.cardSolid,
      cardElevated: cardElevated ?? this.cardElevated,
      field: field ?? this.field,
      border: border ?? this.border,
      borderAccent: borderAccent ?? this.borderAccent,
      iconTile: iconTile ?? this.iconTile,
      navBar: navBar ?? this.navBar,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  RbxColors lerp(ThemeExtension<RbxColors>? other, double t) {
    if (other is! RbxColors) return this;
    return RbxColors(
      scaffoldTop: Color.lerp(scaffoldTop, other.scaffoldTop, t)!,
      scaffoldMid: Color.lerp(scaffoldMid, other.scaffoldMid, t)!,
      scaffoldBottom: Color.lerp(scaffoldBottom, other.scaffoldBottom, t)!,
      accentDim: Color.lerp(accentDim, other.accentDim, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardSolid: Color.lerp(cardSolid, other.cardSolid, t)!,
      cardElevated: Color.lerp(cardElevated, other.cardElevated, t)!,
      field: Color.lerp(field, other.field, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderAccent: Color.lerp(borderAccent, other.borderAccent, t)!,
      iconTile: Color.lerp(iconTile, other.iconTile, t)!,
      navBar: Color.lerp(navBar, other.navBar, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension RbxColorsContext on BuildContext {
  RbxColors get rbx => RbxColors.of(this);
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
