import 'package:equatable/equatable.dart';

import 'ingredient.dart';
import 'meal_summary.dart';

/// Recette complète avec ses ingrédients sous forme de records Dart.
class Meal extends Equatable {
  const Meal({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnailUrl,
    required this.ingredients,
    this.tags = const [],
    this.youtubeUrl,
  });

  /// Nombre de personnes de référence pour les quantités de l'API.
  static const int defaultServings = 4;

  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnailUrl;
  final List<IngredientQuantity> ingredients;
  final List<String> tags;
  final String? youtubeUrl;

  MealSummary toSummary() {
    return MealSummary(
      id: id,
      name: name,
      thumbnailUrl: thumbnailUrl,
      category: category,
      area: area,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        area,
        instructions,
        thumbnailUrl,
        ingredients,
        tags,
        youtubeUrl,
      ];
}
