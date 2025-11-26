import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/meal_api_service.dart';
import '../models/meal_detail.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  final MealDetail? initialMeal; // се користи за random рецепт

  const MealDetailScreen({
    super.key,
    required this.mealId,
    this.initialMeal,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApiService _apiService = MealApiService();
  MealDetail? _meal;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialMeal != null) {
      _meal = widget.initialMeal;
      _loading = false;
    } else {
      _loadMeal();
    }
  }

  Future<void> _loadMeal() async {
    try {
      final meal = await _apiService.getMealDetail(widget.mealId);
      setState(() {
        _meal = meal;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Грешка: $e')),
      );
    }
  }

  Future<void> _openYoutube() async {
    if (_meal == null || _meal!.youtubeUrl.isEmpty) return;
    final uri = Uri.parse(_meal!.youtubeUrl);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не може да се отвори YouTube')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final meal = _meal;

    return Scaffold(
      appBar: AppBar(
        title: Text(meal?.name ?? 'Рецепт'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : meal == null
              ? const Center(child: Text('Нема податоци за рецептот.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(meal.thumbnail),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        meal.name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${meal.category} • ${meal.area}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Состојки',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ...meal.ingredients.map(
                        (ing) => Text('• ${ing.name} - ${ing.measure}'),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Инструкции',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(meal.instructions),
                      const SizedBox(height: 16),
                      if (meal.youtubeUrl.isNotEmpty)
                        Center(
                          child: ElevatedButton.icon(
                            onPressed: _openYoutube,
                            icon: const Icon(Icons.video_library),
                            label: const Text('Погледни на YouTube'),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}
