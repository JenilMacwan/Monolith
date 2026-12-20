import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:testapp/model/article_model.dart';

class NewsService {
  static const String _baseUrl = 'https://content.guardianapis.com/search';
  static const String _apiKey = String.fromEnvironment(
    'GUARDIAN_API_KEY',
    defaultValue: 'test',
  );

  static const Map<String, String> sectionMap = {
    'Sports': 'sport',
    'Health': 'society',
    'Politics': 'politics',
    'Art': 'artanddesign',
    'Food': 'food',
    'Science': 'science',
    'Business': 'business',
    'Technology': 'technology',
  };

  Future<List<Article>> fetchArticles({
    String? category,
    String? sectionId,
    String? query,
    int pageSize = 15,
    bool oldestFirst = false,
  }) async {
    final params = <String, String>{
      'api-key': _apiKey,
      'show-fields': 'thumbnail,byline,bodyText,trailText',
      'page-size': '$pageSize',
      'order-by': oldestFirst ? 'oldest' : 'newest',
    };

    if (sectionId != null && sectionId.isNotEmpty) {
      params['section'] = sectionId;
    } else if (category != null && sectionMap.containsKey(category)) {
      params['section'] = sectionMap[category]!;
    }
    if (query != null && query.trim().isNotEmpty) {
      params['q'] = query.trim();
    }

    final uri = Uri.parse(_baseUrl).replace(queryParameters: params);
    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Failed to load news (${response.statusCode})');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = (data['response']['results'] as List<dynamic>?) ?? [];

    return results
        .map((item) => Article.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
