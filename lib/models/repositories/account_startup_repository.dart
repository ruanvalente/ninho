import '../datasources/account_storage_scope.dart';
import 'account_access_repository.dart';
import 'account_cleanup_store.dart';
import 'data_deletion_repository.dart';
import 'local_account_repositories.dart';
import 'onboarding_repository.dart';
import 'scoped_account_cleanup_store.dart';
import 'startup_repository.dart';

typedef AccountCleanupTarget = ({
  DataDeletionRepository repository,
  AccountCleanupStore store,
});

class AccountStartupRepository implements StartupRepository {
  AccountStartupRepository({
    required this.access,
    required this.onboarding,
    this.explicitEntry = false,
  });

  final AccountAccessRepository access;
  final OnboardingRepository onboarding;
  final bool explicitEntry;
  AccountCleanupTarget? _cleanupTarget;
  StartupDestination? _destination;

  AccountCleanupTarget? get cleanupTarget => _cleanupTarget;
  bool get mayAuthenticate =>
      _destination == StartupDestination.login && !access.isCurrent;
  bool get mayRequestConsent =>
      _destination == StartupDestination.consent && access.isCurrent;
  bool get mayAccessData =>
      access.canAccess &&
      switch (_destination) {
        StartupDestination.onboarding ||
        StartupDestination.home ||
        StartupDestination.profileSelection => true,
        _ => false,
      };

  @override
  Future<StartupDestination> getInitialDestination() async {
    _destination = null;
    _cleanupTarget = null;
    final destination = await _resolveDestination();
    _destination = destination;
    return destination;
  }

  Future<StartupDestination> _resolveDestination() async {
    final pendingAccount = await ScopedAccountCleanupStore.pendingAccountId();
    if (pendingAccount != null) {
      _cleanupTarget = (
        repository: LocalAccountRepositories(
          AccountStorageScope(pendingAccount),
        ).deletion,
        store: ScopedAccountCleanupStore(pendingAccount),
      );
      return StartupDestination.accountCleanup;
    }

    const previousCleanup = SharedPreferencesAccountCleanupStore();
    if (await previousCleanup.isPending()) {
      // An operation explicitly confirmed before account scoping was added.
      _cleanupTarget = (
        repository: const DefaultDataDeletionRepository(),
        store: previousCleanup,
      );
      return StartupDestination.accountCleanup;
    }

    if (!access.isCurrent) return StartupDestination.login;
    if (!await access.checkConsent()) {
      return access.isCurrent
          ? StartupDestination.consent
          : StartupDestination.login;
    }
    final completed = await onboarding.isCompleted();
    if (!access.canAccess) return StartupDestination.login;
    if (!completed) return StartupDestination.onboarding;
    return explicitEntry
        ? StartupDestination.profileSelection
        : StartupDestination.home;
  }
}
