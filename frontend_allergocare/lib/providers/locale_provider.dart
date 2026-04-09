import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('fr'); // Langue par défaut

  Locale get locale => _locale;

  LocaleProvider() {
    _loadStoredLocale();
  }

  // Changer la langue et la sauvegarder
  void setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners(); // Informe l'app du changement
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale.languageCode);
  }

  // Charger la langue sauvegardée au démarrage
  void _loadStoredLocale() async {
    final prefs = await SharedPreferences.getInstance();
    String? code = prefs.getString('language_code');
    if (code != null) {
      _locale = Locale(code);
      notifyListeners();
    }
  }
}