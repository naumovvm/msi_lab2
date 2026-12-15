import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';

class MealApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> fetchCategories() async {
    final response = await http.get(Uri.parse('$_baseUrl/categories.php'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> categoriesJson = data['categories'] ?? [];
      return categoriesJson.map((json) => Category.fromJson(json)).toList();
    } else {
      throw Exception(
        'Failed to load categories (Status: ${response.statusCode})',
      );
    }
  }
}
