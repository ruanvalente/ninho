import '../datasources/child_profile_local_data_source.dart';
import '../datasources/consent_local_data_source.dart';
import '../datasources/onboarding_local_data_source.dart';
import '../datasources/routine_local_data_source.dart';
import 'activity_session_repository.dart';

/// Exclusão de dados locais por solicitação do responsável (LGPD,
/// PRODUCT.md §45).
///
/// Os dados da criança no MVP são o perfil, a rotina e as sessões de
/// atividade, todos locais e persistidos; as sessões, que persistem desde
/// a #51 (ADR-0014), passam a ser apagadas aqui. A exclusão
/// da conta remove também o registro de consentimento e o marcador de
/// onboarding, para que um novo cadastro comece do zero.
///
/// Preferências sensoriais são ajustes de acessibilidade do aparelho, não
/// dados da criança: elas são preservadas, como já acontece no logout.
abstract class DataDeletionRepository {
  /// Remove os dados locais da criança (perfil, rotina e sessões).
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
    this.activitySessionRepository,
  });

  final ChildProfileLocalDataSource? childProfileDataSource;
  final RoutineLocalDataSource? routineDataSource;
  final ConsentLocalDataSource? consentDataSource;
  final OnboardingLocalDataSource? onboardingDataSource;
  final ActivitySessionRepository? activitySessionRepository;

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

  ActivitySessionRepository get _sessionRepository =>
      activitySessionRepository ?? const DefaultActivitySessionRepository();

  @override
  Future<void> deleteChildData() async {
    await _childProfileSource.clear();
    await _routineSource.clear();
    await _sessionRepository.clear();
  }

  @override
  Future<void> deleteAccountData() async {
    await deleteChildData();
    await _consentSource.clear();
    await _onboardingSource.clear();
  }
}
