import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/repositories/auth_repository.dart';

void main() {
  test('LocalAuthRepository aceita apenas o usuário de teste em memória', () async {
    const repository = LocalAuthRepository();

    expect(
      await repository.signIn(
        email: 'responsavel@example.com',
        password: 'senha123',
      ),
      AuthOutcome.signedIn,
    );
    expect(
      await repository.signIn(
        email: 'responsavel@example.com',
        password: 'senha-errada',
      ),
      AuthOutcome.invalidCredentials,
    );
    expect(
      await repository.signIn(
        email: 'outro@example.com',
        password: 'senha123',
      ),
      AuthOutcome.invalidCredentials,
    );
  });
}
