import 'package:flutter/foundation.dart';
// lib/helpers/LanguageManager.dart

import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  english,
  turkish,
  french,
  dutch,
}

class LanguageManager {
  static final LanguageManager _instance = LanguageManager._internal();

  factory LanguageManager() {
    return _instance;
  }

  LanguageManager._internal();

  static const String _langKey = 'selectedLanguage';

  final changes = ValueNotifier<int>(0);

  AppLanguage currentLanguage = AppLanguage.dutch;

  /// Uygulama açıldığında çağır
  String get odooLanguageCode => switch (currentLanguage) {
    AppLanguage.dutch => 'nl_BE',
    AppLanguage.english => 'en_GB',
    AppLanguage.french => 'fr_BE',
    AppLanguage.turkish => 'tr_TR',
  };

  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString(_langKey);
    if (savedLang != null) {
      currentLanguage = AppLanguage.values.firstWhere(
              (e) => e.toString() == savedLang,
          orElse: () => AppLanguage.english);
    }
  }

  Future<void> setLanguage(AppLanguage lang) async {
    final previous = currentLanguage;
    currentLanguage = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_langKey, lang.toString());
    if (previous != currentLanguage) changes.value += 1;
  }
}
