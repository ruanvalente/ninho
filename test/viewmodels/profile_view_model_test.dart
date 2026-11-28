import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/viewmodels/profile_view_model.dart';

void main() {
  test('estado inicial é idle e canSubmit verdadeiro', () {
    final repository = _RecordingAuthRepository();
    final viewModel = ProfileViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    expect(viewModel.status, ProfileStatus.idle);
    expect(viewModel.canSubmit, isTrue);
    expect(viewModel.isProcessing, isFalse);
    expect(viewModel.isFailure, isFalse);
    expect(viewModel.isSuccess, isFalse);
  });

  test('isSignedIn reflete o repositório', () {
    final repository = _RecordingAuthRepository(signedIn: true);
    final viewModel = ProfileViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    expect(viewModel.isSignedIn, isTrue);
  });

  test('signOut aguarda a conclusão antes de marcar success', () async {
    final completer = Completer<void>();
    final repository = _RecordingAuthRepository(signOutFuture: completer.future);
    final viewModel = ProfileViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    final future = viewModel.signOut();

    expect(viewModel.status, ProfileStatus.processing);
    expect(viewModel.canSubmit, isFalse);
    expect(repository.signOutCalls, 1);

    completer.complete();
    await future;

    expect(viewModel.status, ProfileStatus.success);
    expect(viewModel.isSuccess, isTrue);
    expect(viewModel.canSubmit, isFalse);
    expect(repository.signOutCalls, 1);
  });

  test('signOut só marca success após o Future concluir', () async {
    final repository = _RecordingAuthRepository(
      signOutFuture: Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    final viewModel = ProfileViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    final future = viewModel.signOut();
    expect(viewModel.status, ProfileStatus.processing);

    await future;
    expect(viewModel.status, ProfileStatus.success);
  });

  test('exceção assíncrona do signOut vira failure sem navegar nem limpar dados',
      () async {
    final repository = _RecordingAuthRepository(throwAsync: true);
    final viewModel = ProfileViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.signOut();

    expect(viewModel.status, ProfileStatus.failure);
    expect(viewModel.isFailure, isTrue);
    expect(viewModel.isSuccess, isFalse);
    expect(viewModel.canSubmit, isTrue);
    expect(repository.signOutCalls, 1);
  });

  test('exceção síncrona do signOut vira failure', () async {
    final repository = _RecordingAuthRepository(throwSync: true);
    final viewModel = ProfileViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.signOut();

    expect(viewModel.status, ProfileStatus.failure);
  });

  test('mensagem de erro é humana em pt-BR sem detalhe técnico', () async {
    final repository = _RecordingAuthRepository(throwAsync: true);
    final viewModel = ProfileViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.signOut();

    expect(viewModel.failureMessage, 'Não foi possível sair agora. Tente novamente.');
    expect(viewModel.failureMessage, isNot(contains('StateError')));
    expect(viewModel.failureMessage, isNot(contains('stack')));
  });

  test('mensagem de sucesso é Sessão encerrada.', () async {
    final repository = _RecordingAuthRepository();
    final viewModel = ProfileViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.signOut();

    expect(viewModel.successMessage, 'Sessão encerrada.');
  });

  test('duplo envio enquanto processing chama signOut uma vez', () async {
    final completer = Completer<void>();
    final repository = _RecordingAuthRepository(signOutFuture: completer.future);
    final viewModel = ProfileViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    final first = viewModel.signOut();
    final second = viewModel.signOut();

    expect(repository.signOutCalls, 1);

    completer.complete();
    await first;
    await second;

    expect(viewModel.status, ProfileStatus.success);
    expect(repository.signOutCalls, 1);
  });

  test('após failure, Tentar novamente permite nova tentativa', () async {
    final repository = _RecordingAuthRepository(throwAsync: true);
    final viewModel = ProfileViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.signOut();
    expect(viewModel.status, ProfileStatus.failure);

    repository.throwAsync = false;
    await viewModel.signOut();

    expect(viewModel.status, ProfileStatus.success);
    expect(repository.signOutCalls, 2);
  });

  test('logout não apaga dados locais; só chama signOut no repositório',
      () async {
    final repository = _RecordingAuthRepository(signedIn: true);
    final viewModel = ProfileViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.signOut();

    expect(repository.signOutCalls, 1);
    expect(repository.clearCalls, 0);
    expect(repository.signInCalls, 0);
    expect(repository.isSignedIn, isFalse);
  });

  test('sessão já inválida termina em success e não dispara erro', () async {
    final repository = _RecordingAuthRepository(signedIn: false);
    final viewModel = ProfileViewModel(authRepository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.signOut();

    expect(viewModel.status, ProfileStatus.success);
    expect(viewModel.isSignedIn, isFalse);
  });
}

class _RecordingAuthRepository implements AuthRepository {
  _RecordingAuthRepository({
    this._signedIn = false,
    this.signOutFuture,
    this.throwAsync = false,
    this.throwSync = false,
  });

  bool _signedIn;
  final Future<void>? signOutFuture;
  bool throwAsync;
  bool throwSync;
  int signOutCalls = 0;
  int clearCalls = 0;
  int signInCalls = 0;

  @override
  bool get isSignedIn => _signedIn;

  @override
  Future<AuthOutcome> signIn({required String email, required String password}) {
    signInCalls++;
    return Future<AuthOutcome>.value(AuthOutcome.signedIn);
  }

  @override
  Future<SignUpOutcome> signUp({required String email, required String password}) =>
      Future<SignUpOutcome>.value(SignUpOutcome.created);

  @override
  Future<AuthOutcome> signInWithGoogle() =>
      Future<AuthOutcome>.value(AuthOutcome.signedIn);

  @override
  Future<bool> sendPasswordResetEmail(String email) => Future<bool>.value(true);

  @override
  Future<void> signOut() {
    signOutCalls++;
    if (throwSync) throw StateError('detalhe técnico sensível');
    if (throwAsync) {
      return Future<void>.error(StateError('detalhe técnico sensível'));
    }
    _signedIn = false;
    return signOutFuture ?? Future<void>.value();
  }
}
