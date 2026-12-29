import '../../domain/repositories/settings_repository.dart';
import '../datasources/local_storage_data_source.dart';

/// Implémentation locale de [SettingsRepository].
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._localDataSource);

  final LocalStorageDataSource _localDataSource;

  @override
  Future<AppThemePreference> getThemePreference() {
    return _localDataSource.readThemePreference();
  }

  @override
  Future<void> saveThemePreference(AppThemePreference preference) {
    return _localDataSource.writeThemePreference(preference);
  }
}
