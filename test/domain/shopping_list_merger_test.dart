import 'package:cuisinons/domain/entities/ingredient.dart';
import 'package:cuisinons/domain/entities/shopping_item.dart';
import 'package:cuisinons/domain/services/shopping_list_merger.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ShoppingListMerger', () {
    test('cumule les quantités identiques sans créer de doublon', () {
      final initial = [
        const ShoppingItem(
          id: '1',
          name: 'Penne',
          quantity: '400 g',
          isChecked: false,
        ),
      ];

      final updated = ShoppingListMerger.mergeIngredients(
        initial,
        [(ingredient: Ingredient.fromName('  penne '), quantity: '250 g')],
        nowEpochMs: 1000,
      );

      expect(updated, hasLength(1));
      expect(updated.first.name, 'Penne');
      expect(updated.first.quantity, '650 g');
    });

    test('convertit g et kg lors du cumul', () {
      expect(
        ShoppingListMerger.combineQuantities('500 g', '1 kg'),
        '1.5 kg',
      );
      expect(
        ShoppingListMerger.combineQuantities('300 ml', '1 l'),
        '1.3 l',
      );
    });

    test('concatène proprement des unités incompatibles', () {
      expect(
        ShoppingListMerger.combineQuantities('200 g', '1 cup'),
        '200 g + 1 cup',
      );
    });

    test('décoche un article déjà acheté lorsqu’il est ajouté de nouveau', () {
      final initial = [
        const ShoppingItem(
          id: '1',
          name: 'Tomatoes',
          quantity: '400 g',
          isChecked: true,
        ),
      ];

      final updated = ShoppingListMerger.mergeIngredients(
        initial,
        [(ingredient: Ingredient.fromName('tomatoes'), quantity: '400 g')],
        nowEpochMs: 2000,
      );

      expect(updated, hasLength(1));
      expect(updated.first.isChecked, isFalse);
      expect(updated.first.quantity, '800 g');
    });

    test('place les articles cochés en bas de la liste', () {
      final items = [
        const ShoppingItem(
          id: '1',
          name: 'Milk',
          quantity: '1 l',
          isChecked: true,
        ),
        const ShoppingItem(
          id: '2',
          name: 'Pasta',
          quantity: '400 g',
          isChecked: false,
        ),
        const ShoppingItem(
          id: '3',
          name: 'Eggs',
          quantity: '6',
          isChecked: true,
        ),
        const ShoppingItem(
          id: '4',
          name: 'Garlic',
          quantity: '2 cloves',
          isChecked: false,
        ),
      ];

      final sorted = ShoppingListMerger.sortItems(items);
      expect(sorted.map((e) => e.name).toList(), [
        'Pasta',
        'Garlic',
        'Milk',
        'Eggs',
      ]);
    });
  });
}
