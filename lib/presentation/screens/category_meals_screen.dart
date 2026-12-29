import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/repositories/meal_repository.dart';
import '../cubits/category_meals_cubit.dart';
import '../cubits/favorites_cubit.dart';
import '../utils/french_labels.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';

/// Liste des recettes appartenant à une catégorie donnée.
class CategoryMealsScreen extends StatelessWidget {
  const CategoryMealsScreen({
    super.key,
    required this.categoryName,
  });

  final String categoryName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CategoryMealsCubit(context.read<MealRepository>())
        ..loadMeals(categoryName),
      child: _CategoryMealsView(categoryName: categoryName),
    );
  }
}

class _CategoryMealsView extends StatelessWidget {
  const _CategoryMealsView({required this.categoryName});

  final String categoryName;

  int _columnCountForWidth(double width) {
    if (width >= 1000) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = FrenchLabels.categorySubtitle(categoryName);
    final title =
        subtitle.isEmpty ? categoryName : '$categoryName · $subtitle';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Rechercher une recette',
            onPressed: () => context.push('/search'),
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: BlocBuilder<CategoryMealsCubit, CategoryMealsState>(
        builder: (context, state) {
          return switch (state) {
            CategoryMealsInitial() || CategoryMealsLoading() =>
              const LoadingView(label: 'Chargement des recettes…'),
            CategoryMealsEmpty() => const EmptyView(
                icon: Icons.no_meals_outlined,
                title: 'Aucune recette trouvée',
                message: 'Cette catégorie ne contient pas encore de recettes.',
              ),
            CategoryMealsError(:final message) => ErrorView(
                message: message,
                onRetry: () => context
                    .read<CategoryMealsCubit>()
                    .loadMeals(categoryName),
              ),
            CategoryMealsLoaded(:final meals) => LayoutBuilder(
                builder: (context, constraints) {
                  final columns = _columnCountForWidth(constraints.maxWidth);
                  return RefreshIndicator(
                    onRefresh: () => context
                        .read<CategoryMealsCubit>()
                        .loadMeals(categoryName),
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.8,
                      ),
                      itemCount: meals.length,
                      itemBuilder: (context, index) {
                        final meal = meals[index];
                        final heroTag = 'category-${meal.id}';
                        return BlocSelector<FavoritesCubit, FavoritesState,
                            bool>(
                          selector: (favState) => favState.isFavorite(meal.id),
                          builder: (context, isFavorite) {
                            return MealCard(
                              meal: meal,
                              heroTag: heroTag,
                              isFavorite: isFavorite,
                              onTap: () => context.push(
                                '/meal/${meal.id}?hero=${Uri.encodeComponent(heroTag)}',
                                extra: meal.thumbnailUrl,
                              ),
                              onToggleFavorite: () => context
                                  .read<FavoritesCubit>()
                                  .toggleFavorite(meal),
                            );
                          },
                        );
                      },
                    ),
                  );
                },
              ),
          };
        },
      ),
    );
  }
}
