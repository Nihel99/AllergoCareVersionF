import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/magasin.dart';
import '../models/produit.dart';

class MagasinService {
  final String baseUrl = "http://172.16.13.146:8000/api/magasin";

  // Récupérer le token depuis SharedPreferences
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Headers avec token pour les requêtes JSON
  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    debugPrint("🔑 Token récupéré: ${token != null ? 'Oui' : 'Non'}");
    
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Headers pour les requêtes multipart (upload de fichiers)
  Future<Map<String, String>> _getMultipartHeaders() async {
    final token = await _getToken();
    return {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Récupérer les statistiques
  Future<Map<String, dynamic>?> getStatsMagasin(String magasinId) async {
    try {
      final headers = await _getHeaders();
      debugPrint("📊 Récupération stats pour magasin: $magasinId");
      
      final response = await http.get(
        Uri.parse('$baseUrl/stats/$magasinId'),
        headers: headers,
      );
      
      debugPrint("📥 Stats status: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 401) {
        debugPrint("❌ Token invalide ou expiré");
        _redirectToLogin();
      }
      return null;
    } catch (e) {
      debugPrint("❌ Erreur stats: $e");
      return null;
    }
  }

  // Récupérer les produits
  Future<List<Produit>> getProduitsMagasin(String magasinId) async {
    try {
      final headers = await _getHeaders();
      debugPrint("📦 Récupération produits pour magasin: $magasinId");
      
      final response = await http.get(
        Uri.parse('$baseUrl/produits/$magasinId'),
        headers: headers,
      );
      
      debugPrint("📥 Produits status: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['produits'] != null) {
          return (data['produits'] as List)
              .map((p) => Produit.fromJson(p))
              .toList();
        }
      } else if (response.statusCode == 401) {
        _redirectToLogin();
      }
      return [];
    } catch (e) {
      debugPrint("❌ Erreur produits: $e");
      return [];
    }
  }

  // Ajouter un produit
  Future<Map<String, dynamic>?> ajouterProduit({
    required String nom,
    required String description,
    required double prix,
    required List<String> categories,
    required String magasinId,
    File? photo,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/produits/ajouter'),
      );

      final headers = await _getMultipartHeaders();
      request.headers.addAll(headers);
      
      request.fields['nom'] = nom;
      request.fields['description'] = description;
      request.fields['prix'] = prix.toString();
      request.fields['categories'] = jsonEncode(categories);
      request.fields['magasinId'] = magasinId;

      if (photo != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'photo',
            photo.path,
            contentType: MediaType('image', 'jpeg'),
          ),
        );
      }

      debugPrint("📤 Envoi requête ajout produit avec token");
      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      return jsonDecode(responseData);
    } catch (e) {
      debugPrint("❌ Erreur ajout produit: $e");
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  // Supprimer un produit
  Future<bool> supprimerProduit(String produitId, String magasinId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/produits/$produitId/$magasinId'),
        headers: headers,
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      debugPrint("❌ Erreur suppression: $e");
      return false;
    }
  }

  // Récupérer le profil du magasin
  Future<Magasin?> getProfilMagasin(String magasinId) async {
    try {
      final headers = await _getHeaders();
      debugPrint("📡 CHARGEMENT PROFIL - magasinId: $magasinId");
      
      final response = await http.get(
        Uri.parse('$baseUrl/profil/$magasinId'),
        headers: headers,
      );
      
      debugPrint("📥 STATUT RÉPONSE: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['magasin'] != null) {
          debugPrint("✅ Profil chargé avec succès: ${data['magasin']['nomMagasin'] ?? data['magasin']['nomBoutique']}");
          return Magasin.fromJson(data['magasin']);
        }
      } else if (response.statusCode == 401) {
        debugPrint("❌ ERREUR 401: Token manquant ou invalide");
        _redirectToLogin();
      }
      return null;
    } catch (e) {
      debugPrint("❌ EXCEPTION: $e");
      return null;
    }
  }

  // Mettre à jour le profil
  Future<Map<String, dynamic>?> mettreAJourProfil({
    required String magasinId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      final headers = await _getHeaders();
      debugPrint("📤 Mise à jour profil: $updates");
      
      final response = await http.put(
        Uri.parse('$baseUrl/profil/$magasinId'),
        headers: headers,
        body: jsonEncode(updates),
      );
      
      debugPrint("📥 Réponse mise à jour: ${response.statusCode}");
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("❌ Erreur mise à jour profil: $e");
      return null;
    }
  }

  // Upload du logo
  Future<Map<String, dynamic>?> uploadLogo({
    required String magasinId,
    required File logoFile,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/logo/$magasinId'),
      );

      final headers = await _getMultipartHeaders();
      request.headers.addAll(headers);
      
      // Déterminer le type MIME
      String contentType = 'image/jpeg';
      if (logoFile.path.toLowerCase().endsWith('.png')) {
        contentType = 'image/png';
      } else if (logoFile.path.toLowerCase().endsWith('.gif')) {
        contentType = 'image/gif';
      } else if (logoFile.path.toLowerCase().endsWith('.webp')) {
        contentType = 'image/webp';
      }

      request.files.add(
        await http.MultipartFile.fromPath(
          'logo',
          logoFile.path,
          contentType: MediaType.parse(contentType),
        ),
      );

      debugPrint("📤 Upload du logo...");
      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      return jsonDecode(responseData);
    } catch (e) {
      debugPrint("❌ Erreur upload logo: $e");
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  // Supprimer le logo
  Future<Map<String, dynamic>?> deleteLogo(String magasinId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/logo/$magasinId'),
        headers: headers,
      );
      
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("❌ Erreur suppression logo: $e");
      return null;
    }
  }

  // Rediriger vers la page de connexion
  void _redirectToLogin() {
    debugPrint("🔄 Redirection vers la page de connexion...");
    // Cette méthode sera appelée depuis le contexte Flutter
    // Vous pouvez utiliser un gestionnaire d'état global ou un stream
  }
}