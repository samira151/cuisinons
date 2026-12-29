import 'package:equatable/equatable.dart';

/// Résumé léger d'une recette (liste par catégorie, favoris).
class MealSummary extends Equatable {
  const MealSummary({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    this.category,
    this.area,
  });

  final String id;
  final String name;
  final String thumbnailUrl;
  final String? category;
  final String? area;

  @override
  List<Object?> get props => [id, name, thumbnailUrl, category, area];
}
