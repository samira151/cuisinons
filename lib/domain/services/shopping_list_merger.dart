import '../entities/ingredient.dart';
import '../entities/shopping_item.dart';
import 'quantity_scaler.dart';

/// Règles métier de la liste de courses :
/// - Aucun doublon d'ingrédient : les quantités compatibles sont cumulées.
/// - Les articles cochés sont toujours placés en bas de la liste.
class ShoppingListMerger {
  const ShoppingListMerger._();

  /// Ajoute un lot de couples (ingrédient, quantité) à une liste existante.
  static List<ShoppingItem> mergeIngredients(
    List<ShoppingItem> current,
    List<IngredientQuantity> incoming, {
    required int nowEpochMs,
  }) {
    final updated = List<ShoppingItem>.from(current);
    var offset = 0;

    for (final entry in incoming) {
      final name = entry.ingredient.name.trim();
      if (name.isEmpty) {
        continue;
      }
      final key = entry.ingredient.normalizedName;
      final index = updated.indexWhere((item) => item.normalizedKey == key);
      if (index >= 0) {
        final existing = updated[index];
        final combinedQuantity = combineQuantities(
          existing.quantity,
          entry.quantity,
        );
        updated[index] = existing.copyWith(
          quantity: combinedQuantity,
          isChecked: false,
        );
      } else {
        updated.add(
          ShoppingItem(
            id: '${key}_${nowEpochMs}_$offset',
            name: name,
            quantity: entry.quantity.trim(),
            isChecked: false,
            addedAtEpochMs: nowEpochMs + offset,
          ),
        );
        offset++;
      }
    }

    return sortItems(updated);
  }

  /// Ajoute un article saisi manuellement en respectant l'unicité et le cumul.
  static List<ShoppingItem> addManualItem(
    List<ShoppingItem> current, {
    required String name,
    required String quantity,
    required int nowEpochMs,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      return sortItems(current);
    }
    final ingredient = Ingredient.fromName(trimmedName);
    return mergeIngredients(
      current,
      [(ingredient: ingredient, quantity: quantity.trim())],
      nowEpochMs: nowEpochMs,
    );
  }

  /// Fusionne deux chaînes de quantité en cumulant les montants si possible.
  static String combineQuantities(String first, String second) {
    final a = first.trim();
    final b = second.trim();

    if (a.isEmpty) return b;
    if (b.isEmpty) return a;

    final parsedA = QuantityScaler.parseMeasure(a);
    final parsedB = QuantityScaler.parseMeasure(b);

    final amountA = parsedA.amount;
    final amountB = parsedB.amount;

    if (amountA != null && amountB != null) {
      final normUnitA = _canonicalUnit(parsedA.unit);
      final normUnitB = _canonicalUnit(parsedB.unit);

      // Même unité canonique (ou aucune unité).
      if (normUnitA == normUnitB) {
        final sum = QuantityScaler.formatAmount(amountA + amountB);
        final displayUnit = parsedA.unit.trim().isNotEmpty
            ? parsedA.unit.trim()
            : parsedB.unit.trim();
        return displayUnit.isEmpty ? sum : '$sum $displayUnit';
      }

      // Conversion simple entre grammes et kilogrammes.
      if (_isMassUnit(normUnitA) && _isMassUnit(normUnitB)) {
        final totalGrams =
            _toGrams(amountA, normUnitA) + _toGrams(amountB, normUnitB);
        if (totalGrams >= 1000) {
          return '${QuantityScaler.formatAmount(totalGrams / 1000)} kg';
        }
        return '${QuantityScaler.formatAmount(totalGrams)} g';
      }

      // Conversion simple entre millilitres et litres.
      if (_isVolumeUnit(normUnitA) && _isVolumeUnit(normUnitB)) {
        final totalMl = _toMl(amountA, normUnitA) + _toMl(amountB, normUnitB);
        if (totalMl >= 1000) {
          return '${QuantityScaler.formatAmount(totalMl / 1000)} l';
        }
        return '${QuantityScaler.formatAmount(totalMl)} ml';
      }
    }

    if (a.toLowerCase() == b.toLowerCase()) {
      return a;
    }

    return '$a + $b';
  }

  /// Trie les articles : non cochés d'abord, puis cochés en bas.
  static List<ShoppingItem> sortItems(List<ShoppingItem> items) {
    final unchecked = <ShoppingItem>[];
    final checked = <ShoppingItem>[];
    for (final item in items) {
      if (item.isChecked) {
        checked.add(item);
      } else {
        unchecked.add(item);
      }
    }
    return [...unchecked, ...checked];
  }

  static String _canonicalUnit(String rawUnit) {
    final unit = rawUnit.trim().toLowerCase().replaceAll('.', '');
    return switch (unit) {
      'gr' || 'gram' || 'grams' || 'gramme' || 'grammes' => 'g',
      'kilo' || 'kilos' || 'kilogram' || 'kilograms' || 'kg' => 'kg',
      'milliliter' || 'milliliters' || 'millilitre' || 'millilitres' => 'ml',
      'liter' || 'liters' || 'litre' || 'litres' || 'l' => 'l',
      'clove' || 'cloves' || 'gousse' || 'gousses' => 'clove',
      'cup' || 'cups' => 'cup',
      'tbsp' || 'tbs' || 'tablespoon' || 'tablespoons' => 'tbsp',
      'tsp' || 'teaspoon' || 'teaspoons' => 'tsp',
      'oz' || 'ounce' || 'ounces' => 'oz',
      'lb' || 'lbs' || 'pound' || 'pounds' => 'lb',
      _ => unit,
    };
  }

  static bool _isMassUnit(String unit) => unit == 'g' || unit == 'kg';

  static bool _isVolumeUnit(String unit) => unit == 'ml' || unit == 'l';

  static double _toGrams(double amount, String unit) =>
      unit == 'kg' ? amount * 1000 : amount;

  static double _toMl(double amount, String unit) =>
      unit == 'l' ? amount * 1000 : amount;
}
