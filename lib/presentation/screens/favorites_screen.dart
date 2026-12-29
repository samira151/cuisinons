import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../cubits/favorites_cubit.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';
import '../widgets/theme_mode_button.dart';

/// Écran des recettes favorites persistées localement.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  int _columnCountForWidth(double width) {
    if (width >= 1000) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes favoris'),
        actions: const [
          ThemeModeButton(),
        ],
      ),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) {
          if (state.items.isEmpty) {
            return EmptyView(
              icon: Icons.favorite_border_rounded,
              title: 'Aucun favori pour le moment',
              message:
                  'Touchez le cœur sur une recette pour la retrouver rapidement ici.',
              action: FilledButton.icon(
                onPressed: () => context.go('/categories'),
                icon: const Icon(Icons.explore_rounded),
                label: const Text('Découvrir des recettes'),
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final columns = _columnCountForWidth(constraints.maxWidth);
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.8,
                ),
                itemCount: state.items.length,
                itemBuilder: (context, index) {
                  final meal = state.items[index];
                  final heroTag = 'favorite-${meal.id}';
                  return MealCard(
                    meal: meal,
                    heroTag: heroTag,
                    isFavorite: true,
                    onTap: () => context.push(
                      '/meal/${meal.id}?hero=${Uri.encodeComponent(heroTag)}',
                      extra: meal.thumbnailUrl,
                    ),
                    onToggleFavorite: () =>
                        context.read<FavoritesCubit>().toggleFavorite(meal),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
