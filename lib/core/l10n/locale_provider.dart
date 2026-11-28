import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier();
});

class LocaleNotifier extends StateNotifier<Locale> {
  // Default language is French as requested: "the main language is french , but the app should support aslo english , arabic"
  LocaleNotifier() : super(const Locale('fr')) {
    _loadSavedLocale();
  }

  static const String _localePrefKey = 'sawty_app_language';

  Future<void> _loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_localePrefKey);
      if (savedCode != null && ['fr', 'ar', 'en'].contains(savedCode)) {
        state = Locale(savedCode);
      }
    } catch (_) {
      // Fallback to default French
    }
  }

  Future<void> setLocale(Locale newLocale) async {
    if (!['fr', 'ar', 'en'].contains(newLocale.languageCode)) return;
    state = newLocale;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localePrefKey, newLocale.languageCode);
    } catch (_) {}
  }

  bool get isRTL => state.languageCode == 'ar';
}
