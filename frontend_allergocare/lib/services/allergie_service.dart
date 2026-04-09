import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'auth_service.dart';

class AllergieService {
  static const String key = "user_allergies";
  static const String baseUrl = "http://localhost:8000/api/auth";

  static Future<bool> saveAllergies(List<String> allergies, String email) async {
    // 1. Sauvegarde locale (SharedPreferences) pour le fonctionnement hors-ligne
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, allergies);

    // 2. Mise à jour de la base de données MongoDB via le service auth
    final authService = AuthService();
    return await authService.mettreAJourAllergies(email: email, allergies: allergies);
  }

  static Future<List<String>> getAllergies() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key) ?? [];
  }
}