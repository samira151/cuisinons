import 'package:cuisinons/domain/entities/ingredient.dart';
import 'package:cuisinons/domain/services/quantity_scaler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QuantityScaler', () {
    test('adapte une quantité simple depuis 4 vers 8 personnes', () {
      expect(
        QuantityScaler.scaleMeasure('400 g', targetServings: 8),
        '800 g',
      );
      expect(
        QuantityScaler.scaleMeasure('2 cloves', targetServings: 2),
        '1 cloves',
      );
    });

    test('gère les fractions simples, mixtes et unicode', () {
      expect(
        QuantityScaler.scaleMeasure('1/2 tsp', targetServings: 8),
        '1 tsp',
      );
      expect(
        QuantityScaler.scaleMeasure('1 1/2 cups', targetServings: 2),
        '0.75 cups',
      );
      expect(
        QuantityScaler.scaleMeasure('½ cup', targetServings: 8),
        '1 cup',
      );
    });

    test('gère les plages numériques et unités collées', () {
      expect(
        QuantityScaler.scaleMeasure('2-3 tbsp', targetServings: 8),
        '4-6 tbsp',
      );
      expect(
        QuantityScaler.scaleMeasure('400g', targetServings: 2),
        '200 g',
      );
    });

    test('conserve les mentions non numériques telles quelles', () {
      expect(
        QuantityScaler.scaleMeasure('to taste', targetServings: 6),
        'to taste',
      );
      expect(
        QuantityScaler.scaleMeasure('', targetServings: 6),
        '',
      );
    });

    test('borne le nombre de personnes entre 1 et 8', () {
      expect(
        QuantityScaler.scaleMeasure('4 eggs', targetServings: 0),
        '1 eggs',
      );
      expect(
        QuantityScaler.scaleMeasure('4 eggs', targetServings: 12),
        '8 eggs',
      );
    });

    test('adapte une liste de records IngredientQuantity', () {
      final list = <IngredientQuantity>[
        (ingredient: Ingredient.fromName('Penne'), quantity: '400 g'),
        (ingredient: Ingredient.fromName('Garlic'), quantity: '2 cloves'),
      ];
      final scaled = QuantityScaler.scaleIngredients(list, targetServings: 2);
      expect(scaled[0].ingredient.name, 'Penne');
      expect(scaled[0].quantity, '200 g');
      expect(scaled[1].quantity, '1 cloves');
    });
  });
}
