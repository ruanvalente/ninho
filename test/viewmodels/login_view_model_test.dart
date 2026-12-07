import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/viewmodels/login_view_model.dart';

void main() {
  test('canSubmit depende de e-mail e senha preenchidos', () {
    final viewModel = LoginViewModel(authRepository: FakeAuthRepository());
    addTearDown(viewModel.dispose);

    expect(viewModel.canSubmit, isFalse);

    viewModel.emailController.text = 'responsavel@example.com';
    expect(viewModel.canSubmit, isFalse);

    viewModel.passwordController.text = 'senha123';
    expect(viewModel.canSubmit, isTrue);

    viewModel.emailController.text = '   ';
    expect(viewModel.canSubmit, isFalse);
  });

  test('signIn recusa e-mail inválido sem consultar o repositório', () async {
    final repository = FakeAuthRepository();
    final viewModel = LoginViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    viewModel.emailController.text = 'sem-arroba';
    viewModel.passwordController.text = 'senha123';
    await viewModel.signIn();

    expect(repository.calls, 0);
    expect(viewModel.status, LoginStatus.failure);
    expect(viewModel.emailError, 'Informe um e-mail válido.');
    expect(viewModel.errorMessage, isNull);
  });

  test('signIn recusa senha vazia com mensagem humana', () async {
    final repository = FakeAuthRepository();
    final viewModel = LoginViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    viewModel.emailController.text = 'responsavel@example.com';
    await viewModel.signIn();

    expect(repository.calls, 0);
    expect(viewModel.passwordError, 'Informe sua senha.');
    expect(viewModel.errorMessage, isNull);
  });

  test('signIn expõe loading e conclui com sucesso', () async {
    final repository = FakeAuthRepository(delay: const Duration(milliseconds: 10));
    final viewModel = LoginViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    viewModel.emailController.text = 'responsavel@example.com';
    viewModel.passwordController.text = 'senha123';

    final future = viewModel.signIn();
    expect(viewModel.status, LoginStatus.loading);
    expect(viewModel.isLoading, isTrue);

    await future;
    expect(viewModel.status, LoginStatus.success);
    expect(viewModel.errorMessage, isNull);
  });

  test('signIn traduz falhas sem detalhes técnicos', () async {
    for (final entry in {
      AuthOutcome.invalidCredentials:
          'Não foi possível entrar. Confira seus dados e tente novamente.',
      AuthOutcome.unavailable:
          'Agora não foi possível entrar. Tente novamente em instantes.',
    }.entries) {
      final viewModel = LoginViewModel(
        authRepository: FakeAuthRepository(outcome: entry.key),
      );
      addTearDown(viewModel.dispose);

      viewModel.emailController.text = 'responsavel@example.com';
      viewModel.passwordController.text = 'senha123';
      await viewModel.signIn();

      expect(viewModel.status, LoginStatus.failure);
      expect(viewModel.errorMessage, entry.value);
    }
  });

  test('signIn converte exceção do repositório em erro humano', () async {
    final viewModel = LoginViewModel(
      authRepository: ThrowingAuthRepository(),
    );
    addTearDown(viewModel.dispose);

    viewModel.emailController.text = 'responsavel@example.com';
    viewModel.passwordController.text = 'senha123';
    await viewModel.signIn();

    expect(viewModel.status, LoginStatus.failure);
    expect(
      viewModel.errorMessage,
      'Agora não foi possível entrar. Tente novamente em instantes.',
    );
  });

  test('editar após erro limpa as mensagens', () async {
    final viewModel = LoginViewModel(
      authRepository: FakeAuthRepository(outcome: AuthOutcome.unavailable),
    );
    addTearDown(viewModel.dispose);

    viewModel.emailController.text = 'responsavel@example.com';
    viewModel.passwordController.text = 'senha123';
    await viewModel.signIn();
    expect(viewModel.errorMessage, isNotNull);

    viewModel.emailController.text = 'outro@example.com';
    expect(viewModel.status, LoginStatus.idle);
    expect(viewModel.errorMessage, isNull);
  });

  test('Entrar com Google conclui sem exigir campos', () async {
    final viewModel = LoginViewModel(authRepository: FakeAuthRepository());
    addTearDown(viewModel.dispose);

    await viewModel.signInWithGoogle();

    expect(viewModel.status, LoginStatus.success);
    expect(viewModel.isGoogleLoading, isFalse);
    expect(viewModel.errorMessage, isNull);
  });

  test('Cancelamento do Google tem mensagem acolhedora', () async {
    final viewModel = LoginViewModel(
      authRepository: FakeAuthRepository(
        googleOutcome: AuthOutcome.cancelled,
      ),
    );
    addTearDown(viewModel.dispose);

    await viewModel.signInWithGoogle();

    expect(viewModel.status, LoginStatus.failure);
    expect(
      viewModel.errorMessage,
      'Entrada com Google cancelada. Você pode tentar novamente.',
    );
  });

  test('Falha do Google não expõe detalhes técnicos', () async {
    final viewModel = LoginViewModel(
      authRepository: FakeAuthRepository(
        googleOutcome: AuthOutcome.unavailable,
      ),
    );
    addTearDown(viewModel.dispose);

    await viewModel.signInWithGoogle();

    expect(viewModel.status, LoginStatus.failure);
    expect(
      viewModel.errorMessage,
      'Agora não foi possível entrar com o Google. Tente novamente em instantes.',
    );
  });

  test('Google expõe loading apenas no próprio botão', () async {
    final repository = FakeAuthRepository(
      googleOutcome: AuthOutcome.signedIn,
      delay: const Duration(milliseconds: 10),
    );
    final viewModel = LoginViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    final future = viewModel.signInWithGoogle();
    expect(viewModel.isLoading, isTrue);
    expect(viewModel.isGoogleLoading, isTrue);

    await future;
    expect(viewModel.isGoogleLoading, isFalse);
  });

  test('togglePasswordVisibility alterna a visibilidade', () {
    final viewModel = LoginViewModel(authRepository: FakeAuthRepository());
    addTearDown(viewModel.dispose);

    expect(viewModel.obscurePassword, isTrue);
    viewModel.togglePasswordVisibility();
    expect(viewModel.obscurePassword, isFalse);
  });
}

