import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(const Locale('en')) {
    _loadSavedLocale();
  }

  static const String _localeKey = 'selected_locale';

  // Load saved locale from SharedPreferences
  Future<void> _loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final languageCode = prefs.getString(_localeKey);
      if (languageCode != null && _isValidLanguageCode(languageCode)) {
        emit(Locale(languageCode));
      }
    } catch (e) {
      // If loading fails, stick with default 'en'
      debugPrint('Error loading locale: $e');
    }
  }

  // Change locale and save to SharedPreferences
  Future<void> changeLocale(String languageCode) async {
    if (!_isValidLanguageCode(languageCode)) {
      debugPrint('Invalid language code: $languageCode');
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, languageCode);
      emit(Locale(languageCode));
    } catch (e) {
      debugPrint('Error changing locale: $e');
    }
  }

  // Validate language code
  bool _isValidLanguageCode(String code) {
    return ['en', 'fr', 'ar'].contains(code);
  }

  // Get current language display name
  String getCurrentLanguageName() {
    switch (state.languageCode) {
      case 'ar':
        return 'العربية';
      case 'fr':
        return 'Français';
      case 'en':
      default:
        return 'English';
    }
  }

  // Get current language code
  String getCurrentLanguageCode() {
    return state.languageCode;
  }
}
