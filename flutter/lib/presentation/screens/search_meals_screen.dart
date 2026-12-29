import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/repositories/meal_repository.dart';
import '../cubits/favorites_cubit.dart';
import '../cubits/meal_search_cubit.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';

/// Écran de recherche de recettes par nom via TheMealDB (`search.php?s=`).
class SearchMealsScreen extends StatelessWidget {
  const SearchMealsScreen({
    super.key,
    this.initialQuery = '',
  });

  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final cubit = MealSearchCubit(context.read<MealRepository>());
        if (initialQuery.trim().isNotEmpty) {
          cubit.search(initialQuery);
        }
        return cubit;
      },
      child: _SearchMealsView(initialQuery: initialQuery),
    );
  }
}

class _SearchMealsView extends StatefulWidget {
  const _SearchMealsView({required this.initialQuery});

  final String initialQuery;

  @override
  State<_SearchMealsView> createState() => _SearchMealsViewState();
}

class _SearchMealsViewState extends State<_SearchMealsView> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submitSearch() {
    context.read<MealSearchCubit>().search(_controller.text);
  }

  int _columnCountForWidth(double width) {
    if (width >= 1000) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rechercher'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _submitSearch(),
                    decoration: InputDecoration(
                      hintText: 'Ex : Pasta, Arrabiata, Curry…',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _controller,
                        builder: (context, value, _) {
                          if (value.text.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return IconButton(
                            tooltip: 'Effacer la recherche',
                            onPressed: () {
                              _controller.clear();
                              context.read<MealSearchCubit>().clear();
                            },
                            icon: const Icon(Icons.close_rounded),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _submitSearch,
                  child: const Text('Chercher'),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<MealSearchCubit, MealSearchState>(
              builder: (context, state) {
                return switch (state) {
                  MealSearchInitial() => const EmptyView(
                      icon: Icons.search_rounded,
                      title: 'Trouvez une idée de repas',
                      message:
                          'Tapez un nom de plat ou un ingrédient principal en anglais (ex : Chicken, Pie, Soup).',
                    ),
                  MealSearchLoading() =>
                    const LoadingView(label: 'Recherche en cours…'),
                  MealSearchEmpty(:final query) => EmptyView(
                      icon: Icons.sentiment_dissatisfied_rounded,
                      title: 'Aucun résultat',
                      message: 'Aucune recette ne correspond à « $query ».',
                    ),
                  MealSearchError(:final message) => ErrorView(
                      message: message,
                      onRetry: _submitSearch,
                    ),
                  MealSearchLoaded(:final meals) => LayoutBuilder(
                      builder: (context, constraints) {
                        final columns =
                            _columnCountForWidth(constraints.maxWidth);
                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.78,
                          ),
                          itemCount: meals.length,
                          itemBuilder: (context, index) {
                            final meal = meals[index];
                            final summary = meal.toSummary();
                            final heroTag = 'search-${meal.id}';
                            return BlocSelector<FavoritesCubit, FavoritesState,
                                bool>(
                              selector: (favState) =>
                                  favState.isFavorite(meal.id),
                              builder: (context, isFavorite) {
                                return MealCard(
                                  meal: summary,
                                  heroTag: heroTag,
                                  isFavorite: isFavorite,
                                  onTap: () => context.push(
                                    '/meal/${meal.id}?hero=${Uri.encodeComponent(heroTag)}',
                                    extra: meal.thumbnailUrl,
                                  ),
                                  onToggleFavorite: () => context
                                      .read<FavoritesCubit>()
                                      .toggleFavorite(summary),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}
