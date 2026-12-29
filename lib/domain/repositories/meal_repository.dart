import '../entities/category.dart';
import '../entities/meal.dart';
import '../entities/meal_summary.dart';

/// Contrat d'accès aux recettes distantes (couche domain).
abstract interface class MealRepository {
  Future<List<Category>> getCategories();

  Future<List<MealSummary>> getMealsByCategory(String category);

  Future<Meal> getMealById(String id);

  Future<List<Meal>> searchMealsByName(String query);
}
