import 'package:flutter/material.dart';

/// Supported app languages (order matches product requirements).
class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.englishName,
    required this.nativeName,
    required this.flag,
    this.scriptCode,
    this.countryCode,
  });

  final String code;
  final String englishName;
  final String nativeName;
  final String flag;
  final String? scriptCode;
  final String? countryCode;

  Locale get locale {
    if (code == 'pt') {
      return const Locale('pt', 'BR');
    }
    return Locale(code);
  }

  String get label => '$nativeName $flag'.trim();
}

abstract final class AppLanguages {
  static const english = AppLanguage(
    code: 'en',
    englishName: 'English',
    nativeName: 'English',
    flag: '🇺🇸',
  );
  static const spanish = AppLanguage(
    code: 'es',
    englishName: 'Spanish',
    nativeName: 'Español',
    flag: '🇪🇸',
  );
  static const portuguese = AppLanguage(
    code: 'pt',
    englishName: 'Portuguese (Brazil)',
    nativeName: 'Português (Brasil)',
    flag: '🇧🇷',
    countryCode: 'BR',
  );
  static const french = AppLanguage(
    code: 'fr',
    englishName: 'French',
    nativeName: 'Français',
    flag: '🇫🇷',
  );
  static const german = AppLanguage(
    code: 'de',
    englishName: 'German',
    nativeName: 'Deutsch',
    flag: '🇩🇪',
  );
  static const japanese = AppLanguage(
    code: 'ja',
    englishName: 'Japanese',
    nativeName: '日本語',
    flag: '🇯🇵',
  );
  static const korean = AppLanguage(
    code: 'ko',
    englishName: 'Korean',
    nativeName: '한국어',
    flag: '🇰🇷',
  );
  static const italian = AppLanguage(
    code: 'it',
    englishName: 'Italian',
    nativeName: 'Italiano',
    flag: '🇮🇹',
  );
  static const turkish = AppLanguage(
    code: 'tr',
    englishName: 'Turkish',
    nativeName: 'Türkçe',
    flag: '🇹🇷',
  );
  static const arabic = AppLanguage(
    code: 'ar',
    englishName: 'Arabic',
    nativeName: 'العربية',
    flag: '',
  );

  static const List<AppLanguage> all = [
    english,
    spanish,
    portuguese,
    french,
    german,
    japanese,
    korean,
    italian,
    turkish,
    arabic,
  ];

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('es'),
    Locale('pt', 'BR'),
    Locale('fr'),
    Locale('de'),
    Locale('ja'),
    Locale('ko'),
    Locale('it'),
    Locale('tr'),
    Locale('ar'),
  ];

  static AppLanguage fromCode(String? code) {
    if (code == null || code.isEmpty) return english;
    final normalized = code.toLowerCase();
    return all.firstWhere(
      (l) => l.code == normalized || (normalized.startsWith('pt') && l.code == 'pt'),
      orElse: () => english,
    );
  }
}
