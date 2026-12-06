import 'package:shared_preferences/shared_preferences.dart';

/// Local key-value source for the first-access completion flag.
abstract class OnboardingLocalDataSource {
  Future<bool> isCompleted();

  Future<void> markCompleted();

  /// Remove o marcador de onboarding concluído (exclusão de conta, LGPD).
  Future<void> clear();
}

/// Stores the completion flag with the platform preferences API.
class SharedPreferencesOnboardingLocalDataSource
    implements OnboardingLocalDataSource {
  const SharedPreferencesOnboardingLocalDataSource();

  static const String _completionKey = 'onboarding_completed';

  @override
  Future<bool> isCompleted() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_completionKey) ?? false;
  }

  @override
  Future<void> markCompleted() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_completionKey, true);
  }

  @override
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.remove(_completionKey)) {
      throw StateError('Could not clear local onboarding');
    }
  }
}
