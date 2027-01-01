enum AuthOutcome { signedIn, invalidCredentials, cancelled, unavailable }

enum SignUpOutcome { created, emailAlreadyInUse, weakPassword, unavailable }

/// Resultado da exclusão da conta remota.
enum DeleteAccountOutcome {
  /// Conta excluída.
  deleted,

  /// O Firebase exige login recente para excluir a conta.
  requiresRecentLogin,

  /// Não foi possível excluir (sem sessão, sem rede ou erro desconhecido).
  unavailable,
}

abstract class AuthRepository {
  const AuthRepository();

  String? get currentDisplayName => null;

  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  });

  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  });

  /// Entrada com Google. Cancelamento do fluxo não é credencial inválida.
  Future<AuthOutcome> signInWithGoogle() async => AuthOutcome.unavailable;

  /// Retorna `true` quando a mensagem foi solicitada com sucesso.
  Future<bool> sendPasswordResetEmail(String email) async => false;

  /// Exclui a conta de acesso. Não remove dados locais: isso é papel do
  /// repositório de exclusão de dados, chamado pelo ViewModel após o
  /// sucesso aqui.
  Future<DeleteAccountOutcome> deleteAccount() async =>
      DeleteAccountOutcome.unavailable;

  bool get isSignedIn => false;

  Future<void> signOut();
}

/// Temporary in-memory account store; nothing is persisted.
class LocalAuthRepository extends AuthRepository {
  LocalAuthRepository();

  static const String _testEmail = 'responsavel@example.com';
  static const String _testPassword = 'senha123';

  final Map<String, String> _registeredCredentials = <String, String>{};
  final Map<String, String> _displayNames = <String, String>{};
  bool _isSignedIn = false;
  String? _signedInEmail;

  @override
  bool get isSignedIn => _isSignedIn;

  @override
  String? get currentDisplayName =>
      _isSignedIn ? _displayNames[_signedInEmail] : null;

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == _testEmail && password == _testPassword) {
      _isSignedIn = true;
      _signedInEmail = normalizedEmail;
      return AuthOutcome.signedIn;
    }
    final registeredPassword = _registeredCredentials[normalizedEmail];
    if (registeredPassword != null && registeredPassword == password) {
      _isSignedIn = true;
      _signedInEmail = normalizedEmail;
      return AuthOutcome.signedIn;
    }
    return AuthOutcome.invalidCredentials;
  }

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail == _testEmail ||
        _registeredCredentials.containsKey(normalizedEmail)) {
      return SignUpOutcome.emailAlreadyInUse;
    }
    _registeredCredentials[normalizedEmail] = password;
    if (displayName != null && displayName.trim().isNotEmpty) {
      _displayNames[normalizedEmail] = displayName.trim();
    }
    _isSignedIn = true;
    _signedInEmail = normalizedEmail;
    return SignUpOutcome.created;
  }

  @override
  Future<AuthOutcome> signInWithGoogle() async {
    _isSignedIn = true;
    _signedInEmail = null;
    return AuthOutcome.signedIn;
  }

  @override
  Future<bool> sendPasswordResetEmail(String email) async => true;

  @override
  Future<DeleteAccountOutcome> deleteAccount() async {
    if (!_isSignedIn) return DeleteAccountOutcome.unavailable;
    if (_signedInEmail != null) {
      _registeredCredentials.remove(_signedInEmail);
      _displayNames.remove(_signedInEmail);
    }
    _signedInEmail = null;
    _isSignedIn = false;
    return DeleteAccountOutcome.deleted;
  }

  @override
  Future<void> signOut() async {
    _isSignedIn = false;
    _signedInEmail = null;
  }
}
