import '../../domain/entities/meal_summary.dart';

/// Modèle de données sérialisable pour un résumé de recette (API et favoris).
class MealSummaryModel {
  const MealSummaryModel({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    this.category,
    this.area,
  });

  factory MealSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawCategory = (json['strCategory'] as String?)?.trim();
    final rawArea = (json['strArea'] as String?)?.trim();
    return MealSummaryModel(
      id: (json['idMeal'] as String? ?? '').trim(),
      name: (json['strMeal'] as String? ?? '').trim(),
      thumbnailUrl: (json['strMealThumb'] as String? ?? '').trim(),
      category: (rawCategory != null && rawCategory.isNotEmpty)
          ? rawCategory
          : null,
      area: (rawArea != null && rawArea.isNotEmpty) ? rawArea : null,
    );
  }

  factory MealSummaryModel.fromEntity(MealSummary entity) {
    return MealSummaryModel(
      id: entity.id,
      name: entity.name,
      thumbnailUrl: entity.thumbnailUrl,
      category: entity.category,
      area: entity.area,
    );
  }

  final String id;
  final String name;
  final String thumbnailUrl;
  final String? category;
  final String? area;

  Map<String, dynamic> toJson() {
    return {
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': thumbnailUrl,
      if (category != null) 'strCategory': category,
      if (area != null) 'strArea': area,
    };
  }

  MealSummary toEntity() {
    return MealSummary(
      id: id,
      name: name,
      thumbnailUrl: thumbnailUrl,
      category: category,
      area: area,
    );
  }
}
