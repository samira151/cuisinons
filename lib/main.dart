import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/datasources/local_storage_data_source.dart';
import 'data/datasources/meal_db_remote_data_source.dart';
import 'data/repositories/favorites_repository_impl.dart';
import 'data/repositories/meal_repository_impl.dart';
import 'data/repositories/settings_repository_impl.dart';
import 'data/repositories/shopping_list_repository_impl.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final localDataSource = LocalStorageDataSource(preferences);
  final remoteDataSource = MealDbRemoteDataSource();

  runApp(
    CuisinonsApp(
      mealRepository: MealRepositoryImpl(remoteDataSource),
      favoritesRepository: FavoritesRepositoryImpl(localDataSource),
      shoppingListRepository: ShoppingListRepositoryImpl(localDataSource),
      settingsRepository: SettingsRepositoryImpl(localDataSource),
    ),
  );
}
