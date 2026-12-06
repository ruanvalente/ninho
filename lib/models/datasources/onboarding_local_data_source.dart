import 'package:shared_preferences/shared_preferences.dart';

import 'account_storage_scope.dart';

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
  const SharedPreferencesOnboardingLocalDataSource({this.scope});

  final AccountStorageScope? scope;

  static const String _completionKey = 'onboarding_completed';

  String get _key => scope?.key(_completionKey) ?? _completionKey;

  @override
  Future<bool> isCompleted() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_key) ?? false;
  }

  @override
  Future<void> markCompleted() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setBool(_key, true)) {
      throw StateError('Could not persist local onboarding completion');
    }
  }

  @override
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.remove(_key)) {
      throw StateError('Could not clear local onboarding');
    }
  }
}
