import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/meal_detail.dart';

class MealApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<MealDetail> fetchMealDetail(String id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/lookup.php?i=${Uri.encodeComponent(id)}'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic>? mealsJson = data['meals'];
      if (mealsJson == null || mealsJson.isEmpty) {
        throw Exception('Recipe not found');
      }
      return MealDetail.fromJson(mealsJson.first);
    } else {
      throw Exception(
        'Failed to load recipe details (Status: ${response.statusCode})',
      );
    }
  }

  Future<MealDetail> fetchRandomMeal() async {
    final response = await http.get(Uri.parse('$_baseUrl/random.php'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic>? mealsJson = data['meals'];
      if (mealsJson == null || mealsJson.isEmpty) {
        throw Exception('Random recipe not found');
      }
      return MealDetail.fromJson(mealsJson.first);
    } else {
      throw Exception(
        'Failed to load random recipe (Status: ${response.statusCode})',
      );
    }
  }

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

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/filter.php?c=${Uri.encodeComponent(category)}'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic> mealsJson = data['meals'] ?? [];
      return mealsJson.map((json) => Meal.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load meals (Status: ${response.statusCode})');
    }
  }

  Future<List<Meal>> searchMealsInCategory(
    String query,
    String category,
  ) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/search.php?s=${Uri.encodeComponent(query)}'),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      final List<dynamic>? mealsJson = data['meals'];
      if (mealsJson == null) return [];

      return mealsJson
          .map((json) => Meal.fromJson(json))
          .where(
            (meal) => meal.category?.toLowerCase() == category.toLowerCase(),
          )
          .toList();
    } else {
      throw Exception(
        'Failed to search meals (Status: ${response.statusCode})',
      );
    }
  }
}
