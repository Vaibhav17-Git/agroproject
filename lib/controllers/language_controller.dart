import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../services/translation_service.dart';
import '../utils/constants.dart';

class LanguageController extends ChangeNotifier {
  String _currentLanguage = 'en';

  String get currentLanguage => _currentLanguage;

  Map<String, String> get translations {
    return TranslationService.getTranslations(_currentLanguage);
  }

  // Initialize language from storage
  Future<void> initLanguage() async {
    final savedLanguage = await StorageService.getString(AppConstants.keyLanguage);
    if (savedLanguage != null) {
      _currentLanguage = savedLanguage;
      notifyListeners();
    }
  }

  // Set language
  Future<void> setLanguage(String languageCode) async {
    _currentLanguage = languageCode;
    await StorageService.saveString(AppConstants.keyLanguage, languageCode);
    notifyListeners();
  }

  // Get specific translation
  String translate(String key) {
    return TranslationService.translate(key, _currentLanguage);
  }
}