class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({
    this.outcome = AuthOutcome.signedIn,
    this.googleOutcome = AuthOutcome.signedIn,
    this.delay = Duration.zero,
  });

  AuthOutcome outcome;
  AuthOutcome googleOutcome;
  Duration delay;
  int calls = 0;

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async {
    calls++;
    await Future<void>.delayed(delay);
    return outcome;
  }

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    return SignUpOutcome.created;
  }

  @override
  Future<AuthOutcome> signInWithGoogle() async {
    await Future<void>.delayed(delay);
    return googleOutcome;
  }

  @override
  bool get isSignedIn => false;

  @override
  Future<bool> sendPasswordResetEmail(String email) async => false;

  @override
  Future<DeleteAccountOutcome> deleteAccount() async =>
      DeleteAccountOutcome.unavailable;

  @override
  Future<void> signOut() async {}
}

class ThrowingAuthRepository extends AuthRepository {
  const ThrowingAuthRepository();

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async {
    throw StateError('detalhe técnico');
  }

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    throw StateError('detalhe técnico');
  }

  @override
  bool get isSignedIn => false;

  @override
  Future<AuthOutcome> signInWithGoogle() async => AuthOutcome.unavailable;

  @override
  Future<bool> sendPasswordResetEmail(String email) async => false;

  @override
  Future<DeleteAccountOutcome> deleteAccount() async =>
      DeleteAccountOutcome.unavailable;

  @override
  Future<void> signOut() async {}
}
