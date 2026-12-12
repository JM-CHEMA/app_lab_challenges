import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

/// Retrieves paginated public catalog data.
class CatalogService {
  Future<Map<String, dynamic>> products(
    String query,
    String category,
    int skip,
  ) async {
    final path = query.isNotEmpty
        ? '/products/search'
        : category.isEmpty
        ? '/products'
        : '/products/category/${Uri.encodeComponent(category)}';
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path').replace(
      queryParameters: {
        'limit': '20',
        'skip': '$skip',
        if (query.isNotEmpty) 'q': query,
      },
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw Exception('Catalog unavailable');
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<List<String>> categories() async {
    final response = await http
        .get(Uri.parse('${AppConfig.apiBaseUrl}/products/category-list'))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) throw Exception('Categories unavailable');
    return (jsonDecode(response.body) as List).cast<String>();
  }
}
