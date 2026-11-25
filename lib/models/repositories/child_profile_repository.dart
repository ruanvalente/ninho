import '../datasources/child_profile_local_data_source.dart';
import '../entities/child_profile.dart';

/// Contrato do perfil da criança. A View não conhece esta camada (ADR-0001).
abstract class ChildProfileRepository {
  Future<ChildProfile?> getProfile();

  Future<void> saveProfile(ChildProfile profile);

  Future<void> clearProfile();
}

/// Repositório padrão apoiado na persistência local do MVP.
class DefaultChildProfileRepository implements ChildProfileRepository {
  const DefaultChildProfileRepository({this.dataSource});

  final ChildProfileLocalDataSource? dataSource;

  ChildProfileLocalDataSource get _source =>
      dataSource ?? const SharedPreferencesChildProfileLocalDataSource();

  @override
  Future<ChildProfile?> getProfile() => _source.read();

  @override
  Future<void> saveProfile(ChildProfile profile) => _source.write(profile);

  @override
  Future<void> clearProfile() => _source.clear();
}
