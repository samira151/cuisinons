/// Préférence de thème gérée par le domaine (indépendante de Flutter).
enum AppThemePreference { system, light, dark }

/// Contrat de persistance des préférences utilisateur.
abstract interface class SettingsRepository {
  Future<AppThemePreference> getThemePreference();

  Future<void> saveThemePreference(AppThemePreference preference);
}
