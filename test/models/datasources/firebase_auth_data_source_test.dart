import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ninho/models/datasources/firebase_auth_data_source.dart';
import 'package:ninho/models/repositories/auth_repository.dart';

void main() {
  test('Cadastro grava o nome e leitura usa apenas a sessão atual', () async {
    final auth = _FakeFirebaseAuth();
    final dataSource = FirebaseAuthDataSource(auth: auth);

    final outcome = await dataSource.signUp(
      email: 'ana@example.com',
      password: 'senha-ficticia',
      displayName: '  Ana Maria  ',
    );

    expect(outcome, SignUpOutcome.created);
    expect(dataSource.currentDisplayName, 'Ana Maria');
    auth.currentUser = _FakeUser(uid: 'google', displayName: 'Íris Silva');
    expect(dataSource.currentDisplayName, 'Íris Silva');
    auth.currentUser = null;
    expect(dataSource.currentDisplayName, isNull);
  });

  test('Falha ao salvar o nome não invalida uma conta já criada', () async {
    final auth = _FakeFirebaseAuth(failProfileUpdate: true);
    final dataSource = FirebaseAuthDataSource(auth: auth);

    expect(
      await dataSource.signUp(
        email: 'ana@example.com',
        password: 'senha-ficticia',
        displayName: 'Ana Maria',
      ),
      SignUpOutcome.created,
    );
    expect(dataSource.isSignedIn, isTrue);
    expect(dataSource.currentDisplayName, isNull);
  });
}

class _FakeFirebaseAuth implements FirebaseAuth {
  _FakeFirebaseAuth({this.failProfileUpdate = false});

  final bool failProfileUpdate;
  @override
  User? currentUser;

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final user = _FakeUser(uid: 'email', failProfileUpdate: failProfileUpdate);
    currentUser = user;
    return _FakeCredential(user);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCredential implements UserCredential {
  const _FakeCredential(this.user);

  @override
  final User user;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUser implements User {
  _FakeUser({
    required this.uid,
    this.displayName,
    this.failProfileUpdate = false,
  });

  final bool failProfileUpdate;
  @override
  final String uid;
  @override
  String? displayName;

  @override
  Future<void> updateDisplayName(String? displayName) async {
    if (failProfileUpdate) {
      throw FirebaseAuthException(code: 'network-request-failed');
    }
    this.displayName = displayName;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
