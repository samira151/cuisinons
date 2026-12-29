import 'package:equatable/equatable.dart';

import 'ingredient.dart';

/// Article présent dans la liste de courses.
class ShoppingItem extends Equatable {
  const ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.isChecked,
    this.addedAtEpochMs = 0,
  });

  final String id;
  final String name;
  final String quantity;
  final bool isChecked;
  final int addedAtEpochMs;

  /// Clé normalisée utilisée pour empêcher les doublons d'ingrédients.
  String get normalizedKey => Ingredient.normalizeIngredientName(name);

  ShoppingItem copyWith({
    String? id,
    String? name,
    String? quantity,
    bool? isChecked,
    int? addedAtEpochMs,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      isChecked: isChecked ?? this.isChecked,
      addedAtEpochMs: addedAtEpochMs ?? this.addedAtEpochMs,
    );
  }

  @override
  List<Object?> get props => [id, name, quantity, isChecked, addedAtEpochMs];
}
