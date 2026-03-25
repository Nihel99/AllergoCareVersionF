import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/publication.dart';
import '../models/commentaire.dart';

class PostService {
  static const String baseUrl = "http://localhost:8000/api";

  static Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('token');
    } catch (e) {
      print('❌ Erreur getToken: $e');
      return null;
    }
  }

  static Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, String>> _getMultipartHeaders() async {
    final token = await getToken();
    return {
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ==================== PUBLICATIONS ====================

  // Publier une publication avec image
  static Future<Map<String, dynamic>> publierPublication({
    required String titre,
    required String contenu,
    required String email,
    XFile? image,
    String couleur = '#4CAF86',
    int taillePolice = 14,
    List<String> allergies = const [],
  }) async {
    try {
      print('📤 Publication: $titre');
      print('📋 Allergies: $allergies');
      
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/posts/publier'),
      );

      final headers = await _getMultipartHeaders();
      request.headers.addAll(headers);
      
      request.fields['titre'] = titre;
      request.fields['contenu'] = contenu;
      request.fields['auteurEmail'] = email;
      request.fields['couleur'] = couleur;
      request.fields['taillePolice'] = taillePolice.toString();
      request.fields['allergies'] = jsonEncode(allergies);

      if (image != null) {
        final bytes = await image.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            bytes,
            filename: 'publication_${DateTime.now().millisecondsSinceEpoch}.jpg',
            contentType: MediaType('image', 'jpeg'),
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 201) {
        return {'success': true, 'message': 'Publication réussie'};
      } else {
        return {'success': false, 'message': 'Erreur ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  // Publier une publication sans image
  static Future<Map<String, dynamic>> publierPublicationSansImage({
    required String titre,
    required String contenu,
    required String email,
    String couleur = '#4CAF86',
    int taillePolice = 14,
    List<String> allergies = const [],
  }) async {
    try {
      print('📤 Publication sans image: $titre');
      print('📋 Allergies: $allergies');
      
      final response = await http.post(
        Uri.parse('$baseUrl/posts/publier'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'titre': titre,
          'contenu': contenu,
          'auteurEmail': email,
          'couleur': couleur,
          'taillePolice': taillePolice,
          'allergies': allergies,
        }),
      );
      
      if (response.statusCode == 201) {
        return {'success': true, 'message': 'Publication réussie'};
      } else {
        return {'success': false, 'message': 'Erreur ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  // ✅ MODIFIER une publication avec image
  static Future<Map<String, dynamic>> modifierPublication({
    required String publicationId,
    required String titre,
    required String contenu,
    required String email,
    XFile? image,
    String couleur = '#4CAF86',
    int taillePolice = 14,
    List<String> allergies = const [],
  }) async {
    try {
      print('📝 Modification publication: $publicationId');
      print('📋 Allergies: $allergies');
      
      var request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/posts/$publicationId'),
      );

      final headers = await _getMultipartHeaders();
      request.headers.addAll(headers);
      
      request.fields['titre'] = titre;
      request.fields['contenu'] = contenu;
      request.fields['auteurEmail'] = email;
      request.fields['couleur'] = couleur;
      request.fields['taillePolice'] = taillePolice.toString();
      request.fields['allergies'] = jsonEncode(allergies);

      if (image != null) {
        final bytes = await image.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes(
            'image',
            bytes,
            filename: 'publication_${DateTime.now().millisecondsSinceEpoch}.jpg',
            contentType: MediaType('image', 'jpeg'),
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Publication modifiée avec succès'};
      } else {
        return {'success': false, 'message': 'Erreur ${response.statusCode}'};
      }
    } catch (e) {
      print('❌ Erreur modification: $e');
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  // ✅ MODIFIER une publication sans image
  static Future<Map<String, dynamic>> modifierPublicationSansImage({
    required String publicationId,
    required String titre,
    required String contenu,
    required String email,
    String couleur = '#4CAF86',
    int taillePolice = 14,
    List<String> allergies = const [],
  }) async {
    try {
      print('📝 Modification publication sans image: $publicationId');
      
      final response = await http.put(
        Uri.parse('$baseUrl/posts/$publicationId'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'titre': titre,
          'contenu': contenu,
          'auteurEmail': email,
          'couleur': couleur,
          'taillePolice': taillePolice,
          'allergies': allergies,
        }),
      );
      
      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Publication modifiée avec succès'};
      } else {
        return {'success': false, 'message': 'Erreur ${response.statusCode}'};
      }
    } catch (e) {
      print('❌ Erreur modification: $e');
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  // Supprimer une publication
  static Future<bool> supprimerPublication(String publicationId) async {
    try {
      print('🗑️ Suppression publication: $publicationId');
      
      final response = await http.delete(
        Uri.parse('$baseUrl/posts/$publicationId'),
        headers: await _getHeaders(),
      );
      
      if (response.statusCode == 200) {
        print('✅ Publication supprimée avec succès');
        return true;
      } else {
        print('❌ Erreur suppression: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Erreur suppression: $e');
      return false;
    }
  }

  // Récupérer toutes les publications
  static Future<List<Publication>> getToutesPublications() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/posts/toutes'),
        headers: await _getHeaders(),
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Publication.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Récupérer les publications d'un auteur
  static Future<List<Publication>> getPublicationsParAuteur(String email) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/posts/auteur/$email'),
        headers: await _getHeaders(),
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Publication.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // ==================== COMMENTAIRES ====================

  // Récupérer les commentaires d'une publication
  static Future<List<Commentaire>> getCommentairesPublication(String publicationId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/posts/publications/$publicationId/commentaires'),
        headers: await _getHeaders(),
      );
      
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
      print('❌ Erreur récupération commentaires: $e');
      return [];
    }
  }

  // Ajouter un commentaire à une publication
  static Future<bool> ajouterCommentaire({
    required String publicationId,
    required String message,
    required String utilisateurId,
    String utilisateurNom = "Utilisateur",
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/posts/publications/$publicationId/commentaires'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'message': message,
          'utilisateurId': utilisateurId,
          'utilisateurNom': utilisateurNom,
        }),
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      print('❌ Erreur ajout commentaire: $e');
      return false;
    }
  }

  // Ajouter une réponse à un commentaire
  static Future<bool> ajouterReponseCommentaire({
    required String publicationId,
    required String message,
    required String auteurId,
    String? commentaireId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/posts/publications/$publicationId/commentaires/repondre'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'message': message,
          'auteurId': auteurId,
          if (commentaireId != null) 'commentaireId': commentaireId,
        }),
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      print('❌ Erreur ajout réponse: $e');
      return false;
    }
  }

  // ==================== LIKES ET ENREGISTREMENTS ====================

  // Ajouter un like à une publication
  static Future<bool> ajouterLike(String publicationId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/posts/publications/$publicationId/like'),
        headers: await _getHeaders(),
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      print('❌ Erreur ajout like: $e');
      return false;
    }
  }

  // Enregistrer une publication
  static Future<bool> enregistrerPublication(String publicationId, String utilisateurId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/posts/publications/$publicationId/save'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'utilisateurId': utilisateurId,
        }),
      );
      
      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (e) {
      print('❌ Erreur enregistrement: $e');
      return false;
    }
  }

  // ==================== MÉTHODES UTILITAIRES ====================

  // Vérifier la connexion au serveur
  static Future<bool> testConnexion() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:8000/'),
      ).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Formater une date relative
  static String formatDateRelative(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}j';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}min';
    } else {
      return 'À l\'instant';
    }
  }
}