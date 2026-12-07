import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/consent_record.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/consent_repository.dart';
import 'package:ninho/viewmodels/sign_up_view_model.dart';

void main() {
  test('Estado inicial está limpo e não permite envio', () {
    final viewModel = _makeViewModel();

    expect(viewModel.status, SignUpStatus.idle);
    expect(viewModel.canSubmit, isFalse);
    expect(viewModel.nameError, isNull);
    expect(viewModel.emailError, isNull);
    expect(viewModel.passwordError, isNull);
    expect(viewModel.confirmPasswordError, isNull);
    expect(viewModel.termsError, isNull);
    expect(viewModel.acceptedTerms, isFalse);
    expect(viewModel.obscurePassword, isTrue);
    expect(viewModel.obscureConfirmPassword, isTrue);
  });

  test('Valida todos os campos com mensagens humanas antes de chamar o repositório',
      () async {
    final repository = _FakeSignUpRepository();
    final viewModel = _makeViewModel(repository: repository);

    await viewModel.signUp();

    expect(repository.calls, 0);
    expect(viewModel.status, SignUpStatus.failure);
    expect(viewModel.nameError, 'Informe seu nome.');
    expect(viewModel.emailError, 'Informe um e-mail válido.');
    expect(viewModel.passwordError, 'Crie uma senha.');
    expect(viewModel.confirmPasswordError, 'Confirme sua senha.');
    expect(
      viewModel.termsError,
      'Confirme que leu e concorda com os termos e a política de privacidade.',
    );
  });

  test('Valida e-mail, tamanho da senha e confirmação', () async {
    final viewModel = _makeViewModel();
    _fill(viewModel, email: 'sem-arroba', password: 'curta', confirmation: 'outra');

    await viewModel.signUp();

    expect(viewModel.emailError, 'Informe um e-mail válido.');
    expect(
      viewModel.passwordError,
      'Use uma senha com pelo menos 8 caracteres.',
    );
    expect(viewModel.confirmPasswordError, 'As senhas não coincidem.');
  });

  test('Digitar após uma falha limpa os erros de validação', () async {
    final viewModel = _makeViewModel();

    await viewModel.signUp();
    expect(viewModel.termsError, isNotNull);

    viewModel.nameController.text = 'Ana';

    expect(viewModel.status, SignUpStatus.idle);
    expect(viewModel.nameError, isNull);
    expect(viewModel.termsError, isNull);
  });

  test('Cadastro válido normaliza o e-mail e sinaliza sucesso', () async {
    final repository = _FakeSignUpRepository();
    final viewModel = _makeViewModel(repository: repository);
    _fill(viewModel, email: ' Ana@Example.com ', password: 'senhaSegura123');
    viewModel.setTermsAccepted(true);

    expect(viewModel.canSubmit, isTrue);
    await viewModel.signUp();

    expect(repository.calls, 1);
    expect(repository.email, 'Ana@Example.com');
    expect(repository.displayName, 'Ana');
    expect(viewModel.status, SignUpStatus.success);
    expect(viewModel.isSuccess, isTrue);
    expect(viewModel.canSubmit, isFalse);
    expect(viewModel.errorMessage, isNull);

    await viewModel.signUp();
    expect(repository.calls, 1);
    expect(viewModel.status, SignUpStatus.success);
  });

  test('Rejeita e-mails com domínio ou espaços malformados', () async {
    for (final email in <String>['a@.com', 'a@b..c', 'a b@c.com']) {
      final viewModel = _makeViewModel();
      _fill(viewModel, email: email);

      await viewModel.signUp();

      expect(viewModel.emailError, 'Informe um e-mail válido.');
    }
  });

  test('E-mail já usado e falha de repositório viram mensagens humanas',
      () async {
    for (final entry in <MapEntry<SignUpOutcome, String>>[
      MapEntry(
        SignUpOutcome.emailAlreadyInUse,
        'Já existe uma conta com este e-mail.',
      ),
      MapEntry(
        SignUpOutcome.unavailable,
        'Agora não foi possível criar sua conta. Tente novamente em instantes.',
      ),
    ]) {
      final repository = _FakeSignUpRepository(outcome: entry.key);
      final viewModel = _makeViewModel(repository: repository);
      _fill(viewModel);
      viewModel.setTermsAccepted(true);

      await viewModel.signUp();

      expect(viewModel.status, SignUpStatus.failure);
      expect(viewModel.errorMessage, entry.value);
      if (entry.key == SignUpOutcome.emailAlreadyInUse) {
        expect(viewModel.emailError, entry.value);
      }
      expect(repository.calls, 1);
    }
  });

  test('Exceção do repositório não vaza detalhe técnico', () async {
    final viewModel = _makeViewModel(
      repository: _FakeSignUpRepository(shouldThrow: true),
    );
    _fill(viewModel);
    viewModel.setTermsAccepted(true);

    await viewModel.signUp();

    expect(
      viewModel.errorMessage,
      'Agora não foi possível criar sua conta. Tente novamente em instantes.',
    );
  });

  test('Loading desabilita o envio e não duplica a ação', () async {
    final completer = Completer<SignUpOutcome>();
    final repository = _FakeSignUpRepository(completer: completer);
    final viewModel = _makeViewModel(repository: repository);
    _fill(viewModel);
    viewModel.setTermsAccepted(true);

    final first = viewModel.signUp();
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.isLoading, isTrue);
    expect(viewModel.canSubmit, isFalse);

    await viewModel.signUp();
    expect(repository.calls, 1);

    completer.complete(SignUpOutcome.created);
    await first;
    expect(viewModel.isSuccess, isTrue);
  });

  test('Alterna visibilidade das senhas e do consentimento', () {
    final viewModel = _makeViewModel();

    viewModel.togglePasswordVisibility();
    viewModel.toggleConfirmPasswordVisibility();
    viewModel.setTermsAccepted(true);

    expect(viewModel.obscurePassword, isFalse);
    expect(viewModel.obscureConfirmPassword, isFalse);
    expect(viewModel.acceptedTerms, isTrue);

    viewModel.setTermsAccepted(false);
    expect(viewModel.acceptedTerms, isFalse);
  });

  test('Cadastro válido registra o consentimento com versão e data',
      () async {
    final repository = _FakeSignUpRepository();
    final consentRepository = _FakeConsentRepository();
    final acceptedAt = DateTime.utc(2026, 12, 4, 10, 30);
    final viewModel = _makeViewModel(
      repository: repository,
      consentRepository: consentRepository,
      now: () => acceptedAt,
    );
    _fill(viewModel, email: ' Ana@Example.com ', password: 'senhaSegura123');
    viewModel.setTermsAccepted(true);

    await viewModel.signUp();

    expect(viewModel.status, SignUpStatus.success);
    expect(consentRepository.records, hasLength(1));
    expect(consentRepository.records.single.termsVersion, '1.0');
    expect(consentRepository.records.single.privacyVersion, '1.0');
    expect(consentRepository.records.single.acceptedAt, acceptedAt);
  });

  test('Cadastro com falha não registra consentimento', () async {
    final consentRepository = _FakeConsentRepository();
    final viewModel = _makeViewModel(
      repository: _FakeSignUpRepository(
        outcome: SignUpOutcome.emailAlreadyInUse,
      ),
      consentRepository: consentRepository,
    );
    _fill(viewModel);
    viewModel.setTermsAccepted(true);

    await viewModel.signUp();

    expect(viewModel.status, SignUpStatus.failure);
    expect(consentRepository.records, isEmpty);
  });

  test('Falha no registro do consentimento não desfaz o cadastro',
      () async {
    final viewModel = _makeViewModel(
      consentRepository: _FakeConsentRepository(shouldThrow: true),
    );
    _fill(viewModel);
    viewModel.setTermsAccepted(true);

    await viewModel.signUp();

    expect(viewModel.status, SignUpStatus.success);
    expect(viewModel.errorMessage, isNull);
  });

  test('Dispose libera os controladores e listeners', () {
    final viewModel = _makeViewModel(disposeInTearDown: false);

    viewModel.dispose();

    expect(() => viewModel.nameController.text = 'Ana', throwsA(anything));
  });
}

