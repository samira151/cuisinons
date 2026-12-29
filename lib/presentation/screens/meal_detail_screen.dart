import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/ingredient.dart';
import '../../domain/entities/meal.dart';
import '../../domain/repositories/meal_repository.dart';
import '../cubits/favorites_cubit.dart';
import '../cubits/meal_detail_cubit.dart';
import '../cubits/shopping_list_cubit.dart';
import '../utils/french_labels.dart';
import '../widgets/network_image_box.dart';
import '../widgets/servings_selector.dart';
import '../widgets/state_views.dart';

/// Écran de détail d'une recette :
/// - Photo avec animation [Hero]
/// - Origine, catégorie, bouton favori
/// - Sélecteur de personnes (1 à 8) adaptant les quantités en temps réel
/// - Boutons « + Ajouter aux courses » et « Mode cuisine »
class MealDetailScreen extends StatelessWidget {
  const MealDetailScreen({
    super.key,
    required this.mealId,
    required this.heroTag,
    this.previewImageUrl,
  });

  final String mealId;
  final String heroTag;
  final String? previewImageUrl;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          MealDetailCubit(context.read<MealRepository>())..loadMeal(mealId),
      child: _MealDetailView(
        mealId: mealId,
        heroTag: heroTag,
        previewImageUrl: previewImageUrl,
      ),
    );
  }
}

class _MealDetailView extends StatelessWidget {
  const _MealDetailView({
    required this.mealId,
    required this.heroTag,
    required this.previewImageUrl,
  });

  final String mealId;
  final String heroTag;
  final String? previewImageUrl;

  Future<void> _addIngredientsToShoppingList(
    BuildContext context,
    MealDetailLoaded state,
  ) async {
    final ingredients = state.scaledIngredients;
    await context.read<ShoppingListCubit>().addIngredients(ingredients);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${ingredients.length} ingrédient${ingredients.length > 1 ? 's' : ''} ajouté${ingredients.length > 1 ? 's' : ''} à la liste de courses.',
          ),
          action: SnackBarAction(
            label: 'Voir',
            onPressed: () => context.go('/shopping'),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MealDetailCubit, MealDetailState>(
      builder: (context, state) {
        return switch (state) {
          MealDetailInitial() || MealDetailLoading() => _buildLoading(context),
          MealDetailError(:final message) => Scaffold(
              appBar: AppBar(),
              body: ErrorView(
                message: message,
                onRetry: () =>
                    context.read<MealDetailCubit>().loadMeal(mealId),
              ),
            ),
          MealDetailLoaded(:final meal, :final servings) =>
            _buildLoaded(context, state, meal, servings),
        };
      },
    );
  }

  /// Affiche déjà la photo pendant le chargement : sans [Hero] sur l'écran
  /// d'arrivée dès la première image, la transition ne se joue pas.
  Widget _buildLoading(BuildContext context) {
    const loading = LoadingView(label: 'Chargement de la recette…');
    final url = previewImageUrl;
    if (url == null) {
      return Scaffold(appBar: AppBar(), body: loading);
    }
    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            height: 280 + MediaQuery.paddingOf(context).top,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: heroTag,
                  child: NetworkImageBox(
                    url: url,
                    semanticLabel: 'Photo de la recette',
                  ),
                ),
                const Align(
                  alignment: Alignment.topLeft,
                  child: SafeArea(child: BackButton()),
                ),
              ],
            ),
          ),
          const Expanded(child: loading),
        ],
      ),
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    MealDetailLoaded state,
    Meal meal,
    int servings,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isFavorite = context.select<FavoritesCubit, bool>(
      (cubit) => cubit.state.isFavorite(meal.id),
    );
    final scaledIngredients = state.scaledIngredients;

    final chips = <String>[
      if (meal.area.isNotEmpty) FrenchLabels.translateArea(meal.area),
      if (meal.category.isNotEmpty)
        FrenchLabels.translateCategory(meal.category),
      ...meal.tags.take(2),
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            actions: [
              Material(
                color: colorScheme.surfaceContainerHigh,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: isFavorite
                      ? 'Retirer des favoris'
                      : 'Ajouter aux favoris',
                  onPressed: () => context
                      .read<FavoritesCubit>()
                      .toggleFavorite(meal.toSummary()),
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      key: ValueKey<bool>(isFavorite),
                      color: isFavorite
                          ? colorScheme.error
                          : colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: heroTag,
                child: NetworkImageBox(
                  url: meal.thumbnailUrl,
                  semanticLabel: 'Photo de la recette ${meal.name}',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        meal.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (chips.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final label in chips)
                              Chip(
                                label: Text(label),
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 20),
                      ServingsSelector(
                        servings: servings,
                        onDecrement: () =>
                            context.read<MealDetailCubit>().decrementServings(),
                        onIncrement: () =>
                            context.read<MealDetailCubit>().incrementServings(),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          FilledButton.icon(
                            onPressed: () =>
                                _addIngredientsToShoppingList(context, state),
                            icon: const Icon(Icons.add_shopping_cart_rounded),
                            label: const Text('+ Ajouter aux courses'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () =>
                                context.push('/meal/${meal.id}/cook'),
                            icon: const Icon(Icons.play_circle_outline_rounded),
                            label: const Text('Mode cuisine'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Ingrédients (${scaledIngredients.length})',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Quantités adaptées pour $servings personne${servings > 1 ? 's' : ''}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _IngredientsCard(ingredients: scaledIngredients),
                      const SizedBox(height: 28),
                      Text(
                        'Instructions',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: Text(
                          meal.instructions.isEmpty
                              ? 'Aucune instruction fournie.'
                              : meal.instructions,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.55,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IngredientsCard extends StatelessWidget {
  const _IngredientsCard({required this.ingredients});

  final List<IngredientQuantity> ingredients;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (ingredients.isEmpty) {
      return const Text('Aucun ingrédient listé.');
    }

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          for (var i = 0; i < ingredients.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: colorScheme.outlineVariant,
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.circle,
                    size: 8,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      ingredients[i].ingredient.name,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                  if (ingredients[i].quantity.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        ingredients[i].quantity,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
