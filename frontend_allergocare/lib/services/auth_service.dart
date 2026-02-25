import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AuthService {
  // Utilisez localhost pour le Web. 10.0.2.2 pour l'émulateur Android.
  final String baseUrl = "http://localhost:5000/api/auth";

  // --- MÉTHODE INSCRIPTION ---
  Future<bool> register({
    required String nom,
    required String prenom,
    required String email,
    required String password,
    required String role,
    String? specialite,
    String? nomBoutique,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nom": nom,
          "prenom": prenom,
          "email": email,
          "password": password,
          "role": role,
          "specialite": specialite,
          "nomBoutique": nomBoutique,
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      debugPrint("Erreur Register AuthService: $e");
      return false;
    }
  }
  Future<Map<String, dynamic>?> sendForgotPasswordLink(String email) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/forgot-password'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email}),
    );

    return json.decode(response.body);
  } catch (e) {
    print("Erreur AuthService: $e");
    return {'success': false, 'message': "Erreur de connexion au serveur"};
  }
}

  // --- MÉTHODE CONNEXION ---
  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          "success": true,
          "role": data['user']['role'],
          "token": data['token'],
          "userId": data['user']['_id'],
        };
      } else {
        return {
          "success": false,
          "message": data['message'] ?? "Identifiants incorrects"
        };
      }
    } catch (e) {
      debugPrint("Erreur Login AuthService: $e");
      return {
        "success": false,
        "message": "Erreur réseau : Vérifiez votre serveur."
      };
    }
  }

  // --- MÉTHODE VÉRIFICATION OTP ---
  Future<bool> verifyOTP({required String email, required String otp}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/verify-otp'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "otp": otp}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // --- MÉTHODE MISE À JOUR ALLERGIES ---
  Future<bool> updateAllergies({required String email, required List<String> allergies}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/update-allergies'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "allergies": allergies}),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}