SignUpViewModel _makeViewModel({
  AuthRepository? repository,
  ConsentRepository? consentRepository,
  DateTime Function()? now,
  bool disposeInTearDown = true,
}) {
  final viewModel = SignUpViewModel(
    authRepository: repository ?? _FakeSignUpRepository(),
    consentRepository: consentRepository ?? _FakeConsentRepository(),
    now: now,
  );
  if (disposeInTearDown) addTearDown(viewModel.dispose);
  return viewModel;
}

void _fill(
  SignUpViewModel viewModel, {
  String name = 'Ana',
  String email = 'ana@example.com',
  String password = 'senhaSegura123',
  String confirmation = 'senhaSegura123',
}) {
  viewModel.nameController.text = name;
  viewModel.emailController.text = email;
  viewModel.passwordController.text = password;
  viewModel.confirmPasswordController.text = confirmation;
}

class _FakeSignUpRepository extends AuthRepository {
  _FakeSignUpRepository({
    this.outcome = SignUpOutcome.created,
    this.completer,
    this.shouldThrow = false,
  });

  final SignUpOutcome outcome;
  final Completer<SignUpOutcome>? completer;
  final bool shouldThrow;
  int calls = 0;
  String? email;
  String? displayName;

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async {
    return AuthOutcome.signedIn;
  }

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    calls += 1;
    this.email = email;
    this.displayName = displayName;
    if (shouldThrow) throw StateError('detalhe técnico');
    return completer?.future ?? outcome;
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

class _FakeConsentRepository implements ConsentRepository {
  _FakeConsentRepository({this.shouldThrow = false});

  final bool shouldThrow;
  final List<ConsentRecord> records = <ConsentRecord>[];
  ConsentRecord? _stored;

  @override
  Future<ConsentRecord?> getConsent() async => _stored;

  @override
  Future<void> recordConsent(ConsentRecord consent) async {
    if (shouldThrow) throw StateError('detalhe técnico');
    _stored = consent;
    records.add(consent);
  }

  @override
  Future<void> clearConsent() async {
    _stored = null;
  }
}
