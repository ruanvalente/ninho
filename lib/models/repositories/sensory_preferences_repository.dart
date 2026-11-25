import '../datasources/sensory_preferences_local_data_source.dart';
import '../entities/sensory_preferences.dart';

/// Contract used by the app-level ViewModel. The View never sees this layer.
abstract class SensoryPreferencesRepository {
  Future<SensoryPreferences?> getPreferences();

  Future<void> savePreferences(SensoryPreferences preferences);
}

/// Default MVP repository backed by local persistence.
class DefaultSensoryPreferencesRepository
    implements SensoryPreferencesRepository {
  const DefaultSensoryPreferencesRepository({this.dataSource});

  final SensoryPreferencesLocalDataSource? dataSource;

  SensoryPreferencesLocalDataSource get _source =>
      dataSource ??
      const SharedPreferencesSensoryPreferencesLocalDataSource();

  @override
  Future<SensoryPreferences?> getPreferences() => _source.read();

  @override
  Future<void> savePreferences(SensoryPreferences preferences) =>
      _source.write(preferences);
}
