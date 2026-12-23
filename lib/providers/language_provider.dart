import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_strings.dart';

class LanguageProvider extends ChangeNotifier {
  bool isMalayalam = false;

  AppStrings get strings => AppStrings(isMalayalam: isMalayalam);

  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    isMalayalam = prefs.getBool('isMalayalam') ?? false;
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    isMalayalam = !isMalayalam;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isMalayalam', isMalayalam);
  }
}
