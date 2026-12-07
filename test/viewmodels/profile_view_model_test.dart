import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/repositories/account_cleanup_store.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/data_deletion_repository.dart';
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

  test('deleteChildData exclui dados locais e mantém a conta', () async {
    final authRepository = _RecordingAuthRepository(signedIn: true);
    final deletionRepository = _FakeDataDeletionRepository();
    final viewModel = ProfileViewModel(
      authRepository: authRepository,
      dataDeletionRepository: deletionRepository,
    );
    addTearDown(viewModel.dispose);

    await viewModel.deleteChildData();

    expect(viewModel.status, ProfileStatus.success);
    expect(viewModel.completedAction, ProfileAction.deleteChildData);
    expect(viewModel.successMessage, 'Dados da criança excluídos.');
    expect(deletionRepository.deleteChildDataCalls, 1);
    expect(deletionRepository.deleteAccountDataCalls, 0);
    expect(authRepository.isSignedIn, isTrue);
    expect(authRepository.deleteAccountCalls, 0);
  });

  test('falha ao excluir dados da criança vira failure com mensagem humana',
      () async {
    final deletionRepository = _FakeDataDeletionRepository(shouldThrow: true);
    final viewModel = ProfileViewModel(
      authRepository: _RecordingAuthRepository(signedIn: true),
      dataDeletionRepository: deletionRepository,
    );
    addTearDown(viewModel.dispose);

    await viewModel.deleteChildData();

    expect(viewModel.status, ProfileStatus.failure);
    expect(
      viewModel.failureMessage,
      'Não foi possível excluir os dados agora. Tente novamente.',
    );
    expect(viewModel.canSubmit, isTrue);
  });

  test('deleteAccount exclui a conta remota e os dados locais', () async {
    final authRepository = _RecordingAuthRepository(signedIn: true);
    final deletionRepository = _FakeDataDeletionRepository();
    final viewModel = ProfileViewModel(
      authRepository: authRepository,
      dataDeletionRepository: deletionRepository,
    );
    addTearDown(viewModel.dispose);

    await viewModel.deleteAccount();

    expect(viewModel.status, ProfileStatus.success);
    expect(viewModel.completedAction, ProfileAction.deleteAccount);
    expect(viewModel.successMessage, 'Conta excluída.');
    expect(authRepository.deleteAccountCalls, 1);
    expect(authRepository.isSignedIn, isFalse);
    expect(deletionRepository.deleteAccountDataCalls, 1);
  });

  test('falha local é parcial e retry não exclui a conta remota novamente',
      () async {
    final authRepository = _RecordingAuthRepository(signedIn: true);
    final deletionRepository = _FakeDataDeletionRepository(shouldThrow: true);
    final cleanupStore = _FakeAccountCleanupStore();
    final viewModel = ProfileViewModel(
      authRepository: authRepository,
      dataDeletionRepository: deletionRepository,
      accountCleanupStore: cleanupStore,
    );
    addTearDown(viewModel.dispose);

    await viewModel.deleteAccount();

    expect(viewModel.status, ProfileStatus.cleanupPending);
    expect(viewModel.isSuccess, isFalse);
    expect(viewModel.failureMessage, contains('A conta foi excluída'));
    expect(await cleanupStore.isPending(), isTrue);
    expect(authRepository.isSignedIn, isFalse);

    viewModel.resetAction();
    await viewModel.deleteAccount();
    expect(viewModel.status, ProfileStatus.cleanupPending);
    expect(deletionRepository.deleteAccountDataCalls, 1);

    deletionRepository.shouldThrow = false;
    await viewModel.retryAccountCleanup();

    expect(authRepository.deleteAccountCalls, 1);
    expect(deletionRepository.deleteAccountDataCalls, 2);
    expect(viewModel.status, ProfileStatus.success);
    expect(await cleanupStore.isPending(), isFalse);
  });

  test('falha na exclusão remota não apaga dados locais', () async {
    final authRepository = _RecordingAuthRepository(
      signedIn: true,
      deleteAccountOutcome: DeleteAccountOutcome.unavailable,
    );
    final deletionRepository = _FakeDataDeletionRepository();
    final cleanupStore = _FakeAccountCleanupStore();
    final viewModel = ProfileViewModel(
      authRepository: authRepository,
      dataDeletionRepository: deletionRepository,
      accountCleanupStore: cleanupStore,
    );
    addTearDown(viewModel.dispose);

    await viewModel.deleteAccount();

    expect(viewModel.status, ProfileStatus.failure);
    expect(
      viewModel.failureMessage,
      'Não foi possível excluir sua conta agora. Tente novamente.',
    );
    expect(deletionRepository.deleteAccountDataCalls, 0);
    expect(authRepository.isSignedIn, isTrue);
    expect(await cleanupStore.isPending(), isFalse);
  });

  test('login recente exigido vira mensagem pedindo novo login', () async {
    final authRepository = _RecordingAuthRepository(
      signedIn: true,
      deleteAccountOutcome: DeleteAccountOutcome.requiresRecentLogin,
    );
    final deletionRepository = _FakeDataDeletionRepository();
    final viewModel = ProfileViewModel(
      authRepository: authRepository,
      dataDeletionRepository: deletionRepository,
    );
    addTearDown(viewModel.dispose);

    await viewModel.deleteAccount();

    expect(viewModel.status, ProfileStatus.failure);
    expect(
      viewModel.failureMessage,
      'Por segurança, faça login novamente e depois tente excluir a conta.',
    );
    expect(deletionRepository.deleteAccountDataCalls, 0);
  });

  test('exceção na exclusão remota vira failure sem apagar dados', () async {
    final authRepository = _RecordingAuthRepository(
      signedIn: true,
      throwDeleteAccount: true,
    );
    final deletionRepository = _FakeDataDeletionRepository();
    final viewModel = ProfileViewModel(
      authRepository: authRepository,
      dataDeletionRepository: deletionRepository,
    );
    addTearDown(viewModel.dispose);

    await viewModel.deleteAccount();

    expect(viewModel.status, ProfileStatus.failure);
    expect(deletionRepository.deleteAccountDataCalls, 0);
    expect(authRepository.isSignedIn, isTrue);
  });

  test('resetAction volta ao idle para reabrir o diálogo', () async {
    final viewModel = ProfileViewModel(
      authRepository: _RecordingAuthRepository(signedIn: true),
      dataDeletionRepository: _FakeDataDeletionRepository(),
    );
    addTearDown(viewModel.dispose);

    await viewModel.deleteChildData();
    expect(viewModel.status, ProfileStatus.success);

    viewModel.resetAction();

    expect(viewModel.status, ProfileStatus.idle);
    expect(viewModel.completedAction, isNull);
    expect(viewModel.canSubmit, isTrue);
  });
}

