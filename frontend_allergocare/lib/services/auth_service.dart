import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
 final String baseUrl = "http://172.16.13.146:8000/api/auth";

  // --- SAUVEGARDER LE TOKEN ---
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    debugPrint("✅ Token sauvegardé: $token");
  }

  // --- RÉCUPÉRER LE TOKEN ---
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // --- SUPPRIMER LE TOKEN (DÉCONNEXION) ---
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    debugPrint("✅ Déconnexion réussie");
  }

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

      debugPrint("📥 Inscription personne - Status: ${response.statusCode}");
      
      if (response.statusCode == 201) {
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? "Erreur d'inscription");
      }
    } catch (e) {
      debugPrint("❌ Erreur inscription: $e");
      rethrow;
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

      debugPrint("📥 Inscription médecin - Status: ${response.statusCode}");
      
      if (response.statusCode == 201) {
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? "Erreur d'inscription médecin");
      }
    } catch (e) {
      debugPrint("❌ Erreur inscription médecin: $e");
      rethrow;
    }
  }

  // --- INSCRIPTION MAGASIN (Mobile) ---
  Future<bool> inscrireMagasin({
    required String nomresponsable,
    required String prenomresponsable,
    required String email,
    required String motDePasse,
    required String nomMagasin,
    required String typeMagasin,
    required String adresseMagasin,
    required String telephoneMagasin,
    required File photoCarteFiscale,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/inscrire/magasin'),
      );

      request.fields['nomresponsable'] = nomresponsable;
      request.fields['prenomresponsable'] = prenomresponsable;
      request.fields['email'] = email;
      request.fields['motDePasse'] = motDePasse;
      request.fields['nomMagasin'] = nomMagasin;
      request.fields['typeMagasin'] = typeMagasin;
      request.fields['adresseMagasin'] = adresseMagasin;
      request.fields['telephoneMagasin'] = telephoneMagasin;

      request.files.add(
        await http.MultipartFile.fromPath(
          'photoCarteFiscale',
          photoCarteFiscale.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      debugPrint("📥 Inscription magasin - Status: ${response.statusCode}");
      
      if (response.statusCode == 201) {
        final result = jsonDecode(response.body);
        return result['succes'] == true;
      } else {
        try {
          final errorData = jsonDecode(response.body);
          throw Exception(errorData['message'] ?? "Erreur d'inscription magasin");
        } catch (e) {
          throw Exception("Erreur ${response.statusCode}: ${response.body}");
        }
      }
    } catch (e) {
      debugPrint("❌ Erreur inscription magasin: $e");
      rethrow;
    }
  }

  // --- INSCRIPTION MAGASIN (Web) ---
  Future<bool> inscrireMagasinWeb({
    required String nomresponsable,
    required String prenomresponsable,
    required String email,
    required String motDePasse,
    required String nomMagasin,
    required String typeMagasin,
    required String adresseMagasin,
    required String telephoneMagasin,
    required Uint8List imageBytes,
    required String imageName,
  }) async {
    try {
      debugPrint("📤 URL: $baseUrl/inscrire/magasin");
      
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/inscrire/magasin'),
      );

      request.fields['nomresponsable'] = nomresponsable;
      request.fields['prenomresponsable'] = prenomresponsable;
      request.fields['email'] = email;
      request.fields['motDePasse'] = motDePasse;
      request.fields['nomMagasin'] = nomMagasin;
      request.fields['typeMagasin'] = typeMagasin;
      request.fields['adresseMagasin'] = adresseMagasin;
      request.fields['telephoneMagasin'] = telephoneMagasin;

      String contentType = 'image/jpeg';
      if (imageName.toLowerCase().endsWith('.png')) {
        contentType = 'image/png';
      } else if (imageName.toLowerCase().endsWith('.gif')) {
        contentType = 'image/gif';
      } else if (imageName.toLowerCase().endsWith('.webp')) {
        contentType = 'image/webp';
      }

      request.files.add(
        http.MultipartFile.fromBytes(
          'photoCarteFiscale',
          imageBytes,
          filename: imageName,
          contentType: MediaType.parse(contentType),
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      debugPrint("📥 Status code: ${response.statusCode}");

      if (response.statusCode == 201) {
        try {
          final result = jsonDecode(response.body);
          return result['succes'] == true;
        } catch (e) {
          debugPrint("❌ Erreur parsing JSON: $e");
          throw Exception("Réponse serveur invalide");
        }
      } else {
        throw Exception("Erreur ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      debugPrint("❌ Erreur inscription magasin web: $e");
      rethrow;
    }
  }

  // --- CONNEXION ---
  Future<Map<String, dynamic>?> connexion(String email, String motDePasse) async {
    try {
      debugPrint("📤 Tentative de connexion pour: $email");
      
      final response = await http.post(
        Uri.parse('$baseUrl/connexion'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "motDePasse": motDePasse,
        }),
      );

      debugPrint("📥 Status: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['succes'] == true && data['token'] != null) {
          await _saveToken(data['token']);
          
          final prefs = await SharedPreferences.getInstance();
          if (data['utilisateur'] != null) {
            await prefs.setString('userId', data['utilisateur']['_id'].toString());
            await prefs.setString('userEmail', data['utilisateur']['email']);
            
            if (data['type'] == 'magasin') {
              await prefs.setString('magasinId', data['utilisateur']['_id'].toString());
              
              String nomMagasin = data['utilisateur']['nomMagasin'] ?? 
                                 data['utilisateur']['nomBoutique'] ?? 
                                 'Mon Magasin';
              await prefs.setString('nomMagasin', nomMagasin);
              
              if (data['utilisateur']['logoUrl'] != null) {
                await prefs.setString('logoUrl', data['utilisateur']['logoUrl']);
              }
              
              if (data['utilisateur']['typeMagasin'] != null) {
                await prefs.setString('typeMagasin', data['utilisateur']['typeMagasin']);
              }
            }
            
            await prefs.setString('userType', data['type']);
          }
          
          debugPrint("✅ Connexion réussie pour: $email");
        }
        return data;
      } else {
        final errorData = jsonDecode(response.body);
        return errorData;
      }
    } catch (e) {
      debugPrint("❌ Erreur connexion: $e");
      return {
        "succes": false,
        "message": "Erreur réseau : Vérifiez votre serveur."
      };
    }
  }

  // --- MOT DE PASSE OUBLIÉ ---
  Future<Map<String, dynamic>?> motDePasseOublie(String email) async {
    try {
      debugPrint("📤 Demande de réinitialisation pour: $email");
      
      final response = await http.post(
        Uri.parse('$baseUrl/mot-de-passe-oublie'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email}),
      );

      debugPrint("📥 Status: ${response.statusCode}");
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("❌ Erreur mot de passe oublié: $e");
      return {'succes': false, 'message': 'Erreur de connexion'};
    }
  }

  // --- VÉRIFIER CODE DE RÉINITIALISATION ---
  Future<Map<String, dynamic>?> verifierCodeReinitialisation({
    required String email,
    required String codeOTP,
  }) async {
    try {
      debugPrint("📤 Vérification du code pour: $email");
      
      final response = await http.post(
        Uri.parse('$baseUrl/verifier-code-reinitialisation'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "codeOTP": codeOTP,
        }),
      );

      debugPrint("📥 Status: ${response.statusCode}");
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("❌ Erreur vérification code: $e");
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
      debugPrint("📤 Réinitialisation du mot de passe pour: $email");
      
      final response = await http.post(
        Uri.parse('$baseUrl/reinitialiser-mot-de-passe'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "codeOTP": codeOTP,
          "nouveauMotDePasse": nouveauMotDePasse,
        }),
      );

      debugPrint("📥 Status: ${response.statusCode}");
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("❌ Erreur réinitialisation: $e");
      return {'succes': false, 'message': 'Erreur de connexion'};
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
      debugPrint("❌ Erreur vérification OTP: $e");
      return {'succes': false, 'message': 'Erreur de connexion'};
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
      debugPrint("❌ Erreur renvoi OTP: $e");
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
      debugPrint("❌ Erreur mise à jour allergies: $e");
      return false;
    }
  }

  // --- VÉRIFIER SI L'UTILISATEUR EST CONNECTÉ ---
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') != null;
  }

  // --- RÉCUPÉRER L'ID DU MAGASIN ---
  Future<String?> getMagasinId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('magasinId');
  }

  // --- RÉCUPÉRER LE NOM DU MAGASIN ---
  Future<String?> getNomMagasin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('nomMagasin');
  }

  // --- RÉCUPÉRER L'URL DU LOGO ---
  Future<String?> getLogoUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('logoUrl');
  }

  // --- RÉCUPÉRER LE TYPE DE MAGASIN ---
  Future<String?> getTypeMagasin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('typeMagasin');
  }

  // --- RÉCUPÉRER LE TYPE D'UTILISATEUR ---
  Future<String?> getUserType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userType');
  }

  // --- RÉCUPÉRER L'EMAIL DE L'UTILISATEUR ---
  Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userEmail');
  }

  // --- RÉCUPÉRER L'ID DE L'UTILISATEUR ---
  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('userId');
  }

  // --- RÉCUPÉRER TOUTES LES INFOS DU MAGASIN ---
  Future<Map<String, String?>> getMagasinInfos() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'magasinId': prefs.getString('magasinId'),
      'nomMagasin': prefs.getString('nomMagasin'),
      'logoUrl': prefs.getString('logoUrl'),
      'typeMagasin': prefs.getString('typeMagasin'),
      'userEmail': prefs.getString('userEmail'),
    };
  }
}