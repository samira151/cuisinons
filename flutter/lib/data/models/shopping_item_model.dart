import '../../domain/entities/shopping_item.dart';

/// Modèle sérialisable pour la persistance locale de la liste de courses.
class ShoppingItemModel {
  const ShoppingItemModel({
    required this.id,
    required this.name,
    required this.quantity,
    required this.isChecked,
    required this.addedAtEpochMs,
  });

  factory ShoppingItemModel.fromJson(Map<String, dynamic> json) {
    return ShoppingItemModel(
      id: (json['id'] as String? ?? '').trim(),
      name: (json['name'] as String? ?? '').trim(),
      quantity: (json['quantity'] as String? ?? '').trim(),
      isChecked: json['isChecked'] as bool? ?? false,
      addedAtEpochMs: json['addedAtEpochMs'] as int? ?? 0,
    );
  }

  factory ShoppingItemModel.fromEntity(ShoppingItem entity) {
    return ShoppingItemModel(
      id: entity.id,
      name: entity.name,
      quantity: entity.quantity,
      isChecked: entity.isChecked,
      addedAtEpochMs: entity.addedAtEpochMs,
    );
  }

  final String id;
  final String name;
  final String quantity;
  final bool isChecked;
  final int addedAtEpochMs;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'isChecked': isChecked,
      'addedAtEpochMs': addedAtEpochMs,
    };
  }

  ShoppingItem toEntity() {
    return ShoppingItem(
      id: id,
      name: name,
      quantity: quantity,
      isChecked: isChecked,
      addedAtEpochMs: addedAtEpochMs,
    );
  }
}
