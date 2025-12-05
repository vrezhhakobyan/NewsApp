import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article.dart';

class NewsApiService {
  static const String _baseUrl = 'https://newsapi.org/v2/top-headlines';
  static const String _country = 'us';
  static const String _apiKey = 'd4eb5df5578644c9a09e7de8fdf26a71';

  Future<List<Article>> fetchTopHeadlines({
    String? category,
    String? query,
  }) async {
  
    print('DEBUG: API key="${_apiKey}" length=${_apiKey.length}');

    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'country': _country,
        if (category != null && category.isNotEmpty) 'category': category,
        if (query != null && query.isNotEmpty) 'q': query,
      },
    );

    try {
      final response = await http
          .get(uri, headers: {'X-Api-Key': _apiKey})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
    
        throw Exception(
          'Failed to load news: ${response.statusCode} — ${response.body}',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final articlesJson = data['articles'] as List<dynamic>;

      return articlesJson
          .map((e) => Article.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
   
      throw Exception('NewsApiService error: $e');
    }
  }
}
