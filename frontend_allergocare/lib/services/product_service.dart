import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductService {
  final String url = "http://172.16.13.146:8000/api/products/add";

  Future<bool> uploadProduct(String nom, String desc, List<String> cats, String storeId) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nom": nom,
          "description": desc,
          "categories": cats,
          "magasinId": storeId
        }),
      );
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }
}