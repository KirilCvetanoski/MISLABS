import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal_summary.dart';
import '../models/meal_detail.dart';

class MealApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<List<Category>> getCategories() async {
    final uri = Uri.parse('$_baseUrl/categories.php');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Грешка при вчитување категории');
    }

    final data = jsonDecode(response.body);
    final List list = data['categories'] ?? [];
    return list.map((e) => Category.fromJson(e)).toList();
  }

  Future<List<MealSummary>> getMealsByCategory(String category) async {
    final uri = Uri.parse('$_baseUrl/filter.php?c=$category');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Грешка при вчитување јадења');
    }

    final data = jsonDecode(response.body);
    final List list = data['meals'] ?? [];
    return list.map((e) => MealSummary.fromJson(e)).toList();
  }

  Future<MealDetail> getMealDetail(String id) async {
    final uri = Uri.parse('$_baseUrl/lookup.php?i=$id');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Грешка при вчитување рецепт');
    }

    final data = jsonDecode(response.body);
    final List list = data['meals'] ?? [];
    if (list.isEmpty) {
      throw Exception('Рецептот не е пронајден');
    }
    return MealDetail.fromJson(list.first);
  }

  Future<MealDetail> getRandomMeal() async {
    final uri = Uri.parse('$_baseUrl/random.php');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Грешка при вчитување рандом рецепт');
    }

    final data = jsonDecode(response.body);
    final List list = data['meals'] ?? [];
    if (list.isEmpty) {
      throw Exception('Нема рандом рецепт');
    }
    return MealDetail.fromJson(list.first);
  }
}
