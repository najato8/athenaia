import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/';

  static Future<List<dynamic>> fetchArticles() async {
    final response = await http.get(Uri.parse('$baseUrl/articles'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load articles');
    }
  }

  static Future<List<dynamic>> fetchStock() async {
    final response = await http.get(Uri.parse('$baseUrl/stock'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load stock');
    }
  }

  static Future<List<dynamic>> fetchRecommendations() async {
    final response = await http.get(Uri.parse('$baseUrl/recommend'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load recommendations');
    }
  }
}