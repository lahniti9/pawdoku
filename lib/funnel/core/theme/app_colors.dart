import 'package:flutter/material.dart';

import 'rbx_colors.dart';

/// Brand tokens (stable) + helpers for theme-aware surfaces.
abstract final class AppColors {
  /// Pawdoku's warm brown primary color.
  static const Color accent = Color(0xFF7C645B);

  /// Main near-black base (brand / splash / on-accent).
  static const Color black = Color(0xFF040404);

  /// Secondary / on-accent white.
  static const Color white = Color(0xFFFFFFFF);

  static const Color accentSoft = Color(0xFF9A8078);
  static const Color accentMuted = Color(0xFF7C645B);

  static const Color textOnAccent = white;

  static const Color danger = Color(0xFFFF6B6B);
  static const Color gold = Color(0xFFE8C47A);
  static const Color walletTan = Color(0xFFC4A574);

  /// Theme-aware palette for the current [BuildContext].
  static RbxColors of(BuildContext context) => RbxColors.of(context);

  // —— Legacy dark defaults (painters / places without context) ——
  static const Color scaffoldTop = Color(0xFF040404);
  static const Color scaffoldMid = Color(0xFF040404);
  static const Color scaffoldBottom = Color(0xFF040404);
  static const Color accentDim = Color(0xFF143528);
  static const Color textPrimary = white;
  static const Color textSecondary = Color(0xFFB8C5BC);
  static const Color textMuted = Color(0xFF8A9A90);
  static const Color card = Color(0xE6141414);
  static const Color cardSolid = Color(0xFF141414);
  static const Color cardElevated = Color(0xFF1A1A1A);
  static const Color field = Color(0xFF0E0E0E);
  static const Color border = Color(0x33FFFFFF);
  static const Color borderAccent = Color(0x6659C590);
  static const Color iconTile = Color(0xFF1C1C1C);
}
