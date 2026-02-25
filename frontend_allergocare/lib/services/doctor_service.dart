import 'dart:convert';
import 'package:http/http.dart' as http;

class DoctorService {
  // Remplace l'adresse IP par celle de ton serveur Node.js
  // Si tu testes sur Edge/Chrome, 'localhost' ou '127.0.0.1' fonctionne.
  final String baseUrl = "http://localhost:5000/api/doctors"; 

  Future<List<dynamic>> getAllDoctors() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/all'));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Erreur serveur: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Impossible de contacter le serveur : $e');
    }
  }
}