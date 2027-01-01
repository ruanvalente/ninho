import 'account_cleanup_store.dart';
import 'auth_repository.dart';

enum StartupDestination {
  onboarding,
  login,
  home,
  accountCleanup,
  consent,
  profileSelection,
}

abstract class StartupRepository {
  Future<StartupDestination> getInitialDestination();
}

/// Sessão remota quando há autenticação; login para visitantes.
class DefaultStartupRepository implements StartupRepository {
  const DefaultStartupRepository({
    this.authRepository,
    this.accountCleanupStore,
  });

  final AuthRepository? authRepository;
  final AccountCleanupStore? accountCleanupStore;

  @override
  Future<StartupDestination> getInitialDestination() async {
    if ((await accountCleanupStore?.isPending()) ?? false) {
      return StartupDestination.accountCleanup;
    }
    if (authRepository?.isSignedIn ?? false) {
      return StartupDestination.home;
    }
    return StartupDestination.login;
  }
}
