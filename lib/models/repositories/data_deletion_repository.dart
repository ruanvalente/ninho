import '../datasources/child_profile_local_data_source.dart';
import '../datasources/consent_local_data_source.dart';
import '../datasources/onboarding_local_data_source.dart';
import '../datasources/routine_local_data_source.dart';

/// Exclusão de dados locais por solicitação do responsável (LGPD,
/// PRODUCT.md §45).
///
/// Os dados da criança no MVP são o perfil e a rotina, ambos locais; as
/// sessões de atividade vivem apenas em memória. A exclusão da conta remove
/// também o registro de consentimento e o marcador de onboarding, para que
/// um novo cadastro comece do zero.
///
/// Preferências sensoriais são ajustes de acessibilidade do aparelho, não
/// dados da criança: elas são preservadas, como já acontece no logout.
abstract class DataDeletionRepository {
  /// Remove os dados locais da criança (perfil e rotina).
  Future<void> deleteChildData();

  /// Remove todos os dados locais da conta.
  Future<void> deleteAccountData();
}

class DefaultDataDeletionRepository implements DataDeletionRepository {
  const DefaultDataDeletionRepository({
    this.childProfileDataSource,
    this.routineDataSource,
    this.consentDataSource,
    this.onboardingDataSource,
  });

  final ChildProfileLocalDataSource? childProfileDataSource;
  final RoutineLocalDataSource? routineDataSource;
  final ConsentLocalDataSource? consentDataSource;
  final OnboardingLocalDataSource? onboardingDataSource;

  ChildProfileLocalDataSource get _childProfileSource =>
      childProfileDataSource ??
      const SharedPreferencesChildProfileLocalDataSource();

  RoutineLocalDataSource get _routineSource =>
      routineDataSource ?? const SharedPreferencesRoutineLocalDataSource();

  ConsentLocalDataSource get _consentSource =>
      consentDataSource ?? const SharedPreferencesConsentLocalDataSource();

  OnboardingLocalDataSource get _onboardingSource =>
      onboardingDataSource ??
      const SharedPreferencesOnboardingLocalDataSource();

  @override
  Future<void> deleteChildData() async {
    await _childProfileSource.clear();
    await _routineSource.clear();
  }

  @override
  Future<void> deleteAccountData() async {
    await deleteChildData();
    await _consentSource.clear();
    await _onboardingSource.clear();
  }
}
