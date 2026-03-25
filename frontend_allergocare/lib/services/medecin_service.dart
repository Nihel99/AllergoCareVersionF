import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medecin.dart';

class MedecinService {
  static const String baseUrl = "http://localhost:8000/api/medecin";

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

  Future<Medecin?> getProfilMedecin(String email) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/profil/$email'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['succes'] == true && data['medecin'] != null) {
          return Medecin.fromJson(data['medecin']);
        }
      }
      return null;
    } catch (e) {
      print('❌ Erreur getProfilMedecin: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> mettreAJourProfil({
    required String email,
    String? telephone,
    String? adresse,
  }) async {
    try {
      final headers = await _getHeaders();
      
      final Map<String, dynamic> updates = {};
      if (telephone != null) updates['telephoneCabinet'] = telephone;
      if (adresse != null) updates['adresseCabinet'] = adresse;
      
      final response = await http.put(
        Uri.parse('$baseUrl/profil/$email'),
        headers: headers,
        body: jsonEncode(updates),
      );
      
      return jsonDecode(response.body);
    } catch (e) {
      print('❌ Erreur mise à jour profil: $e');
      return null;
    }
  }

  // ✅ CORRIGÉ : Upload photo avec meilleure gestion d'erreur
  Future<Map<String, dynamic>?> uploadPhotoProfil({
    required String email,
    required File photoFile,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/profil/$email/photo'),
      );

      final headers = await _getMultipartHeaders();
      request.headers.addAll(headers);
      
      request.files.add(
        await http.MultipartFile.fromPath(
          'photo',
          photoFile.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      // ✅ Vérifier que la réponse est bien du JSON
      if (response.statusCode == 200) {
        try {
          return jsonDecode(response.body);
        } catch (e) {
          print('❌ Réponse non-JSON reçue: ${response.body}');
          return {'success': false, 'message': 'Format de réponse invalide'};
        }
      } else {
        print('❌ Erreur ${response.statusCode}: ${response.body}');
        return {'success': false, 'message': 'Erreur ${response.statusCode}'};
      }
    } catch (e) {
      print('❌ Erreur upload photo: $e');
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }

  // ✅ CORRIGÉ : Upload photo web avec meilleure gestion d'erreur
  Future<Map<String, dynamic>?> uploadPhotoProfilWeb({
    required String email,
    required Uint8List imageBytes,
    required String imageName,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/profil/$email/photo'),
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
          'photo',
          imageBytes,
          filename: imageName,
          contentType: MediaType.parse(contentType),
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      // ✅ Vérifier que la réponse est bien du JSON
      if (response.statusCode == 200) {
        try {
          return jsonDecode(response.body);
        } catch (e) {
          print('❌ Réponse non-JSON reçue: ${response.body}');
          return {'success': false, 'message': 'Format de réponse invalide'};
        }
      } else {
        print('❌ Erreur ${response.statusCode}: ${response.body}');
        return {'success': false, 'message': 'Erreur ${response.statusCode}'};
      }
    } catch (e) {
      print('❌ Erreur upload photo web: $e');
      return {'success': false, 'message': 'Erreur de connexion'};
    }
  }
}