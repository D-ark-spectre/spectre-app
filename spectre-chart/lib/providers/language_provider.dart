import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  Locale _locale;
  String _currentLang;

  LanguageProvider(String initialLanguage)
      : _locale = Locale(initialLanguage),
        _currentLang = initialLanguage {
    _loadLanguage();
  }

  Locale get locale => _locale;
  String get currentLang => _currentLang;

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLang = prefs.getString('app_language');
    if (savedLang != null && savedLang != _currentLang) {
      _currentLang = savedLang;
      _locale = Locale(savedLang);
      notifyListeners();
    }
  }

  Future<void> setLanguage(String langCode) async {
    _currentLang = langCode;
    _locale = Locale(langCode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', langCode);
    notifyListeners();
  }
}