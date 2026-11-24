enum StartupDestination { onboarding, login, home }

abstract class StartupRepository {
  Future<StartupDestination> getInitialDestination();
}

class DefaultStartupRepository implements StartupRepository {
  const DefaultStartupRepository();

  @override
  Future<StartupDestination> getInitialDestination() async {
    // MVP: sem persistência local conectada ainda; default seguro para primeiro acesso.
    return StartupDestination.onboarding;
  }
}
