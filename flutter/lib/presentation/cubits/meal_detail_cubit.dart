import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/ingredient.dart';
import '../../domain/entities/meal.dart';
import '../../domain/repositories/meal_repository.dart';
import '../../domain/services/quantity_scaler.dart';

/// États de l'écran de détail d'une recette.
sealed class MealDetailState extends Equatable {
  const MealDetailState();

  @override
  List<Object?> get props => const [];
}

final class MealDetailInitial extends MealDetailState {
  const MealDetailInitial();
}

final class MealDetailLoading extends MealDetailState {
  const MealDetailLoading();
}

final class MealDetailLoaded extends MealDetailState {
  const MealDetailLoaded({
    required this.meal,
    required this.servings,
  });

  final Meal meal;
  final int servings;

  /// Liste d'ingrédients adaptée dynamiquement au nombre de personnes (1 à 8).
  List<IngredientQuantity> get scaledIngredients {
    return QuantityScaler.scaleIngredients(
      meal.ingredients,
      targetServings: servings,
    );
  }

  MealDetailLoaded copyWith({int? servings}) {
    return MealDetailLoaded(
      meal: meal,
      servings: servings ?? this.servings,
    );
  }

  @override
  List<Object?> get props => [meal, servings];
}

final class MealDetailError extends MealDetailState {
  const MealDetailError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class MealDetailCubit extends Cubit<MealDetailState> {
  MealDetailCubit(this._mealRepository) : super(const MealDetailInitial());

  final MealRepository _mealRepository;

  Future<void> loadMeal(String id) async {
    emit(const MealDetailLoading());
    try {
      final meal = await _mealRepository.getMealById(id);
      emit(
        MealDetailLoaded(
          meal: meal,
          servings: Meal.defaultServings,
        ),
      );
    } catch (error) {
      emit(MealDetailError(error.toString()));
    }
  }

  void setServings(int value) {
    final current = state;
    if (current is! MealDetailLoaded) {
      return;
    }
    final clamped =
        value.clamp(QuantityScaler.minServings, QuantityScaler.maxServings);
    if (clamped == current.servings) {
      return;
    }
    emit(current.copyWith(servings: clamped));
  }

  void incrementServings() {
    final current = state;
    if (current is MealDetailLoaded) {
      setServings(current.servings + 1);
    }
  }

  void decrementServings() {
    final current = state;
    if (current is MealDetailLoaded) {
      setServings(current.servings - 1);
    }
  }
}
