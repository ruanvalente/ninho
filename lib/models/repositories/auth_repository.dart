enum AuthOutcome { signedIn, invalidCredentials, unavailable }

enum SignUpOutcome { created, emailAlreadyInUse, unavailable }

abstract class AuthRepository {
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  });

  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
  });

  Future<void> signOut();
}

/// Temporary in-memory account store; nothing is persisted.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository();

  static const String _testEmail = 'responsavel@example.com';
  static const String _testPassword = 'senha123';

  final Map<String, String> _registeredCredentials = <String, String>{};

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == _testEmail && password == _testPassword) {
      return AuthOutcome.signedIn;
    }
    final registeredPassword = _registeredCredentials[normalizedEmail];
    if (registeredPassword != null && registeredPassword == password) {
      return AuthOutcome.signedIn;
    }
    return AuthOutcome.invalidCredentials;
  }

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == _testEmail ||
        _registeredCredentials.containsKey(normalizedEmail)) {
      return SignUpOutcome.emailAlreadyInUse;
    }
    _registeredCredentials[normalizedEmail] = password;
    return SignUpOutcome.created;
  }

  @override
  Future<void> signOut() async {}
}
