import 'package:cuisinons/app.dart';
import 'package:cuisinons/domain/entities/category.dart';
import 'package:cuisinons/domain/entities/ingredient.dart';
import 'package:cuisinons/domain/entities/meal.dart';
import 'package:cuisinons/domain/entities/meal_summary.dart';
import 'package:cuisinons/domain/entities/shopping_item.dart';
import 'package:cuisinons/domain/repositories/favorites_repository.dart';
import 'package:cuisinons/domain/repositories/meal_repository.dart';
import 'package:cuisinons/domain/repositories/settings_repository.dart';
import 'package:cuisinons/domain/repositories/shopping_list_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

class _FakeMealRepository implements MealRepository {
  static final Meal _sampleMeal = Meal(
    id: '52771',
    name: 'Spicy Arrabiata Penne',
    category: 'Pasta',
    area: 'Italian',
    instructions: 'Boil water for 10 minutes.\nAdd the penne and simmer.',
    thumbnailUrl: '',
    ingredients: [
      (ingredient: Ingredient.fromName('Penne'), quantity: '400 g'),
      (ingredient: Ingredient.fromName('Garlic'), quantity: '2 cloves'),
    ],
  );

  @override
  Future<List<Category>> getCategories() async => const [
        Category(
          id: '6',
          name: 'Pasta',
          thumbnailUrl: '',
          description: 'Pasta dishes',
        ),
      ];

  @override
  Future<List<MealSummary>> getMealsByCategory(String category) async => [
        _sampleMeal.toSummary(),
      ];

  @override
  Future<Meal> getMealById(String id) async => _sampleMeal;

  @override
  Future<List<Meal>> searchMealsByName(String query) async => [_sampleMeal];
}

class _InMemoryFavoritesRepository implements FavoritesRepository {
  List<MealSummary> _items = const [];

  @override
  Future<List<MealSummary>> getFavorites() async => _items;

  @override
  Future<void> saveFavorites(List<MealSummary> favorites) async {
    _items = List<MealSummary>.from(favorites);
  }
}

class _InMemoryShoppingListRepository implements ShoppingListRepository {
  List<ShoppingItem> _items = const [];

  @override
  Future<List<ShoppingItem>> getItems() async => _items;

  @override
  Future<void> saveItems(List<ShoppingItem> items) async {
    _items = List<ShoppingItem>.from(items);
  }
}

class _InMemorySettingsRepository implements SettingsRepository {
  AppThemePreference _pref = AppThemePreference.light;

  @override
  Future<AppThemePreference> getThemePreference() async => _pref;

  @override
  Future<void> saveThemePreference(AppThemePreference preference) async {
    _pref = preference;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Parcours complet : ouvrir une recette et ajouter ses ingrédients aux courses',
    (tester) async {
      await tester.pumpWidget(
        CuisinonsApp(
          mealRepository: _FakeMealRepository(),
          favoritesRepository: _InMemoryFavoritesRepository(),
          shoppingListRepository: _InMemoryShoppingListRepository(),
          settingsRepository: _InMemorySettingsRepository(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Ouvrir la catégorie Pasta.
      expect(find.text('Pasta'), findsOneWidget);
      await tester.tap(find.text('Pasta'));
      await tester.pumpAndSettle();

      // 2. Ouvrir la recette Spicy Arrabiata Penne.
      expect(find.text('Spicy Arrabiata Penne'), findsOneWidget);
      await tester.tap(find.text('Spicy Arrabiata Penne'));
      await tester.pumpAndSettle();

      // 3. Passer de 4 à 2 personnes et vérifier le recalcul (400 g -> 200 g).
      expect(find.text('400 g'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.remove_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.remove_rounded));
      await tester.pumpAndSettle();
      expect(find.text('200 g'), findsOneWidget);

      // 4. Ajouter les ingrédients aux courses deux fois (vérifie le cumul).
      await tester.tap(find.text('+ Ajouter aux courses'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+ Ajouter aux courses'));
      await tester.pumpAndSettle();

      // 5. Revenir et ouvrir l'onglet Courses dans la barre de navigation.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Courses'));
      await tester.pumpAndSettle();

      // 6. Vérifier le cumul sans doublon : 200 g + 200 g = 400 g.
      expect(find.text('Penne'), findsOneWidget);
      expect(find.text('400 g'), findsOneWidget);
      expect(find.text('Garlic'), findsOneWidget);
      expect(find.text('2 cloves'), findsOneWidget);
    },
  );
}
