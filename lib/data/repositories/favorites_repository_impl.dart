import '../../domain/entities/meal_summary.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/local_storage_data_source.dart';
import '../models/meal_summary_model.dart';

/// Implémentation locale de [FavoritesRepository].
class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl(this._localDataSource);

  final LocalStorageDataSource _localDataSource;

  @override
  Future<List<MealSummary>> getFavorites() async {
    final models = await _localDataSource.readFavorites();
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<void> saveFavorites(List<MealSummary> favorites) async {
    final models = favorites
        .map(MealSummaryModel.fromEntity)
        .toList(growable: false);
    await _localDataSource.writeFavorites(models);
  }
}
