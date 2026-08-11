import 'package:flutter/material.dart';

/// Supported app languages for onboarding + Settings.
class AppLocaleOption {
  const AppLocaleOption({
    required this.code,
    required this.locale,
    required this.nativeName,
    required this.flag,
  });

  /// Stable storage key (e.g. `en`, `pt_BR`, `ar`).
  final String code;
  final Locale locale;
  final String nativeName;
  final String flag;
}

abstract final class AppLocales {
  static const List<AppLocaleOption> all = [
    AppLocaleOption(
      code: 'en',
      locale: Locale('en'),
      nativeName: 'English',
      flag: '🇺🇸',
    ),
    AppLocaleOption(
      code: 'es',
      locale: Locale('es'),
      nativeName: 'Español',
      flag: '🇪🇸',
    ),
    AppLocaleOption(
      code: 'pt_BR',
      locale: Locale('pt'),
      nativeName: 'Português (Brasil)',
      flag: '🇧🇷',
    ),
    AppLocaleOption(
      code: 'fr',
      locale: Locale('fr'),
      nativeName: 'Français',
      flag: '🇫🇷',
    ),
    AppLocaleOption(
      code: 'de',
      locale: Locale('de'),
      nativeName: 'Deutsch',
      flag: '🇩🇪',
    ),
    AppLocaleOption(
      code: 'ja',
      locale: Locale('ja'),
      nativeName: '日本語',
      flag: '🇯🇵',
    ),
    AppLocaleOption(
      code: 'ko',
      locale: Locale('ko'),
      nativeName: '한국어',
      flag: '🇰🇷',
    ),
    AppLocaleOption(
      code: 'it',
      locale: Locale('it'),
      nativeName: 'Italiano',
      flag: '🇮🇹',
    ),
    AppLocaleOption(
      code: 'tr',
      locale: Locale('tr'),
      nativeName: 'Türkçe',
      flag: '🇹🇷',
    ),
    AppLocaleOption(
      code: 'ar',
      locale: Locale('ar'),
      nativeName: 'العربية',
      flag: '🇸🇦',
    ),
  ];

  static AppLocaleOption? byCode(String? code) {
    if (code == null || code.isEmpty) return null;
    for (final option in all) {
      if (option.code == code) return option;
    }
    // Legacy / short codes
    if (code == 'pt') {
      return all.firstWhere((o) => o.code == 'pt_BR');
    }
    return null;
  }

  static Locale resolve(String? code) =>
      byCode(code)?.locale ?? const Locale('en');
}
