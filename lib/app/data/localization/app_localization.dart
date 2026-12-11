import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../services/session_store.dart';

/// Feeds the JSON language packs into GetX so `'text'.tr` resolves against the
/// currently selected locale.
class AppTranslations extends Translations {
  AppTranslations(this._keys);

  final Map<String, Map<String, String>> _keys;

  @override
  Map<String, Map<String, String>> get keys => _keys;
}

class AppLocale {
  AppLocale._();

  static const String fallback = 'en';
  static const List<String> supported = ['en', 'hi', 'bn'];

  /// Native language names shown in the language pickers.
  static const Map<String, String> nativeNames = {
    'en': 'English',
    'hi': 'हिन्दी',
    'bn': 'বাংলা',
  };

  static Map<String, Map<String, String>> _data = const {};

  static Map<String, Map<String, String>> get data => _data;

  /// Loads every language pack from `assets/languages`.
  static Future<void> load() async {
    final loaded = <String, Map<String, String>>{};
    for (final code in supported) {
      try {
        final raw = await rootBundle.loadString('assets/languages/$code.json');
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          loaded[code] = decoded.map(
            (key, value) => MapEntry(key, value?.toString() ?? key),
          );
        }
      } catch (_) {
        // A missing pack simply falls back to the English keys.
      }
    }
    _data = loaded;
  }

  static String get currentCode {
    final code =
        Get.locale?.languageCode ?? SessionStore.languageCode ?? fallback;
    return supported.contains(code) ? code : fallback;
  }

  /// Switches the whole app language and remembers the choice.
  static void change(String code) {
    if (!supported.contains(code)) return;
    SessionStore.saveLanguage(code);
    // Packs aren't loaded in plain unit tests, so skip the app-wide rebuild.
    if (_data.isEmpty) return;
    Get.updateLocale(Locale(code));
  }
}
