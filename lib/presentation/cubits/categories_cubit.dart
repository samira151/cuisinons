import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/category.dart';
import '../../domain/repositories/meal_repository.dart';

/// États de l'écran des catégories (sealed class exhaustive).
sealed class CategoriesState extends Equatable {
  const CategoriesState();

  @override
  List<Object?> get props => const [];
}

final class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

final class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

final class CategoriesLoaded extends CategoriesState {
  const CategoriesLoaded(this.categories);

  final List<Category> categories;

  @override
  List<Object?> get props => [categories];
}

final class CategoriesError extends CategoriesState {
  const CategoriesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(this._mealRepository) : super(const CategoriesInitial());

  final MealRepository _mealRepository;

  Future<void> loadCategories() async {
    emit(const CategoriesLoading());
    try {
      final categories = await _mealRepository.getCategories();
      emit(CategoriesLoaded(categories));
    } catch (error) {
      emit(CategoriesError(error.toString()));
    }
  }
}
