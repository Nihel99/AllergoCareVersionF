import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/magasin.dart';
import '../models/produit.dart';
import '../models/commentaire.dart';

class MagasinService {
  // À modifier selon votre configuration
  static const String baseUrl = "http://localhost:8000/api/magasin";
  static const String serverUrl = "http://localhost:8000";

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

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
      debugPrint("📊 Récupération stats pour: $magasinId");
      
      final response = await http.get(
        Uri.parse('$baseUrl/stats/$magasinId'),
        headers: headers,
      );
      
      debugPrint("📥 Stats status: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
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
      debugPrint("📦 Récupération produits pour: $magasinId");
      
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
      }
      return [];
    } catch (e) {
      debugPrint("❌ Erreur produits: $e");
      return [];
    }
  }

  // Récupérer un produit par ID
  Future<Produit?> getProduitById(String produitId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/produit/$produitId'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['produit'] != null) {
          return Produit.fromJson(data['produit']);
        }
      }
      return null;
    } catch (e) {
      debugPrint("❌ Erreur récupération produit: $e");
      return null;
    }
  }

  // ==================== GESTION DES COMMENTAIRES ====================
  
  // Récupérer les commentaires d'un produit
  Future<List<Commentaire>> getCommentairesProduit(String produitId) async {
    try {
      final headers = await _getHeaders();
      debugPrint("💬 Récupération commentaires pour produit: $produitId");
      
      final response = await http.get(
        Uri.parse('$baseUrl/produits/$produitId/commentaires'),
        headers: headers,
      );
      
      debugPrint("📥 Commentaires status: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['commentaires'] != null) {
          return (data['commentaires'] as List)
              .map((c) => Commentaire.fromJson(c))
              .toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint("❌ Erreur récupération commentaires: $e");
      return [];
    }
  }

  // Ajouter un commentaire (par un utilisateur)
  Future<bool> ajouterCommentaire({
    required String produitId,
    required String message,
    required String utilisateurId,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/produits/$produitId/commentaires'),
        headers: headers,
        body: jsonEncode({
          'message': message,
          'utilisateur_id': utilisateurId,
        }),
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      debugPrint("❌ Erreur ajout commentaire: $e");
      return false;
    }
  }

  // Ajouter une réponse à un commentaire (par le magasin)
  Future<bool> ajouterReponseCommentaire({
    required String produitId,
    required String message,
    required String magasinId,
    String? commentaireId,
  }) async {
    try {
      final headers = await _getHeaders();
      
      Map<String, dynamic> body = {
        'message': message,
        'magasin_id': magasinId,
      };
      
      if (commentaireId != null) {
        body['commentaire_id'] = commentaireId;
      }
      
      final response = await http.post(
        Uri.parse('$baseUrl/produits/$produitId/commentaires/repondre'),
        headers: headers,
        body: jsonEncode(body),
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      debugPrint("❌ Erreur ajout réponse: $e");
      return false;
    }
  }

  // Modifier une réponse (si besoin)
  Future<bool> modifierReponseCommentaire({
    required String commentaireId,
    required String nouvelleReponse,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/commentaires/$commentaireId/reponse'),
        headers: headers,
        body: jsonEncode({
          'reponse': nouvelleReponse,
        }),
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      debugPrint("❌ Erreur modification réponse: $e");
      return false;
    }
  }

  // Supprimer un commentaire (par le magasin)
  Future<bool> supprimerCommentaire(String commentaireId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/commentaires/$commentaireId'),
        headers: headers,
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      debugPrint("❌ Erreur suppression commentaire: $e");
      return false;
    }
  }

  // Supprimer une réponse
  Future<bool> supprimerReponse(String commentaireId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/commentaires/$commentaireId/reponse'),
        headers: headers,
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      debugPrint("❌ Erreur suppression réponse: $e");
      return false;
    }
  }

  // Compter les commentaires pour un produit
  Future<int> compterCommentaires(String produitId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/produits/$produitId/commentaires/count'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['count'] ?? 0;
      }
      return 0;
    } catch (e) {
      debugPrint("❌ Erreur comptage commentaires: $e");
      return 0;
    }
  }

  // ==================== FIN GESTION COMMENTAIRES ====================

  // Ajouter un produit (Mobile)
  Future<Map<String, dynamic>?> ajouterProduit({
    required String nom,
    required String description,
    required List<String> ingredients,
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
      request.fields['ingredients'] = jsonEncode(ingredients);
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

      debugPrint("📤 Envoi produit Mobile");
      
      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      return jsonDecode(responseData);
    } catch (e) {
      debugPrint("❌ Erreur ajout produit: $e");
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  // Ajouter un produit (Web)
  Future<Map<String, dynamic>?> ajouterProduitWeb({
    required String nom,
    required String description,
    required List<String> ingredients,
    required double prix,
    required List<String> categories,
    required String magasinId,
    required Uint8List imageBytes,
    required String imageName,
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
      request.fields['ingredients'] = jsonEncode(ingredients);
      request.fields['prix'] = prix.toString();
      request.fields['categories'] = jsonEncode(categories);
      request.fields['magasinId'] = magasinId;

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
          'photo',
          imageBytes,
          filename: imageName,
          contentType: MediaType.parse(contentType),
        ),
      );

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      return jsonDecode(responseData);
    } catch (e) {
      debugPrint("❌ Erreur ajout produit web: $e");
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  // Modifier un produit (Mobile)
  Future<Map<String, dynamic>?> modifierProduit({
    required String produitId,
    required String nom,
    required String description,
    required List<String> ingredients,
    required double prix,
    required List<String> categories,
    required String magasinId,
    File? photo,
    bool? estActif,
  }) async {
    try {
      var request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/produits/$produitId'),
      );

      final headers = await _getMultipartHeaders();
      request.headers.addAll(headers);
      
      request.fields['nom'] = nom;
      request.fields['description'] = description;
      request.fields['ingredients'] = jsonEncode(ingredients);
      request.fields['prix'] = prix.toString();
      request.fields['categories'] = jsonEncode(categories);
      request.fields['magasinId'] = magasinId;
      
      if (estActif != null) {
        request.fields['estActif'] = estActif.toString();
      }

      if (photo != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'photo',
            photo.path,
            contentType: MediaType('image', 'jpeg'),
          ),
        );
      }

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      return jsonDecode(responseData);
    } catch (e) {
      debugPrint("❌ Erreur modification produit: $e");
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  // Modifier un produit (Web)
  Future<Map<String, dynamic>?> modifierProduitWeb({
    required String produitId,
    required String nom,
    required String description,
    required List<String> ingredients,
    required double prix,
    required List<String> categories,
    required String magasinId,
    Uint8List? imageBytes,
    String? imageName,
    bool? estActif,
  }) async {
    try {
      var request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/produits/$produitId'),
      );

      final headers = await _getMultipartHeaders();
      request.headers.addAll(headers);
      
      request.fields['nom'] = nom;
      request.fields['description'] = description;
      request.fields['ingredients'] = jsonEncode(ingredients);
      request.fields['prix'] = prix.toString();
      request.fields['categories'] = jsonEncode(categories);
      request.fields['magasinId'] = magasinId;
      
      if (estActif != null) {
        request.fields['estActif'] = estActif.toString();
      }

      if (imageBytes != null && imageName != null) {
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
            'photo',
            imageBytes,
            filename: imageName,
            contentType: MediaType.parse(contentType),
          ),
        );
      }

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      return jsonDecode(responseData);
    } catch (e) {
      debugPrint("❌ Erreur modification produit web: $e");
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
      debugPrint("📡 Chargement profil pour: $magasinId");
      
      final response = await http.get(
        Uri.parse('$baseUrl/profil/$magasinId'),
        headers: headers,
      );
      
      debugPrint("📥 Profil status: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['magasin'] != null) {
          return Magasin.fromJson(data['magasin']);
        }
      }
      return null;
    } catch (e) {
      debugPrint("❌ Erreur profil: $e");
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
      final response = await http.put(
        Uri.parse('$baseUrl/profil/$magasinId'),
        headers: headers,
        body: jsonEncode(updates),
      );
      
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("❌ Erreur mise à jour profil: $e");
      return null;
    }
  }

  // Upload du logo (Mobile)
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

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      return jsonDecode(responseData);
    } catch (e) {
      debugPrint("❌ Erreur upload logo: $e");
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  // Upload du logo (Web)
  Future<Map<String, dynamic>?> uploadLogoWeb({
    required String magasinId,
    required Uint8List imageBytes,
    required String imageName,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/logo/$magasinId'),
      );

      final headers = await _getMultipartHeaders();
      request.headers.addAll(headers);
      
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
          'logo',
          imageBytes,
          filename: imageName,
          contentType: MediaType.parse(contentType),
        ),
      );

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      return jsonDecode(responseData);
    } catch (e) {
      debugPrint("❌ Erreur upload logo web: $e");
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
}