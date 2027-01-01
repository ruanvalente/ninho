import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/viewmodels/forgot_password_view_model.dart';

void main() {
  test('Valida e-mail antes de consultar o repositório', () async {
    final repository = _FakeResetRepository();
    final viewModel = ForgotPasswordViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    viewModel.emailController.text = 'sem-arroba';
    await viewModel.sendInstructions();

    expect(repository.calls, 0);
    expect(viewModel.emailError, 'Informe um e-mail válido.');
    expect(viewModel.status, ForgotPasswordStatus.failure);
  });

  test('Sucesso usa mensagem que não revela existência da conta', () async {
    final repository = _FakeResetRepository();
    final viewModel = ForgotPasswordViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    viewModel.emailController.text = 'ana@example.com';
    await viewModel.sendInstructions();

    expect(repository.calls, 1);
    expect(repository.email, 'ana@example.com');
    expect(viewModel.status, ForgotPasswordStatus.success);
    expect(viewModel.errorMessage, isNull);
  });

  test('Falha do repositório gera mensagem humana', () async {
    final repository = _FakeResetRepository(sent: false);
    final viewModel = ForgotPasswordViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    viewModel.emailController.text = 'ana@example.com';
    await viewModel.sendInstructions();

    expect(viewModel.status, ForgotPasswordStatus.failure);
    expect(
      viewModel.errorMessage,
      'Agora não foi possível enviar as instruções. Tente novamente em instantes.',
    );
  });

  test('Loading é exposto enquanto o repositório responde', () async {
    final completer = Completer<bool>();
    final repository = _FakeResetRepository(completer: completer);
    final viewModel = ForgotPasswordViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    viewModel.emailController.text = 'ana@example.com';
    final future = viewModel.sendInstructions();
    expect(viewModel.isLoading, isTrue);

    completer.complete(true);
    await future;
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.isSuccess, isTrue);
  });

  test('Editar após erro limpa as mensagens', () async {
    final repository = _FakeResetRepository(sent: false);
    final viewModel = ForgotPasswordViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    viewModel.emailController.text = 'ana@example.com';
    await viewModel.sendInstructions();
    expect(viewModel.errorMessage, isNotNull);

    viewModel.emailController.text = 'outra@example.com';
    expect(viewModel.status, ForgotPasswordStatus.idle);
    expect(viewModel.errorMessage, isNull);
  });

  test('Resultado após dispose não notifica', () async {
    final completer = Completer<bool>();
    final repository = _FakeResetRepository(completer: completer);
    final viewModel = ForgotPasswordViewModel(authRepository: repository);

    viewModel.emailController.text = 'ana@example.com';
    final future = viewModel.sendInstructions();
    viewModel.dispose();
    completer.complete(true);
    await future;

    expect(viewModel.status, ForgotPasswordStatus.loading);
  });
}

class _FakeResetRepository extends AuthRepository {
  _FakeResetRepository({this.sent = true, this.completer});

  final bool sent;
  final Completer<bool>? completer;
  int calls = 0;
  String? email;

  @override
  Future<bool> sendPasswordResetEmail(String email) async {
    calls += 1;
    this.email = email;
    return completer?.future ?? sent;
  }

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
