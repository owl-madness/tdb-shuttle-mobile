
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  bool isMalayalam = false;

  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    isMalayalam = prefs.getBool('isMalayalam') ?? false;
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    isMalayalam = !isMalayalam;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isMalayalam', isMalayalam);

    notifyListeners();
  }
}
