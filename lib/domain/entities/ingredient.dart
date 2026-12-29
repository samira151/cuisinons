import 'package:equatable/equatable.dart';

/// Entité représentant un ingrédient alimentaire.
class Ingredient extends Equatable {
  const Ingredient({
    required this.name,
    required this.normalizedName,
  });

  factory Ingredient.fromName(String rawName) {
    final trimmed = rawName.trim();
    return Ingredient(
      name: trimmed,
      normalizedName: normalizeIngredientName(trimmed),
    );
  }

  final String name;
  final String normalizedName;

  /// Normalise le nom pour détecter les doublons (casse, espaces multiples).
  static String normalizeIngredientName(String raw) {
    return raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  }

  @override
  List<Object?> get props => [name, normalizedName];
}

/// Record Dart représentant un couple (ingrédient, quantité).
typedef IngredientQuantity = ({Ingredient ingredient, String quantity});

/// Record Dart représentant une mesure analysée numériquement.
typedef ParsedMeasure = ({double? amount, String unit});
