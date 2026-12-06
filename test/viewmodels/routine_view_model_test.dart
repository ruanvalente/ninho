import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/routine.dart';
import 'package:ninho/models/repositories/routine_repository.dart';
import 'package:ninho/viewmodels/routine_view_model.dart';

void main() {
  test('Carrega a rotina e mostra o progresso do dia', () async {
    final repository = await _makeRepository();
    final viewModel = _makeViewModel(repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, RoutineStatus.success);
    expect(viewModel.snapshot?.routine?.name, 'Manhã tranquila');
    expect(viewModel.progress.summaryLabel, '0 de 2 etapas concluídas');
    expect(viewModel.todayLabel, 'Hoje · Sexta-feira');
  });

  test('Concluir e desmarcar etapa atualizam o progresso', () async {
    final repository = await _makeRepository();
    final viewModel = _makeViewModel(repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    await viewModel.toggleStep('acordar');

    expect(viewModel.progress.completed, 1);
    expect(viewModel.progress.nextStep, 'Escovar os dentes');

    await viewModel.toggleStep('acordar');

    expect(viewModel.progress.completed, 0);
  });

  test('Falha de carregamento tem mensagem humana e permite repetir', () async {
    final repository = _FailingRoutineRepository();
    final viewModel = _makeViewModel(repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, RoutineStatus.failure);
    expect(
      viewModel.errorMessage,
      'Ops, não conseguimos carregar sua rotina. Tente novamente em instantes.',
    );
    expect(viewModel.errorMessage, isNot(contains('Exception')));

    repository.shouldFail = false;
    await viewModel.load();

    expect(viewModel.status, RoutineStatus.success);
    expect(viewModel.errorMessage, isNull);
  });

  test('Falha ao marcar mantém a lista visível e explica sem detalhes', () async {
    final repository = _FailingRoutineRepository()..shouldFail = false;
    await repository.seed();
    final viewModel = _makeViewModel(repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    await viewModel.toggleStep('acordar');

    expect(viewModel.status, RoutineStatus.success);
    expect(
      viewModel.actionErrorMessage,
      'Ops, não conseguimos atualizar esta etapa. Tente novamente em instantes.',
    );
    expect(viewModel.actionErrorMessage, isNot(contains('Exception')));
  });

  test('Carregamento é exposto enquanto o repositório não responde', () async {
    final completer = Completer<RoutineSnapshot>();
    final viewModel = _makeViewModel(_SlowRoutineRepository(completer));
    addTearDown(viewModel.dispose);

    final loading = viewModel.load();
    expect(viewModel.isLoading, isTrue);

    completer.complete(
      RoutineSnapshot(
        routine: null,
        dayProgress: RoutineDayProgress(date: DateTime(2026, 11, 27)),
      ),
    );
    await loading;

    expect(viewModel.isLoading, isFalse);
    expect(viewModel.status, RoutineStatus.success);
  });

  test('Resultado tardio após dispose é ignorado', () async {
    final completer = Completer<RoutineSnapshot>();
    final viewModel = _makeViewModel(_SlowRoutineRepository(completer));

    final loading = viewModel.load();
    viewModel.dispose();
    completer.complete(
      RoutineSnapshot(
        routine: null,
        dayProgress: RoutineDayProgress(date: DateTime(2026, 11, 27)),
      ),
    );
    await loading;

    expect(viewModel.status, RoutineStatus.loading);
  });

  test('Recarregar com rotina não mostra carregamento nem limpa o conteúdo',
      () async {
    final repository = await _makeRepository();
    final viewModel = _makeViewModel(repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();
    expect(viewModel.status, RoutineStatus.success);

    final seen = <RoutineStatus>[];
    viewModel.addListener(() => seen.add(viewModel.status));

    final reload = viewModel.load();
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.status, RoutineStatus.success);
    await reload;

    expect(seen, everyElement(isNot(RoutineStatus.loading)));
    expect(viewModel.status, RoutineStatus.success);
    expect(viewModel.snapshot?.routine?.name, 'Manhã tranquila');
  });

  test('Falha ao recarregar com rotina mantém o conteúdo exibido', () async {
    final repository = _FailingRoutineRepository()..shouldFail = false;
    await repository.seed();
    final viewModel = _makeViewModel(repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();
    expect(viewModel.status, RoutineStatus.success);

    repository.shouldFail = true;
    await viewModel.load();

    expect(viewModel.status, RoutineStatus.success);
    expect(viewModel.snapshot?.routine?.name, 'Manhã tranquila');
    expect(viewModel.errorMessage, isNull);
  });
}

RoutineViewModel _makeViewModel(RoutineRepository repository) =>
    RoutineViewModel(
      repository: repository,
      now: () => DateTime(2026, 11, 27, 9),
    );

Future<InMemoryRoutineRepository> _makeRepository() async {
  final repository = InMemoryRoutineRepository(
    now: () => DateTime(2026, 11, 27, 9),
  );
  await repository.save(
    Routine(
      name: 'Manhã tranquila',
      description: '',
      steps: const <RoutineStep>[
        RoutineStep(id: 'acordar', title: 'Acordar'),
        RoutineStep(id: 'dentes', title: 'Escovar os dentes'),
      ],
    ),
  );
  return repository;
}

class _FailingRoutineRepository extends InMemoryRoutineRepository {
  _FailingRoutineRepository()
      : super(now: () => DateTime(2026, 11, 27, 9));

  bool shouldFail = true;

  Future<void> seed() async {
    await save(
      Routine(
        name: 'Manhã tranquila',
        description: '',
        steps: const <RoutineStep>[
          RoutineStep(id: 'acordar', title: 'Acordar'),
          RoutineStep(id: 'dentes', title: 'Escovar os dentes'),
        ],
      ),
    );
  }

  @override
  Future<RoutineSnapshot> load() async {
    if (shouldFail) throw Exception('.storage');
    return super.load();
  }

  @override
  Future<void> setStepCompleted(String stepId, {required bool completed}) async {
    throw Exception('.storage');
  }
}

class _SlowRoutineRepository extends InMemoryRoutineRepository {
  _SlowRoutineRepository(this.completer)
      : super(now: () => DateTime(2026, 11, 27, 9));

  final Completer<RoutineSnapshot> completer;

  @override
  Future<RoutineSnapshot> load() => completer.future;
}
