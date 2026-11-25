import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/repositories/auth_repository.dart';

void main() {
  test('LocalAuthRepository aceita o usuário de teste em memória', () async {
    final repository = LocalAuthRepository();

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

  test('Cadastro em memória permite entrar com a nova conta', () async {
    final repository = LocalAuthRepository();

    final outcome = await repository.signUp(
      email: 'nova@example.com',
      password: 'senhaSegura123',
    );

    expect(outcome, SignUpOutcome.created);
    expect(
      await repository.signIn(
        email: ' nova@example.com ',
        password: 'senhaSegura123',
      ),
      AuthOutcome.signedIn,
    );
  });

  test('Cadastro rejeita e-mail já usado', () async {
    final repository = LocalAuthRepository();

    expect(
      await repository.signUp(
        email: 'responsavel@example.com',
        password: 'senhaSegura123',
      ),
      SignUpOutcome.emailAlreadyInUse,
    );

    await repository.signUp(
      email: 'nova@example.com',
      password: 'senhaSegura123',
    );
    expect(
      await repository.signUp(
        email: 'NOVA@example.com',
        password: 'outraSenha123',
      ),
      SignUpOutcome.emailAlreadyInUse,
    );
  });
}
