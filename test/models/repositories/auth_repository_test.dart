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

  test('Nome do cadastro volta no login e não aparece em outra sessão',
      () async {
    final repository = LocalAuthRepository();
    await repository.signUp(
      email: 'ana@example.com',
      password: 'senhaSegura123',
      displayName: '  Ana Maria  ',
    );
    expect(repository.currentDisplayName, 'Ana Maria');

    await repository.signOut();
    expect(repository.currentDisplayName, isNull);
    await repository.signInWithGoogle();
    expect(repository.currentDisplayName, isNull);
    await repository.signIn(
      email: 'responsavel@example.com',
      password: 'senha123',
    );
    expect(repository.currentDisplayName, isNull);
    await repository.signIn(
      email: 'ana@example.com',
      password: 'senhaSegura123',
    );
    expect(repository.currentDisplayName, 'Ana Maria');
  });

  test('Excluir conta remove as credenciais e encerra a sessão', () async {
    final repository = LocalAuthRepository();

    await repository.signUp(
      email: 'nova@example.com',
      password: 'senhaSegura123',
    );
    expect(repository.isSignedIn, isTrue);

    expect(await repository.deleteAccount(), DeleteAccountOutcome.deleted);
    expect(repository.isSignedIn, isFalse);
    expect(
      await repository.signIn(
        email: 'nova@example.com',
        password: 'senhaSegura123',
      ),
      AuthOutcome.invalidCredentials,
    );
  });

  test('Excluir conta sem sessão é indisponível e não apaga nada', () async {
    final repository = LocalAuthRepository();

    await repository.signUp(
      email: 'nova@example.com',
      password: 'senhaSegura123',
    );
    await repository.signOut();

    expect(await repository.deleteAccount(), DeleteAccountOutcome.unavailable);
    expect(
      await repository.signIn(
        email: 'nova@example.com',
        password: 'senhaSegura123',
      ),
      AuthOutcome.signedIn,
    );
  });
}
