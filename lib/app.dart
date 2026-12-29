import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'domain/repositories/favorites_repository.dart';
import 'domain/repositories/meal_repository.dart';
import 'domain/repositories/settings_repository.dart';
import 'domain/repositories/shopping_list_repository.dart';
import 'presentation/cubits/favorites_cubit.dart';
import 'presentation/cubits/shopping_list_cubit.dart';
import 'presentation/cubits/theme_cubit.dart';
import 'presentation/router/app_router.dart';
import 'presentation/theme/app_theme.dart';

/// Racine de l'application Cuisinons, injectable pour les tests d'intégration.
class CuisinonsApp extends StatefulWidget {
  const CuisinonsApp({
    super.key,
    required this.mealRepository,
    required this.favoritesRepository,
    required this.shoppingListRepository,
    required this.settingsRepository,
  });

  final MealRepository mealRepository;
  final FavoritesRepository favoritesRepository;
  final ShoppingListRepository shoppingListRepository;
  final SettingsRepository settingsRepository;

  @override
  State<CuisinonsApp> createState() => _CuisinonsAppState();
}

class _CuisinonsAppState extends State<CuisinonsApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.createRouter();
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<MealRepository>.value(value: widget.mealRepository),
        RepositoryProvider<FavoritesRepository>.value(
          value: widget.favoritesRepository,
        ),
        RepositoryProvider<ShoppingListRepository>.value(
          value: widget.shoppingListRepository,
        ),
        RepositoryProvider<SettingsRepository>.value(
          value: widget.settingsRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<FavoritesCubit>(
            create: (_) => FavoritesCubit(widget.favoritesRepository)..load(),
          ),
          BlocProvider<ShoppingListCubit>(
            create: (_) =>
                ShoppingListCubit(widget.shoppingListRepository)..load(),
          ),
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(widget.settingsRepository)..load(),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp.router(
              title: 'Cuisinons',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
