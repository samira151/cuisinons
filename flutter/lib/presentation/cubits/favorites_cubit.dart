import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/meal_summary.dart';
import '../../domain/repositories/favorites_repository.dart';

class FavoritesState extends Equatable {
  const FavoritesState({
    this.items = const [],
    this.isLoaded = false,
  });

  final List<MealSummary> items;
  final bool isLoaded;

  bool isFavorite(String mealId) => items.any((item) => item.id == mealId);

  @override
  List<Object?> get props => [items, isLoaded];
}

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this._repository) : super(const FavoritesState());

  final FavoritesRepository _repository;

  Future<void> load() async {
    final saved = await _repository.getFavorites();
    emit(FavoritesState(items: saved, isLoaded: true));
  }

  Future<void> toggleFavorite(MealSummary meal) async {
    final exists = state.isFavorite(meal.id);
    final updated = exists
        ? state.items.where((item) => item.id != meal.id).toList(growable: false)
        : [meal, ...state.items];
    emit(FavoritesState(items: updated, isLoaded: true));
    await _repository.saveFavorites(updated);
  }
}
