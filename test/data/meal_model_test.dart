import 'package:cuisinons/data/models/meal_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MealModel.fromJson', () {
    test('convertit strIngredient1..20 et strMeasure1..20 en records Dart', () {
      final json = <String, dynamic>{
        'idMeal': '52771',
        'strMeal': 'Spicy Arrabiata Penne',
        'strCategory': 'Vegetarian',
        'strArea': 'Italian',
        'strInstructions': 'Bring water to boil.',
        'strMealThumb': 'https://example.com/penne.jpg',
        'strTags': 'Pasta,Curry',
        'strIngredient1': 'penne rigate',
        'strMeasure1': '400 g',
        'strIngredient2': 'garlic',
        'strMeasure2': '2 cloves',
        'strIngredient3': '   ',
        'strMeasure3': '',
        'strIngredient4': null,
        'strMeasure4': null,
        'strIngredient20': 'chili flakes',
        'strMeasure20': '1/2 tsp',
      };

      final entity = MealModel.fromJson(json).toEntity();

      expect(entity.id, '52771');
      expect(entity.name, 'Spicy Arrabiata Penne');
      expect(entity.area, 'Italian');
      expect(entity.tags, ['Pasta', 'Curry']);
      expect(entity.ingredients, hasLength(3));
      expect(entity.ingredients[0].ingredient.name, 'penne rigate');
      expect(entity.ingredients[0].quantity, '400 g');
      expect(entity.ingredients[1].ingredient.name, 'garlic');
      expect(entity.ingredients[2].ingredient.name, 'chili flakes');
      expect(entity.ingredients[2].quantity, '1/2 tsp');
    });
  });
}
