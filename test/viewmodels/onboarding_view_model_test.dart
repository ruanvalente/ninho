import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/viewmodels/onboarding_view_model.dart';

void main() {
  test('Onboarding começa na primeira etapa e avança até a última', () async {
    final repository = FakeOnboardingRepository();
    final viewModel = OnboardingViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.initialize();

    expect(viewModel.currentStep, 0);
    expect(viewModel.status, OnboardingStatus.ready);
    expect(viewModel.isLastStep, isFalse);
    expect(viewModel.exit, OnboardingExit.none);

    await viewModel.continueOnboarding();
    expect(viewModel.currentStep, 1);

    await viewModel.continueOnboarding();
    expect(viewModel.currentStep, 2);
    expect(viewModel.isLastStep, isTrue);
  });

  test('Última etapa persiste a conclusão e sinaliza seleção de perfil', () async {
    final repository = FakeOnboardingRepository();
    final viewModel = OnboardingViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.initialize();
    await viewModel.continueOnboarding();
    await viewModel.continueOnboarding();
    await viewModel.continueOnboarding();

    expect(repository.markCalls, 1);
    expect(viewModel.exit, OnboardingExit.profileSelection);
    expect(viewModel.status, OnboardingStatus.ready);
  });

  test('Conclusão anterior sinaliza saída sem reapresentar etapas', () async {
    final repository = FakeOnboardingRepository(completed: true);
    final viewModel = OnboardingViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.initialize();

    expect(viewModel.exit, OnboardingExit.profileSelection);
    expect(viewModel.currentStep, 0);
    expect(repository.markCalls, 0);
  });

  test('Já tenho uma conta persiste a conclusão e sinaliza login', () async {
    final repository = FakeOnboardingRepository();
    final viewModel = OnboardingViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.initialize();
    await viewModel.skipToLogin();

    expect(repository.markCalls, 1);
    expect(viewModel.exit, OnboardingExit.login);
  });

  test('Falha ao carregar mostra mensagem humana e permite tentar novamente',
      () async {
    final repository = FakeOnboardingRepository(failOnRead: true);
    final viewModel = OnboardingViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.initialize();

    expect(viewModel.status, OnboardingStatus.failure);
    expect(
      viewModel.errorMessage,
      'Não foi possível abrir o onboarding. Tente novamente.',
    );

    repository.failOnRead = false;
    await viewModel.retry();

    expect(viewModel.status, OnboardingStatus.ready);
    expect(viewModel.errorMessage, isNull);
  });

  test('Falha ao salvar mantém a etapa atual e mostra mensagem humana',
      () async {
    final repository = FakeOnboardingRepository(failOnWrite: true);
    final viewModel = OnboardingViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.initialize();
    await viewModel.continueOnboarding();
    await viewModel.continueOnboarding();
    await viewModel.continueOnboarding();

    expect(viewModel.currentStep, 2);
    expect(viewModel.exit, OnboardingExit.none);
    expect(viewModel.status, OnboardingStatus.failure);
    expect(
      viewModel.errorMessage,
      'Não foi possível salvar seu progresso. Tente novamente.',
    );
  });

  test('Tentar novamente repete a conclusão após falha ao salvar', () async {
    final repository = FakeOnboardingRepository(failOnWrite: true);
    final viewModel = OnboardingViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.initialize();
    await viewModel.continueOnboarding();
    await viewModel.continueOnboarding();
    await viewModel.continueOnboarding();

    expect(repository.markCalls, 1);
    expect(viewModel.status, OnboardingStatus.failure);

    repository.failOnWrite = false;
    await viewModel.retry();

    expect(repository.markCalls, 2);
    expect(viewModel.status, OnboardingStatus.ready);
    expect(viewModel.exit, OnboardingExit.profileSelection);
    expect(viewModel.errorMessage, isNull);
  });
}

class FakeOnboardingRepository implements OnboardingRepository {
  FakeOnboardingRepository({
    this.completed = false,
    this.failOnRead = false,
    this.failOnWrite = false,
  });

  bool completed;
  bool failOnRead;
  bool failOnWrite;
  int markCalls = 0;

  @override
  Future<bool> isCompleted() async {
    if (failOnRead) throw StateError('unavailable');
    return completed;
  }

  @override
  Future<void> markCompleted() async {
    markCalls += 1;
    if (failOnWrite) throw StateError('unavailable');
    completed = true;
  }
}
