import '../datasources/auth_data_source.dart';
import '../datasources/firebase_auth_data_source.dart';
import 'auth_repository.dart';

/// Repositório de autenticação usado em produção.
class FirebaseAuthRepository extends AuthRepository {
  FirebaseAuthRepository({AuthDataSource? dataSource}) : _injected = dataSource;

  final AuthDataSource? _injected;

  AuthDataSource get _source => _injected ?? FirebaseAuthDataSource();

  @override
  bool get isSignedIn => _source.isSignedIn;

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) => _source.signIn(email: email, password: password);

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
  }) => _source.signUp(email: email, password: password);

  @override
  Future<AuthOutcome> signInWithGoogle() => _source.signInWithGoogle();

  @override
  Future<bool> sendPasswordResetEmail(String email) =>
      _source.sendPasswordResetEmail(email);

  @override
  Future<DeleteAccountOutcome> deleteAccount() => _source.deleteAccount();

  @override
  Future<void> signOut() => _source.signOut();
}
