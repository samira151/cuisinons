import '../entities/meal_summary.dart';

/// Contrat de persistance locale des recettes favorites.
abstract interface class FavoritesRepository {
  Future<List<MealSummary>> getFavorites();

  Future<void> saveFavorites(List<MealSummary> favorites);
}
