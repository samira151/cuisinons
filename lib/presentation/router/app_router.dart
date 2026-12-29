import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/categories_screen.dart';
import '../screens/category_meals_screen.dart';
import '../screens/cook_mode_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/meal_detail_screen.dart';
import '../screens/search_meals_screen.dart';
import '../screens/shell_scaffold.dart';
import '../screens/shopping_list_screen.dart';

/// Configuration déclarative de la navigation avec GoRouter.
///
/// Routes principales :
/// - `/categories` (onglet Recettes)
/// - `/category/:name`
/// - `/search`
/// - `/favorites` (onglet Favoris)
/// - `/shopping` (onglet Courses)
/// - `/meal/:id`
/// - `/meal/:id/cook`
class AppRouter {
  const AppRouter._();

  static GoRouter createRouter({
    GlobalKey<NavigatorState>? rootNavigatorKey,
  }) {
    final rootKey = rootNavigatorKey ?? GlobalKey<NavigatorState>();

    return GoRouter(
      navigatorKey: rootKey,
      initialLocation: '/categories',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return ShellScaffold(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/categories',
                  name: 'categories',
                  builder: (context, state) => const CategoriesScreen(),
                ),
                GoRoute(
                  path: '/category/:name',
                  name: 'category',
                  builder: (context, state) {
                    final rawName = state.pathParameters['name'] ?? '';
                    return CategoryMealsScreen(
                      categoryName: Uri.decodeComponent(rawName),
                    );
                  },
                ),
                GoRoute(
                  path: '/search',
                  name: 'search',
                  builder: (context, state) {
                    final initialQuery = state.uri.queryParameters['q'] ?? '';
                    return SearchMealsScreen(initialQuery: initialQuery);
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/favorites',
                  name: 'favorites',
                  builder: (context, state) => const FavoritesScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/shopping',
                  name: 'shopping',
                  builder: (context, state) => const ShoppingListScreen(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          parentNavigatorKey: rootKey,
          path: '/meal/:id',
          name: 'mealDetail',
          builder: (context, state) {
            final mealId = state.pathParameters['id'] ?? '';
            final heroTag = state.uri.queryParameters['hero'];
            final extra = state.extra;
            return MealDetailScreen(
              mealId: mealId,
              heroTag: heroTag ?? 'meal-$mealId',
              previewImageUrl: extra is String ? extra : null,
            );
          },
          routes: [
            GoRoute(
              parentNavigatorKey: rootKey,
              path: 'cook',
              name: 'cookMode',
              builder: (context, state) {
                final mealId = state.pathParameters['id'] ?? '';
                return CookModeScreen(mealId: mealId);
              },
            ),
          ],
        ),
      ],
    );
  }
}
