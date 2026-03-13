import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recette.dart';

class PostService {
  static const String baseUrl = "http://172.16.13.146:8000/api";
  static Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('token');
    } catch (e) {
      print('❌ Erreur getToken: $e');
      return null;
    }
  }

  static Future<List<Recette>> getMesRecettes(String email) async {
    try {
      print('📤 Récupération des recettes pour: $email');
      final response = await http.get(
        Uri.parse('$baseUrl/posts/recettes/auteur/$email'),
        headers: {'Content-Type': 'application/json'},
      );
      
      print('📥 Status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        print('✅ ${data.length} recettes trouvées');
        return data.map((json) => Recette.fromJson(json)).toList();
      } else {
        print('❌ Erreur: ${response.statusCode} - ${response.body}');
      }
      return [];
    } catch (e) {
      print('❌ Erreur getMesRecettes: $e');
      return [];
    }
  }

  static Future<Map<String, dynamic>> envoyerRecette({
    required String titre,
    required String email,
    required XFile image,
    required List<String> ingredients,
    required List<String> etapes,
  }) async {
    try {
      print('📤 Envoi de recette: $titre');
      print('   Ingrédients: $ingredients');
      print('   Étapes: $etapes');
      
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/posts/recettes/publier'),
      );

      request.fields['titre'] = titre;
      request.fields['auteurEmail'] = email;
      request.fields['ingredients'] = jsonEncode(ingredients);
      request.fields['etapes'] = jsonEncode(etapes);

      // Lire les bytes de l'image
      final bytes = await image.readAsBytes();
      print('📸 Image: ${bytes.length} bytes');
      
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: 'recette_${DateTime.now().millisecondsSinceEpoch}.jpg',
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      print('📥 Status: ${response.statusCode}');
      
      if (response.statusCode == 201) {
        print('✅ Recette publiée avec succès!');
        return {
          'success': true,
          'message': 'Recette publiée avec succès',
          'data': jsonDecode(response.body)
        };
      } else {
        print('❌ Erreur: ${response.body}');
        return {
          'success': false,
          'message': 'Erreur ${response.statusCode}: ${response.body}'
        };
      }
    } catch (e) {
      print('❌ Erreur envoyerRecette: $e');
      return {
        'success': false,
        'message': 'Erreur de connexion: $e'
      };
    }
  }

  // Méthode utilitaire pour vérifier la connexion au serveur
  static Future<bool> testConnexion() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:8000/'),
      ).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Serveur non accessible: $e');
      return false;
    }
  }
}