class _RecordingAuthRepository extends AuthRepository {
  _RecordingAuthRepository({
    this._signedIn = false,
    this.signOutFuture,
    this.throwAsync = false,
    this.throwSync = false,
    this.deleteAccountOutcome = DeleteAccountOutcome.deleted,
    this.throwDeleteAccount = false,
  });

  bool _signedIn;
  final Future<void>? signOutFuture;
  bool throwAsync;
  bool throwSync;
  final DeleteAccountOutcome deleteAccountOutcome;
  final bool throwDeleteAccount;
  int signOutCalls = 0;
  int deleteAccountCalls = 0;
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
  Future<SignUpOutcome> signUp({required String email, required String password,
    String? displayName,
  }) =>
      Future<SignUpOutcome>.value(SignUpOutcome.created);

  @override
  Future<AuthOutcome> signInWithGoogle() =>
      Future<AuthOutcome>.value(AuthOutcome.signedIn);

  @override
  Future<bool> sendPasswordResetEmail(String email) => Future<bool>.value(true);

  @override
  Future<DeleteAccountOutcome> deleteAccount() {
    deleteAccountCalls++;
    if (throwDeleteAccount) {
      return Future<DeleteAccountOutcome>.error(
        StateError('detalhe técnico sensível'),
      );
    }
    if (deleteAccountOutcome == DeleteAccountOutcome.deleted) {
      _signedIn = false;
    }
    return Future<DeleteAccountOutcome>.value(deleteAccountOutcome);
  }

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

class _FakeDataDeletionRepository implements DataDeletionRepository {
  _FakeDataDeletionRepository({this.shouldThrow = false});

  bool shouldThrow;
  int deleteChildDataCalls = 0;
  int deleteAccountDataCalls = 0;

  @override
  Future<void> deleteChildData() async {
    deleteChildDataCalls++;
    if (shouldThrow) throw StateError('detalhe técnico');
  }

  @override
  Future<void> deleteAccountData() async {
    deleteAccountDataCalls++;
    if (shouldThrow) throw StateError('detalhe técnico');
  }
}

class _FakeAccountCleanupStore implements AccountCleanupStore {
  bool _pending = false;

  @override
  Future<bool> isPending() async => _pending;

  @override
  Future<void> markPending() async {
    _pending = true;
  }

  @override
  Future<void> clearPending() async {
    _pending = false;
  }
}
