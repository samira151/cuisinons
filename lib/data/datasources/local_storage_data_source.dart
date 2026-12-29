import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/repositories/settings_repository.dart';
import '../models/meal_summary_model.dart';
import '../models/shopping_item_model.dart';

/// Source de données locale s'appuyant sur SharedPreferences.
class LocalStorageDataSource {
  LocalStorageDataSource(this._prefs);

  static const String _favoritesKey = 'cuisinons_favorites_v1';
  static const String _shoppingListKey = 'cuisinons_shopping_list_v1';
  static const String _themeModeKey = 'cuisinons_theme_mode_v1';

  final SharedPreferences _prefs;

  Future<List<MealSummaryModel>> readFavorites() async {
    final raw = _prefs.getString(_favoritesKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const [];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(MealSummaryModel.fromJson)
          .where((meal) => meal.id.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> writeFavorites(List<MealSummaryModel> favorites) async {
    final encoded = jsonEncode(favorites.map((item) => item.toJson()).toList());
    await _prefs.setString(_favoritesKey, encoded);
  }

  Future<List<ShoppingItemModel>> readShoppingItems() async {
    final raw = _prefs.getString(_shoppingListKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const [];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ShoppingItemModel.fromJson)
          .where((item) => item.name.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> writeShoppingItems(List<ShoppingItemModel> items) async {
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    await _prefs.setString(_shoppingListKey, encoded);
  }

  Future<AppThemePreference> readThemePreference() async {
    final raw = _prefs.getString(_themeModeKey);
    return switch (raw) {
      'light' => AppThemePreference.light,
      'dark' => AppThemePreference.dark,
      _ => AppThemePreference.system,
    };
  }

  Future<void> writeThemePreference(AppThemePreference preference) async {
    await _prefs.setString(_themeModeKey, preference.name);
  }
}
