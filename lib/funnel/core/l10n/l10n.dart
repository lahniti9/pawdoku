import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../storage/app_state.dart';
import 'translations.dart';

/// Resolve a translation key using the active app language.
/// Uses [watch] so widgets rebuild when language changes.
String tr(
  BuildContext context,
  String key, {
  Map<String, String>? params,
}) {
  // Depend on AppState without triggering side effects.
  final code = Provider.of<AppState>(context).languageCode;
  return _format(AppTranslations.resolve(code, key), params);
}

/// Non-watching resolve (for callbacks / init). Prefer [tr] in build methods.
String trRead(
  BuildContext context,
  String key, {
  Map<String, String>? params,
}) {
  final code = context.read<AppState>().languageCode;
  return _format(AppTranslations.resolve(code, key), params);
}

String trCode(
  String languageCode,
  String key, {
  Map<String, String>? params,
}) {
  return _format(AppTranslations.resolve(languageCode, key), params);
}

String _format(String template, Map<String, String>? params) {
  if (params == null || params.isEmpty) return template;
  var out = template;
  params.forEach((k, v) {
    out = out.replaceAll('{$k}', v);
  });
  return out;
}

extension L10nX on BuildContext {
  String t(String key, {Map<String, String>? params}) =>
      tr(this, key, params: params);
}
