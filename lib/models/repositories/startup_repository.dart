import 'auth_repository.dart';

enum StartupDestination { onboarding, login, home }

abstract class StartupRepository {
  Future<StartupDestination> getInitialDestination();
}

/// Sessão remota quando há autenticação; login para visitantes.
class DefaultStartupRepository implements StartupRepository {
  const DefaultStartupRepository({this.authRepository});

  final AuthRepository? authRepository;

  @override
  Future<StartupDestination> getInitialDestination() async {
    if (authRepository?.isSignedIn ?? false) {
      return StartupDestination.home;
    }
    return StartupDestination.login;
  }
}
