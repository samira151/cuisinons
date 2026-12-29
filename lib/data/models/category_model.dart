import '../../domain/entities/category.dart';

/// Modèle de données pour une catégorie TheMealDB.
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    required this.description,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['idCategory'] as String? ?? '').trim(),
      name: (json['strCategory'] as String? ?? '').trim(),
      thumbnailUrl: (json['strCategoryThumb'] as String? ?? '').trim(),
      description: (json['strCategoryDescription'] as String? ?? '').trim(),
    );
  }

  final String id;
  final String name;
  final String thumbnailUrl;
  final String description;

  Category toEntity() {
    return Category(
      id: id,
      name: name,
      thumbnailUrl: thumbnailUrl,
      description: description,
    );
  }
}
