import '../datasources/onboarding_local_data_source.dart';

/// Contract for the first-access completion state.
abstract class OnboardingRepository {
  Future<bool> isCompleted();

  Future<void> markCompleted();
}

/// Default repository backed by local storage.
class DefaultOnboardingRepository implements OnboardingRepository {
  const DefaultOnboardingRepository({this.dataSource});

  final OnboardingLocalDataSource? dataSource;

  OnboardingLocalDataSource get _source =>
      dataSource ?? const SharedPreferencesOnboardingLocalDataSource();

  @override
  Future<bool> isCompleted() => _source.isCompleted();

  @override
  Future<void> markCompleted() => _source.markCompleted();
}
