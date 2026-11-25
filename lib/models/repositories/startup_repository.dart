enum StartupDestination { onboarding, login, home }

abstract class StartupRepository {
  Future<StartupDestination> getInitialDestination();
}

/// Temporary local-test flow: first access starts at login until persistence is wired.
class DefaultStartupRepository implements StartupRepository {
  const DefaultStartupRepository();

  @override
  Future<StartupDestination> getInitialDestination() async {
    return StartupDestination.login;
  }
}
