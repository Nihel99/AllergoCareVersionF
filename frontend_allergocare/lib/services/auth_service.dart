// lib/services/auth_service.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AuthService {
   final String baseUrl = "http://192.168.1.2:8000/api/auth";

  // --- INSCRIPTION PERSONNE ALLERGIQUE ---
  Future<bool> inscrirePersonneAllergique({
    required String nom,
    required String prenom,
    required String email,
    required String motDePasse,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/inscrire/personne-allergique'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nom": nom,
          "prenom": prenom,
          "email": email,
          "motDePasse": motDePasse,
        }),
      );

      if (response.statusCode == 201) {
        return true;
      } else {
        // Lire le message d'erreur du backend
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? "Erreur d'inscription");
      }
    } catch (e) {
      debugPrint("Erreur inscription: $e");
      rethrow; // Relancer l'exception pour la capturer dans l'UI
    }
  }

  // --- INSCRIPTION MÉDECIN ---
  Future<bool> inscrireMedecin({
    required String nom,
    required String prenom,
    required String email,
    required String motDePasse,
    required String specialite,
    required String adresseCabinet,
    required String telephoneCabinet,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/inscrire/medecin'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nom": nom,
          "prenom": prenom,
          "email": email,
          "motDePasse": motDePasse,
          "specialite": specialite,
          "adresseCabinet": adresseCabinet,
          "telephoneCabinet": telephoneCabinet,
        }),
      );

      if (response.statusCode == 201) {
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? "Erreur d'inscription médecin");
      }
    } catch (e) {
      debugPrint("Erreur inscription médecin: $e");
      rethrow;
    }
  }

  // --- INSCRIPTION MAGASIN ---
  Future<bool> inscrireMagasin({
    required String nomresponsable,
    required String prenomresponsable,
    required String email,
    required String motDePasse,
    required String nomBoutique,
    required String typeMagasin,
    required String numeroPatente,
    required String adresseMagasin,
    required String telephoneMagasin,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/inscrire/magasin'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nomresponsable": nomresponsable,
          "prenomresponsable": prenomresponsable,
          "email": email,
          "motDePasse": motDePasse,
          "nomBoutique": nomBoutique,
          "typeMagasin": typeMagasin,
          "numeroPatente": numeroPatente,
          "adresseMagasin": adresseMagasin,
          "telephoneMagasin": telephoneMagasin,
        }),
      );

      if (response.statusCode == 201) {
        return true;
      } else {
        // Lire le message d'erreur du backend
        final errorData = jsonDecode(response.body);
        debugPrint("Erreur Serveur: ${response.body}");
        throw Exception(errorData['message'] ?? "Erreur d'inscription magasin");
      }
    } catch (e) {
      debugPrint("Erreur de connexion au serveur: $e");
      rethrow; // Relancer pour capturer dans l'UI
    }
  }

  // --- VÉRIFICATION OTP ---
  Future<Map<String, dynamic>?> verifierOTP({
    required String email,
    required String codeOTP,
    required String type,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/verifier-otp'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "codeOTP": codeOTP,
          "type": type,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("Erreur vérification OTP: $e");
      return {'succes': false, 'message': 'Erreur de connexion'};
    }
  }

  // --- CONNEXION ---
  Future<Map<String, dynamic>?> connexion(String email, String motDePasse) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/connexion'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "motDePasse": motDePasse,
        }),
      );

      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      debugPrint("Erreur connexion: $e");
      return {
        "succes": false,
        "message": "Erreur réseau : Vérifiez votre serveur."
      };
    }
  }

  // --- MOT DE PASSE OUBLIÉ ---
  Future<Map<String, dynamic>?> motDePasseOublie(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/mot-de-passe-oublie'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("Erreur mot de passe oublié: $e");
      return {'succes': false, 'message': 'Erreur de connexion'};
    }
  }

  // --- VÉRIFIER CODE RÉINITIALISATION ---
  Future<Map<String, dynamic>?> verifierCodeReinitialisation({
    required String email,
    required String codeOTP,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/verifier-code-reinitialisation'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "codeOTP": codeOTP,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("Erreur vérification code: $e");
      return {'succes': false, 'message': 'Erreur de connexion'};
    }
  }

  // --- RÉINITIALISER MOT DE PASSE ---
  Future<Map<String, dynamic>?> reinitialiserMotDePasse({
    required String email,
    required String codeOTP,
    required String nouveauMotDePasse,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/reinitialiser-mot-de-passe'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "codeOTP": codeOTP,
          "nouveauMotDePasse": nouveauMotDePasse,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("Erreur réinitialisation: $e");
      return {'succes': false, 'message': 'Erreur de connexion'};
    }
  }

  // --- METTRE À JOUR ALLERGIES ---
  Future<bool> mettreAJourAllergies({
    required String email,
    required List<String> allergies,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/mettre-jour-allergies'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "allergies": allergies,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Erreur mise à jour allergies: $e");
      return false;
    }
  }

  // --- RENVOYER OTP ---
  Future<Map<String, dynamic>?> renvoyerOTP(String email, String type) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/renvoyer-otp'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "type": type}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("Erreur renvoi OTP: $e");
      return {'succes': false, 'message': 'Erreur de connexion'};
    }
  }
}