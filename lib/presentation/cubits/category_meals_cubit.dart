import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/meal_summary.dart';
import '../../domain/repositories/meal_repository.dart';

/// États de la liste des recettes d'une catégorie.
sealed class CategoryMealsState extends Equatable {
  const CategoryMealsState();

  @override
  List<Object?> get props => const [];
}

final class CategoryMealsInitial extends CategoryMealsState {
  const CategoryMealsInitial();
}

final class CategoryMealsLoading extends CategoryMealsState {
  const CategoryMealsLoading();
}

final class CategoryMealsLoaded extends CategoryMealsState {
  const CategoryMealsLoaded(this.meals);

  final List<MealSummary> meals;

  @override
  List<Object?> get props => [meals];
}

final class CategoryMealsEmpty extends CategoryMealsState {
  const CategoryMealsEmpty();
}

final class CategoryMealsError extends CategoryMealsState {
  const CategoryMealsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class CategoryMealsCubit extends Cubit<CategoryMealsState> {
  CategoryMealsCubit(this._mealRepository)
      : super(const CategoryMealsInitial());

  final MealRepository _mealRepository;

  Future<void> loadMeals(String categoryName) async {
    emit(const CategoryMealsLoading());
    try {
      final meals = await _mealRepository.getMealsByCategory(categoryName);
      if (meals.isEmpty) {
        emit(const CategoryMealsEmpty());
      } else {
        emit(CategoryMealsLoaded(meals));
      }
    } catch (error) {
      emit(CategoryMealsError(error.toString()));
    }
  }
}
