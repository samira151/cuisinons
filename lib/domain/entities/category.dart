import 'package:equatable/equatable.dart';

/// Catégorie de recettes retournée par TheMealDB.
class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    required this.description,
  });

  final String id;
  final String name;
  final String thumbnailUrl;
  final String description;

  @override
  List<Object?> get props => [id, name, thumbnailUrl, description];
}
