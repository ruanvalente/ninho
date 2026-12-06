import '../datasources/account_storage_scope.dart';
import '../datasources/activity_session_local_data_source.dart';
import '../datasources/child_profile_local_data_source.dart';
import '../datasources/consent_local_data_source.dart';
import '../datasources/onboarding_local_data_source.dart';
import '../datasources/routine_local_data_source.dart';
import '../entities/consent_record.dart';
import 'activity_session_repository.dart';
import 'child_profile_repository.dart';
import 'consent_repository.dart';
import 'data_deletion_repository.dart';
import 'onboarding_repository.dart';
import 'routine_repository.dart';

class LocalAccountRepositories {
  LocalAccountRepositories(
    AccountStorageScope scope, {
    ActivitySessionUpdates? sessionUpdates,
  }) : _sessionUpdates = sessionUpdates ?? ActivitySessionUpdates(),
       _child = SharedPreferencesChildProfileLocalDataSource(scope: scope),
      _routine = SharedPreferencesRoutineLocalDataSource(scope: scope),
      _sessions = SharedPreferencesActivitySessionLocalDataSource(scope: scope),
      _consent = SharedPreferencesConsentLocalDataSource(scope: scope),
      _onboarding = SharedPreferencesOnboardingLocalDataSource(scope: scope);

  final ActivitySessionUpdates _sessionUpdates;
  final ChildProfileLocalDataSource _child;
  final RoutineLocalDataSource _routine;
  final ActivitySessionLocalDataSource _sessions;
  final ConsentLocalDataSource _consent;
  final OnboardingLocalDataSource _onboarding;

  late final childProfile = DefaultChildProfileRepository(dataSource: _child);
  late final routine = DefaultRoutineRepository(dataSource: _routine);
  late final sessions = DefaultActivitySessionRepository(
    dataSource: _sessions,
    updates: _sessionUpdates,
  );
  late final consent = DefaultConsentRepository(dataSource: _consent);
  late final onboarding = DefaultOnboardingRepository(dataSource: _onboarding);
  late final deletion = DefaultDataDeletionRepository(
    childProfileDataSource: _child,
    routineDataSource: _routine,
    consentDataSource: _consent,
    onboardingDataSource: _onboarding,
    activitySessionRepository: sessions,
  );
}

/// The UID is resolved once, after successful email registration.
class RegistrationConsentRepository implements ConsentRepository {
  const RegistrationConsentRepository(this.currentAccountId);

  final String? Function() currentAccountId;

  ConsentRepository _currentRepository() {
    final id = currentAccountId();
    return DefaultConsentRepository(
      dataSource: SharedPreferencesConsentLocalDataSource(
        scope: AccountStorageScope(
          id,
          isCurrent: () => currentAccountId() == id,
        ),
      ),
    );
  }

  @override
  Future<void> recordConsent(ConsentRecord consent) =>
      _currentRepository().recordConsent(consent);

  @override
  Future<ConsentRecord?> getConsent() => _currentRepository().getConsent();

  @override
  Future<void> clearConsent() => _currentRepository().clearConsent();
}
