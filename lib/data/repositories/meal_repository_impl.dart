import '../../domain/entities/category.dart';
import '../../domain/entities/meal.dart';
import '../../domain/entities/meal_summary.dart';
import '../../domain/repositories/meal_repository.dart';
import '../datasources/meal_db_remote_data_source.dart';

/// Implémentation de [MealRepository] reposant sur l'API TheMealDB.
class MealRepositoryImpl implements MealRepository {
  MealRepositoryImpl(this._remoteDataSource);

  final MealDbRemoteDataSource _remoteDataSource;

  @override
  Future<List<Category>> getCategories() async {
    final models = await _remoteDataSource.fetchCategories();
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<List<MealSummary>> getMealsByCategory(String category) async {
    final models = await _remoteDataSource.fetchMealsByCategory(category);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<Meal> getMealById(String id) async {
    final model = await _remoteDataSource.fetchMealById(id);
    return model.toEntity();
  }

  @override
  Future<List<Meal>> searchMealsByName(String query) async {
    final models = await _remoteDataSource.searchMealsByName(query);
    return models.map((model) => model.toEntity()).toList(growable: false);
  }
}
