import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  // Récupérer tous les produits de tous les magasins
  Future<List<Produit>> getTousLesProduits() async {
    try {
      final headers = await _getHeaders();
      debugPrint("📦 Récupération de tous les produits");
      
      final response = await http.get(
        Uri.parse('$baseUrl/produits'),
        headers: headers,
      );
      
      debugPrint("📥 Tous les produits status: ${response.statusCode}");
      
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
      debugPrint("❌ Erreur récupération tous les produits: $e");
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
        Uri.parse('http://localhost:8000/api/personne-allergique/produits/$produitId/commentaires'),
        headers: headers,
      );
      
      debugPrint("📥 Commentaires status: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        List commentairesJson = [];
        if (data is List) {
          commentairesJson = data;
        } else if (data['commentaires'] is List) {
          commentairesJson = data['commentaires'];
        } else if (data['data'] is List) {
          commentairesJson = data['data'];
        } else if (data['data'] is Map && data['data']['commentaires'] is List) {
          commentairesJson = data['data']['commentaires'];
        }

        if (commentairesJson.isNotEmpty) {
          return commentairesJson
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
Future<bool> ajouterCommentaire(
    String produitId,
    String magasinId,
    String utilisateurId,
    String nom,
    String produitNom,
    String texte,
  ) async {
    try {
      final headers = await _getHeaders();
      // Use personne-allergique endpoint for user comments, not magasin endpoint
      final response = await http.post(
        Uri.parse('http://localhost:8000/api/personne-allergique/produits/$produitId/commentaires'),
        headers: headers,
        body: jsonEncode({
          'magasinId': magasinId,
          'produitId': produitId,
          'produitNom': produitNom,
          'utilisateurId': utilisateurId,
          'utilisateurNom': nom,
          'message': texte,
          'titre': 'Nouveau commentaire',
          'type': 'commentaire',
        }),
      );

      debugPrint('📥 Ajouter commentaire status: ${response.statusCode}');
      debugPrint('📥 Ajouter commentaire response: ${response.body}');
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      debugPrint('❌ Erreur ajout commentaire: $e');
      return false;
    }
  }

  // Répondre à une réponse du magasin (par l'utilisateur)
  Future<bool> repondreCommentaire(String produitId, String commentaireId, String texteReponse, String utilisateurId, String utilisateurNom) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('http://localhost:8000/api/personne-allergique/produits/$produitId/commentaires/$commentaireId/repondre'),
        headers: headers,
        body: jsonEncode({
          'message': texteReponse,
          'utilisateurId': utilisateurId,
          'utilisateurNom': utilisateurNom,
        }),
      );
      debugPrint('📥 Répondre commentaire status: ${response.statusCode}');
      debugPrint('📥 Répondre commentaire response: ${response.body}');
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      debugPrint('❌ Erreur réponse commentaire utilisateur: $e');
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
      
      // Essayer d'abord avec commentaireId dans le corps
      final List<String> endpoints = [];
      
      // Option 1: commentaireId dans le corps
      endpoints.add('$baseUrl/produits/$produitId/commentaires/repondre');
      
      // Option 2: commentaireId dans l'URL
      if (commentaireId != null && commentaireId.isNotEmpty) {
        endpoints.add('$baseUrl/produits/$produitId/commentaires/$commentaireId/repondre');
      }

      for (final endpoint in endpoints) {
        final body = {
          'message': message,
          'magasinId': magasinId,
          if (commentaireId != null && commentaireId.isNotEmpty && !endpoint.contains(commentaireId)) 
            'commentaireId': commentaireId,
        };
        
        debugPrint('📤 Tentative réponse commentaire - Endpoint: $endpoint');
        debugPrint('📤 Body: ${jsonEncode(body)}');
        
        final response = await http.post(
          Uri.parse(endpoint),
          headers: headers,
          body: jsonEncode(body),
        );
        
        debugPrint('📥 Status: ${response.statusCode}');
        debugPrint('📥 Response: ${response.body}');
        
        if (response.statusCode == 200 || response.statusCode == 201) {
          try {
            final data = jsonDecode(response.body);
            if (data['success'] == true) {
              return true;
            }
          } catch (e) {
            debugPrint('⚠️ Erreur parsing réponse: $e');
            return response.statusCode == 201; 
          }
        }
        
        // Ne continue que si c'est 404 (endpoint non trouvé)
        if (response.statusCode != 404) {
          return false;
        }
      }
      
      return false;
    } catch (e) {
      debugPrint("❌ Erreur ajout réponse: $e");
      return false;
    }
  }

  // Modifier une réponse (si besoin)
  Future<bool> modifierReponseCommentaire({
    required String produitId,
    required String commentaireId,
    required String nouvelleReponse,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/produits/$produitId/commentaires/$commentaireId/reponse'),
        headers: headers,
        body: jsonEncode({
          'message': nouvelleReponse,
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
  Future<bool> supprimerCommentaire(String produitId, String commentaireId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/produits/$produitId/commentaires/$commentaireId'),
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
  Future<bool> supprimerReponse(String produitId, String commentaireId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/produits/$produitId/commentaires/$commentaireId/reponse'),
        headers: headers,
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      debugPrint("❌ Erreur suppression réponse: $e");
      return false;
    }
  }

  Future<bool> modifierCommentaireUtilisateur(String produitId, String commentaireId, String message) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('http://localhost:8000/api/personne-allergique/produits/$produitId/commentaires/$commentaireId'),
        headers: headers,
        body: jsonEncode({
          'message': message,
        }),
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      debugPrint("❌ Erreur modification commentaire utilisateur: $e");
      return false;
    }
  }

  Future<bool> supprimerCommentaireUtilisateur(String produitId, String commentaireId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('http://localhost:8000/api/personne-allergique/produits/$produitId/commentaires/$commentaireId'),
        headers: headers,
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      debugPrint("❌ Erreur suppression commentaire utilisateur: $e");
      return false;
    }
  }

  Future<bool> modifierReponseUtilisateur(String produitId, String commentaireId, String message, String utilisateurNom) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('http://localhost:8000/api/personne-allergique/produits/$produitId/commentaires/$commentaireId/reponse-utilisateur'),
        headers: headers,
        body: jsonEncode({
          'message': message,
          'utilisateurNom': utilisateurNom,
        }),
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      debugPrint("❌ Erreur modification réponse utilisateur: $e");
      return false;
    }
  }

  Future<bool> supprimerReponseUtilisateur(String produitId, String commentaireId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('http://localhost:8000/api/personne-allergique/produits/$produitId/commentaires/$commentaireId/reponse-utilisateur'),
        headers: headers,
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      debugPrint("❌ Erreur suppression réponse utilisateur: $e");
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

  // ==================== GESTION COMMANDES ====================

 // Dans magasin_service.dart

Future<bool> creerCommande(
  String produitId,
  String magasinId, {
  String? utilisateurId,
  int? quantite,
  String? adresseLivraison,
}) async {
  try {
    final headers = await _getHeaders();
    final body = {
      'produitId': produitId,
      'magasinId': magasinId,
      if (utilisateurId != null) 'utilisateurId': utilisateurId,
      if (quantite != null) 'quantite': quantite,
      if (adresseLivraison != null) 'adresseLivraison': adresseLivraison,
    };

    final List<String> endpoints = [
      '$baseUrl/commandes/ajouter',
      '$baseUrl/commander',
      '$baseUrl/produits/$produitId/commander',
      '$baseUrl/produits/$produitId/commande',
      '$baseUrl/commandes',
      '$baseUrl/produits/$produitId/commandes',
    ];

    for (final endpoint in endpoints) {
      final response = await http.post(
        Uri.parse(endpoint),
        headers: headers,
        body: jsonEncode(body),
      );
      debugPrint('📥 Commande endpoint: $endpoint');
      debugPrint('📥 Commande status: ${response.statusCode}');
      debugPrint('📥 Commande response: ${response.body}');
      if (response.statusCode == 201 || response.statusCode == 200) {
        return true;
      }
      if (response.statusCode != 404) {
        return false;
      }
    }

    return false;
  } catch (e) {
    debugPrint('❌ Erreur commande: $e');
    return false;
  }
}

  Future<Map<String, dynamic>?> getCommandeDetail(String commandeId) async {
    try {
      final headers = await _getHeaders();
      final endpoints = [
        '$baseUrl/commandes/$commandeId',
        '$baseUrl/commande/$commandeId',
        '$baseUrl/magasin/commande/$commandeId',
        '$baseUrl/commandes/details/$commandeId',
        '$baseUrl/commandes/detail/$commandeId',
        '$baseUrl/commandes/info/$commandeId',
        '$baseUrl/commandes/commande/$commandeId',
        '$baseUrl/produits/$commandeId/commandes',
        '$serverUrl/api/commandes/$commandeId',
        '$serverUrl/api/commande/$commandeId',
        '$serverUrl/api/magasin/commande/$commandeId',
        '$serverUrl/api/magasin/commandes/$commandeId',
      ];

      for (final endpoint in endpoints) {
        final response = await http.get(
          Uri.parse(endpoint),
          headers: headers,
        );

        debugPrint('📥 Détail commande endpoint: $endpoint');
        debugPrint('📥 Détail commande status: ${response.statusCode}');
        debugPrint('📥 Détail commande response: ${response.body}');

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data is Map<String, dynamic>) {
            if (data['commande'] is Map<String, dynamic>) {
              return Map<String, dynamic>.from(data['commande']);
            }
            if (data['order'] is Map<String, dynamic>) {
              return Map<String, dynamic>.from(data['order']);
            }
            if (data['data'] is Map<String, dynamic>) {
              return Map<String, dynamic>.from(data['data']);
            }
            return data;
          }
          if (data is List && data.isNotEmpty && data.first is Map<String, dynamic>) {
            return Map<String, dynamic>.from(data.first);
          }
        }

        if (response.statusCode != 404) {
          break;
        }
      }
    } catch (e) {
      debugPrint('❌ Erreur récupération détail commande: $e');
    }

    return null;
  }

  Future<List<Map<String, dynamic>>> getCommandesMagasin(String magasinId) async {
    try {
      final headers = await _getHeaders();
      final endpoints = [
        '$baseUrl/commandes',
        '$baseUrl/commandes/magasin/$magasinId',
        '$baseUrl/magasin/$magasinId/commandes',
        '$baseUrl/commandes?magasinId=$magasinId',
        '$serverUrl/api/magasin/commandes',
        '$serverUrl/api/magasin/commandes?magasinId=$magasinId',
        '$serverUrl/api/commandes?magasinId=$magasinId',
        '$serverUrl/api/commandes',
      ];

      for (final endpoint in endpoints) {
        final response = await http.get(
          Uri.parse(endpoint),
          headers: headers,
        );

        debugPrint('📥 Commandes magasin endpoint: $endpoint');
        debugPrint('📥 Commandes magasin status: ${response.statusCode}');
        debugPrint('📥 Commandes magasin response: ${response.body}');

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          List commandesJson = [];

          if (data is List) {
            commandesJson = data;
          } else if (data['commandes'] is List) {
            commandesJson = data['commandes'];
          } else if (data['data'] is List) {
            commandesJson = data['data'];
          } else if (data['data'] is Map && data['data']['commandes'] is List) {
            commandesJson = data['data']['commandes'];
          }

          if (commandesJson.isNotEmpty) {
            return commandesJson
                .where((item) => item is Map<String, dynamic>)
                .map((item) => Map<String, dynamic>.from(item as Map<String, dynamic>))
                .toList();
          }

          if (data is Map<String, dynamic>) {
            return [data];
          }
        }

        if (response.statusCode != 404) {
          break;
        }
      }
    } catch (e) {
      debugPrint('❌ Erreur récupération commandes magasin: $e');
    }

    return [];
  }

  // Liker un produit
  Future<bool> likerProduit(
    String produitId,
    String utilisateurId, {
    String? magasinId,
  }) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/produits/$produitId/like'),
        headers: headers,
        body: jsonEncode({
          'produitId': produitId,
          'utilisateurId': utilisateurId,
          if (magasinId != null) 'magasinId': magasinId,
        }),
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true || response.statusCode == 200;
    } catch (e) {
      debugPrint("❌ Erreur like produit: $e");
      return false;
    }
  }
  // ==================== GESTION DES NOTIFICATIONS ====================

  // Récupérer les notifications du magasin
  Future<List<Map<String, dynamic>>> getNotificationsMagasin() async {
    try {
      final headers = await _getHeaders();
      debugPrint("🔔 Récupération notifications magasin");
      
      final response = await http.get(
        Uri.parse('$baseUrl/notifications'),
        headers: headers,
      );
      
      debugPrint("📥 Notifications status: ${response.statusCode}");
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['notifications'] != null) {
          return List<Map<String, dynamic>>.from(data['notifications']);
        }
      }
      return [];
    } catch (e) {
      debugPrint("❌ Erreur récupération notifications: $e");
      return [];
    }
  }

  // Marquer une notification comme lue
  Future<bool> marquerNotificationLue(String notificationId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/notifications/$notificationId/lue'),
        headers: headers,
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      debugPrint("❌ Erreur marquage notification lue: $e");
      return false;
    }
  }

  // Compter les notifications non lues
  Future<int> compterNotificationsNonLues() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/notifications/count'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['count'] ?? 0;
      }
      return 0;
    } catch (e) {
      debugPrint("❌ Erreur comptage notifications: $e");
      return 0;
    }
  }}