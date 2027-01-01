import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/datasources/auth_data_source.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/firebase_auth_repository.dart';

void main() {
  test('Repositório delega e-mail/senha ao datasource', () async {
    final dataSource = _FakeAuthDataSource();
    final repository = FirebaseAuthRepository(dataSource: dataSource);
    addTearDown(repository.signOut);

    expect(
      await repository.signIn(email: ' ana@example.com ', password: 'senha123'),
      AuthOutcome.signedIn,
    );
    expect(dataSource.lastEmail, ' ana@example.com ');
    expect(
      await repository.signUp(
        email: 'ana@example.com',
        password: 'senha123',
        displayName: 'Ana Maria',
      ),
      SignUpOutcome.created,
    );
    expect(dataSource.lastDisplayName, 'Ana Maria');
  });

  test('Nome disponível da sessão Google é delegado ao datasource', () async {
    final dataSource = _FakeAuthDataSource()..currentDisplayName = 'Íris Maria';
    final repository = FirebaseAuthRepository(dataSource: dataSource);

    expect(await repository.signInWithGoogle(), AuthOutcome.signedIn);
    expect(repository.currentDisplayName, 'Íris Maria');
    dataSource.currentDisplayName = null;
    expect(repository.currentDisplayName, isNull);
  });

  test('Repositório preserva cancelamento e senha fraca', () async {
    final dataSource = _FakeAuthDataSource(
      googleOutcome: AuthOutcome.cancelled,
      signUpOutcome: SignUpOutcome.weakPassword,
      resetSent: false,
    );
    final repository = FirebaseAuthRepository(dataSource: dataSource);

    expect(await repository.signInWithGoogle(), AuthOutcome.cancelled);
    expect(
      await repository.signUp(email: 'ana@example.com', password: '123'),
      SignUpOutcome.weakPassword,
    );
    expect(
      await repository.sendPasswordResetEmail('ana@example.com'),
      isFalse,
    );
  });

  test('Sessão e saída são refletidas pelo datasource', () async {
    final dataSource = _FakeAuthDataSource(isSignedIn: true);
    final repository = FirebaseAuthRepository(dataSource: dataSource);

    expect(repository.isSignedIn, isTrue);
    await repository.signOut();
    expect(dataSource.signOutCalls, 1);
    expect(
      await repository.sendPasswordResetEmail('ana@example.com'),
      isTrue,
    );
  });

  test('Exclusão de conta é delegada ao datasource', () async {
    final dataSource = _FakeAuthDataSource(
      deleteAccountOutcome: DeleteAccountOutcome.requiresRecentLogin,
    );
    final repository = FirebaseAuthRepository(dataSource: dataSource);

    expect(
      await repository.deleteAccount(),
      DeleteAccountOutcome.requiresRecentLogin,
    );
    expect(dataSource.deleteAccountCalls, 1);
  });
}

class _FakeAuthDataSource implements AuthDataSource {
  _FakeAuthDataSource({
    this.googleOutcome = AuthOutcome.signedIn,
    this.signUpOutcome = SignUpOutcome.created,
    this.resetSent = true,
    this.isSignedIn = false,
    this.deleteAccountOutcome = DeleteAccountOutcome.deleted,
  });

  @override
  bool isSignedIn;
  @override
  String? currentDisplayName;
  final AuthOutcome googleOutcome;
  final SignUpOutcome signUpOutcome;
  final bool resetSent;
  final DeleteAccountOutcome deleteAccountOutcome;
  String? lastEmail;
  String? lastDisplayName;
  int signOutCalls = 0;
  int deleteAccountCalls = 0;

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async {
    lastEmail = email;
    return AuthOutcome.signedIn;
  }

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    lastDisplayName = displayName;
    return signUpOutcome;
  }

  @override
  Future<AuthOutcome> signInWithGoogle() async => googleOutcome;

  @override
  Future<bool> sendPasswordResetEmail(String email) async => resetSent;

  @override
  Future<DeleteAccountOutcome> deleteAccount() async {
    deleteAccountCalls += 1;
    return deleteAccountOutcome;
  }

  @override
  Future<void> signOut() async {
    signOutCalls += 1;
  }
}
