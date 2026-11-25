enum AuthOutcome { signedIn, invalidCredentials, unavailable }

abstract class AuthRepository {
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  });

  Future<void> signOut();
}

/// Temporary in-memory test credentials; nothing is persisted.
class LocalAuthRepository implements AuthRepository {
  const LocalAuthRepository();

  static const String _testEmail = 'responsavel@example.com';
  static const String _testPassword = 'senha123';

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async {
    if (email.trim() == _testEmail && password == _testPassword) {
      return AuthOutcome.signedIn;
    }
    return AuthOutcome.invalidCredentials;
  }

  @override
  Future<void> signOut() async {}
}
