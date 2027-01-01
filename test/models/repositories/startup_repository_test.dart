import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';

void main() {
  test('Visitante começa no login', () async {
    const repository = DefaultStartupRepository();

    expect(
      await repository.getInitialDestination(),
      StartupDestination.login,
    );
  });

  test('Sessão existente leva à Home', () async {
    const repository = DefaultStartupRepository(
      authRepository: _SignedInAuthRepository(),
    );

    expect(
      await repository.getInitialDestination(),
      StartupDestination.home,
    );
  });
}

class _SignedInAuthRepository extends AuthRepository {
  const _SignedInAuthRepository();

  @override
  bool get isSignedIn => true;

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async => AuthOutcome.signedIn;

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async => SignUpOutcome.created;

  @override
  Future<void> signOut() async {}
}
