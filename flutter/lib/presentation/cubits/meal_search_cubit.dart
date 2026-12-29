import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/meal.dart';
import '../../domain/repositories/meal_repository.dart';

/// États de la recherche de recettes par nom.
sealed class MealSearchState extends Equatable {
  const MealSearchState();

  @override
  List<Object?> get props => const [];
}

final class MealSearchInitial extends MealSearchState {
  const MealSearchInitial();
}

final class MealSearchLoading extends MealSearchState {
  const MealSearchLoading();
}

final class MealSearchLoaded extends MealSearchState {
  const MealSearchLoaded({required this.query, required this.meals});

  final String query;
  final List<Meal> meals;

  @override
  List<Object?> get props => [query, meals];
}

final class MealSearchEmpty extends MealSearchState {
  const MealSearchEmpty(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class MealSearchError extends MealSearchState {
  const MealSearchError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class MealSearchCubit extends Cubit<MealSearchState> {
  MealSearchCubit(this._mealRepository) : super(const MealSearchInitial());

  final MealRepository _mealRepository;

  Future<void> search(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty) {
      emit(const MealSearchInitial());
      return;
    }
    emit(const MealSearchLoading());
    try {
      final meals = await _mealRepository.searchMealsByName(query);
      if (meals.isEmpty) {
        emit(MealSearchEmpty(query));
      } else {
        emit(MealSearchLoaded(query: query, meals: meals));
      }
    } catch (error) {
      emit(MealSearchError(error.toString()));
    }
  }

  void clear() => emit(const MealSearchInitial());
}
