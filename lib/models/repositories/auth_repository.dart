enum AuthOutcome { signedIn, invalidCredentials, cancelled, unavailable }

enum SignUpOutcome { created, emailAlreadyInUse, weakPassword, unavailable }

abstract class AuthRepository {
  const AuthRepository();

  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  });

  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
  });

  /// Entrada com Google. Cancelamento do fluxo não é credencial inválida.
  Future<AuthOutcome> signInWithGoogle() async => AuthOutcome.unavailable;

  /// Retorna `true` quando a mensagem foi solicitada com sucesso.
  Future<bool> sendPasswordResetEmail(String email) async => false;

  bool get isSignedIn => false;

  Future<void> signOut();
}

/// Temporary in-memory account store; nothing is persisted.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository();

  static const String _testEmail = 'responsavel@example.com';
  static const String _testPassword = 'senha123';

  final Map<String, String> _registeredCredentials = <String, String>{};
  bool _isSignedIn = false;

  @override
  bool get isSignedIn => _isSignedIn;

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == _testEmail && password == _testPassword) {
      _isSignedIn = true;
      return AuthOutcome.signedIn;
    }
    final registeredPassword = _registeredCredentials[normalizedEmail];
    if (registeredPassword != null && registeredPassword == password) {
      _isSignedIn = true;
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
    _isSignedIn = true;
    return SignUpOutcome.created;
  }

  @override
  Future<AuthOutcome> signInWithGoogle() async {
    _isSignedIn = true;
    return AuthOutcome.signedIn;
  }

  @override
  Future<bool> sendPasswordResetEmail(String email) async => true;

  @override
  Future<void> signOut() async {
    _isSignedIn = false;
  }
}
