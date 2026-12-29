import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/settings_repository.dart';

/// Cubit de préférence de thème (Système, Clair, Sombre).
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._repository) : super(ThemeMode.system);

  final SettingsRepository _repository;

  Future<void> load() async {
    final preference = await _repository.getThemePreference();
    emit(_toThemeMode(preference));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    await _repository.saveThemePreference(_toPreference(mode));
  }

  static ThemeMode _toThemeMode(AppThemePreference preference) {
    return switch (preference) {
      AppThemePreference.system => ThemeMode.system,
      AppThemePreference.light => ThemeMode.light,
      AppThemePreference.dark => ThemeMode.dark,
    };
  }

  static AppThemePreference _toPreference(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => AppThemePreference.system,
      ThemeMode.light => AppThemePreference.light,
      ThemeMode.dark => AppThemePreference.dark,
    };
  }
}
