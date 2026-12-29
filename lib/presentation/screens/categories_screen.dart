import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/repositories/meal_repository.dart';
import '../cubits/categories_cubit.dart';
import '../widgets/category_card.dart';
import '../widgets/state_views.dart';
import '../widgets/theme_mode_button.dart';

/// Écran d'accueil présentant les catégories de recettes en grille responsive.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          CategoriesCubit(context.read<MealRepository>())..loadCategories(),
      child: const _CategoriesView(),
    );
  }
}

class _CategoriesView extends StatelessWidget {
  const _CategoriesView();

  int _columnCountForWidth(double width) {
    if (width >= 1000) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cuisinons'),
        actions: [
          IconButton(
            tooltip: 'Rechercher une recette',
            onPressed: () => context.push('/search'),
            icon: const Icon(Icons.search_rounded),
          ),
          const ThemeModeButton(),
        ],
      ),
      body: BlocBuilder<CategoriesCubit, CategoriesState>(
        builder: (context, state) {
          return switch (state) {
            CategoriesInitial() || CategoriesLoading() =>
              const LoadingView(label: 'Chargement des catégories…'),
            CategoriesError(:final message) => ErrorView(
                message: message,
                onRetry: () =>
                    context.read<CategoriesCubit>().loadCategories(),
              ),
            CategoriesLoaded(:final categories) => categories.isEmpty
                ? EmptyView(
                    icon: Icons.menu_book_outlined,
                    title: 'Aucune catégorie disponible',
                    message: 'Réessayez dans un instant.',
                    action: FilledButton.icon(
                      onPressed: () =>
                          context.read<CategoriesCubit>().loadCategories(),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Actualiser'),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final columns =
                          _columnCountForWidth(constraints.maxWidth);
                      return RefreshIndicator(
                        onRefresh: () =>
                            context.read<CategoriesCubit>().loadCategories(),
                        child: CustomScrollView(
                          slivers: [
                            SliverPadding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 8, 16, 8),
                              sliver: SliverToBoxAdapter(
                                child: Text(
                                  'Explorez nos catégories',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                            SliverPadding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              sliver: SliverGrid(
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: 0.92,
                                ),
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final category = categories[index];
                                    return CategoryCard(
                                      category: category,
                                      onTap: () => context.push(
                                        '/category/${Uri.encodeComponent(category.name)}',
                                      ),
                                    );
                                  },
                                  childCount: categories.length,
                                ),
                              ),
                            ),
                          ],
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
