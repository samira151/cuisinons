import '../../domain/entities/ingredient.dart';
import '../../domain/entities/meal.dart';

/// Modèle de données qui convertit le format à plat de TheMealDB
/// (`strIngredient1`..`strIngredient20` et `strMeasure1`..`strMeasure20`)
/// en une liste typée de records Dart [IngredientQuantity].
class MealModel {
  const MealModel({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnailUrl,
    required this.ingredients,
    required this.tags,
    this.youtubeUrl,
  });

  factory MealModel.fromJson(Map<String, dynamic> json) {
    final parsedIngredients = <IngredientQuantity>[];
    for (var i = 1; i <= 20; i++) {
      final rawName = json['strIngredient$i'];
      if (rawName is! String) {
        continue;
      }
      final trimmedName = rawName.trim();
      if (trimmedName.isEmpty) {
        continue;
      }
      final rawMeasure = json['strMeasure$i'];
      final trimmedMeasure = rawMeasure is String ? rawMeasure.trim() : '';
      parsedIngredients.add(
        (
          ingredient: Ingredient.fromName(trimmedName),
          quantity: trimmedMeasure,
        ),
      );
    }

    final rawTags = json['strTags'] as String?;
    final tags = rawTags == null || rawTags.trim().isEmpty
        ? const <String>[]
        : rawTags
            .split(',')
            .map((tag) => tag.trim())
            .where((tag) => tag.isNotEmpty)
            .toList(growable: false);

    final rawYoutube = (json['strYoutube'] as String?)?.trim();

    return MealModel(
      id: (json['idMeal'] as String? ?? '').trim(),
      name: (json['strMeal'] as String? ?? '').trim(),
      category: (json['strCategory'] as String? ?? '').trim(),
      area: (json['strArea'] as String? ?? '').trim(),
      instructions: (json['strInstructions'] as String? ?? '').trim(),
      thumbnailUrl: (json['strMealThumb'] as String? ?? '').trim(),
      ingredients: parsedIngredients,
      tags: tags,
      youtubeUrl:
          (rawYoutube != null && rawYoutube.isNotEmpty) ? rawYoutube : null,
    );
  }

  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnailUrl;
  final List<IngredientQuantity> ingredients;
  final List<String> tags;
  final String? youtubeUrl;

  Meal toEntity() {
    return Meal(
      id: id,
      name: name,
      category: category,
      area: area,
      instructions: instructions,
      thumbnailUrl: thumbnailUrl,
      ingredients: ingredients,
      tags: tags,
      youtubeUrl: youtubeUrl,
    );
  }
}
