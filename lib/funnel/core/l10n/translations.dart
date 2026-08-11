import 'generated_translations.dart';
import 'pawdoku_translation_overrides.dart';

/// Translation tables keyed by language code, then string key.
/// Fallback: English (`en`).
abstract final class AppTranslations {
  static String resolve(String languageCode, String key) {
    final lang = _normalize(languageCode);
    return kPawdokuTranslationOverrides[lang]?[key] ??
        kPawdokuTranslationOverrides['en']?[key] ??
        kGeneratedTranslations[lang]?[key] ??
        kGeneratedTranslations['en']?[key] ??
        key;
  }

  static String _normalize(String languageCode) {
    final lower = languageCode.toLowerCase();
    if (lower.startsWith('pt')) return 'pt';
    return lower.split(RegExp('[-_]')).first;
  }
}
