import '../models/meal.dart';

class FavoritesService {
  static final List<Meal> _favorites = [];

  static List<Meal> get favorites => _favorites;

  static bool isFavorite(String mealId) {
    return _favorites.any((m) => m.id == mealId);
  }

  static void toggleFavorite(Meal meal) {
    final index = _favorites.indexWhere((m) => m.id == meal.id);

    if (index >= 0) {
      _favorites.removeAt(index);
    } else {
      _favorites.add(meal);
    }
  }
}
