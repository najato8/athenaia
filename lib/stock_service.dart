import 'dart:convert';
import 'package:http/http.dart' as http;
import 'article.dart';

// Service to fetch articles
class StockService {
  static Future<List<Article>> getArticles() async {
    final response = await http.get(
      Uri.parse('http://127.0.0.1:8000/articles'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Article.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load articles');
    }
  }
}
