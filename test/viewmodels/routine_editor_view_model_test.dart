import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/models/entities/routine.dart';
import 'package:ninho/models/repositories/data_deletion_repository.dart';
import 'package:ninho/models/repositories/routine_repository.dart';
import 'package:ninho/viewmodels/routine_editor_view_model.dart';

void main() {
  test('Rotina nova começa vazia e valida nome e etapas', () async {
    final repository = InMemoryRoutineRepository();
    final viewModel = RoutineEditorViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.isNew, isTrue);
    expect(viewModel.name, isEmpty);
    expect(viewModel.steps, isEmpty);

    expect(await viewModel.save(), isFalse);

    expect(viewModel.nameError, 'Dê um nome para a rotina.');
    expect(viewModel.stepsError, 'Adicione pelo menos uma etapa.');
    expect((await repository.load()).routine, isNull);
  });

  test('Salvar reflete a rotina no repositório', () async {
    final repository = InMemoryRoutineRepository();
    final viewModel = RoutineEditorViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    viewModel.updateName('  Manhã tranquila  ');
    viewModel.updateDescription(' No seu ritmo ');
    viewModel.addStep();
    viewModel.updateStepTitle(viewModel.steps.single.id, ' Escovar os dentes ');

    expect(await viewModel.save(), isTrue);

    expect(viewModel.status, RoutineEditorStatus.success);
    final saved = (await repository.load()).routine!;
    expect(saved.name, 'Manhã tranquila');
    expect(saved.description, 'No seu ritmo');
    expect(saved.steps.single.title, 'Escovar os dentes');
  });

  test('Etapa sem nome bloqueia o salvamento', () async {
    final repository = InMemoryRoutineRepository();
    final viewModel = RoutineEditorViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    viewModel.updateName('Manhã');
    viewModel.addStep();

    expect(await viewModel.save(), isFalse);
    expect(viewModel.stepsError, 'Dê um nome para cada etapa.');
    expect((await repository.load()).routine, isNull);
  });

  test('Carrega rotina existente para edição', () async {
    final repository = InMemoryRoutineRepository();
    await repository.save(
      Routine(
        name: 'Manhã',
        description: 'Calma',
        steps: const <RoutineStep>[RoutineStep(id: 'a', title: 'Acordar')],
      ),
    );
    final viewModel = RoutineEditorViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.isNew, isFalse);
    expect(viewModel.name, 'Manhã');
    expect(viewModel.description, 'Calma');
    expect(viewModel.steps.single.title, 'Acordar');
  });

  test('Adicionar, remover e reordenar etapas preserva a ordem escolhida',
      () async {
    final repository = InMemoryRoutineRepository();
    final viewModel = RoutineEditorViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    viewModel.updateName('Manhã');
    viewModel.addStep();
    viewModel.addStep();
    final first = viewModel.steps[0].id;
    final second = viewModel.steps[1].id;
    viewModel.updateStepTitle(first, 'Primeira');
    viewModel.updateStepTitle(second, 'Segunda');

    viewModel.moveStep(first, up: false);
    expect(
      viewModel.steps.map((step) => step.title).toList(),
      <String>['Segunda', 'Primeira'],
    );

    viewModel.moveStep(first, up: true);
    expect(
      viewModel.steps.map((step) => step.title).toList(),
      <String>['Primeira', 'Segunda'],
    );

    viewModel.removeStep(first);
    expect(viewModel.steps.map((step) => step.id).toList(), <String>[second]);
  });

  test('Falha ao salvar cai na tela com mensagem humana e permite repetir',
      () async {
    final repository = _FailingRoutineRepository();
    final viewModel = RoutineEditorViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.updateName('Manhã');
    viewModel.addStep();
    viewModel.updateStepTitle(viewModel.steps.single.id, 'Acordar');

    expect(await viewModel.save(), isFalse);

    expect(viewModel.status, RoutineEditorStatus.saveFailure);
    expect(
      viewModel.errorMessage,
      'Ops, não conseguimos salvar a rotina. Tente novamente em instantes.',
    );
    expect(viewModel.errorMessage, isNot(contains('Exception')));

    repository.shouldFail = false;
    expect(await viewModel.save(), isTrue);
    expect(viewModel.errorMessage, isNull);
  });

  test('Falha ao carregar mostra mensagem humana e tenta novamente', () async {
    final repository = _FailingRoutineRepository();
    final viewModel = RoutineEditorViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, RoutineEditorStatus.failure);
    expect(
      viewModel.errorMessage,
      'Ops, não conseguimos carregar a rotina. Tente novamente em instantes.',
    );

    repository.shouldFail = false;
    await viewModel.load();
    expect(viewModel.status, RoutineEditorStatus.idle);
  });

  test('Salvar rascunho de rotina excluída não re-persiste a rotina',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final repository = DefaultRoutineRepository(
      now: () => DateTime(2026, 11, 27, 9),
    );
    await repository.save(_routine());
    final viewModel = RoutineEditorViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();
    expect(viewModel.isNew, isFalse);

    await const DefaultDataDeletionRepository().deleteChildData();

    expect(await viewModel.save(), isFalse);
    expect(viewModel.status, RoutineEditorStatus.saveFailure);
    expect(
      viewModel.errorMessage,
      'Ops, essa rotina não existe mais. Você pode criar uma nova quando quiser.',
    );
    expect((await repository.load()).routine, isNull);
  });

  test('Criar rotina nova após a exclusão salva normalmente', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final repository = DefaultRoutineRepository(
      now: () => DateTime(2026, 11, 27, 9),
    );
    await repository.save(_routine());
    await const DefaultDataDeletionRepository().deleteChildData();

    final viewModel = RoutineEditorViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    expect(viewModel.isNew, isTrue);
    viewModel.updateName('Tarde calma');
    viewModel.addStep();
    viewModel.updateStepTitle(viewModel.steps.single.id, 'Ler');

    expect(await viewModel.save(), isTrue);
    expect(viewModel.status, RoutineEditorStatus.success);
    final saved = (await repository.load()).routine!;
    expect(saved.name, 'Tarde calma');
    expect(saved.steps.single.title, 'Ler');
  });

  test('Editor aberto do zero após a exclusão começa vazio', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final repository = DefaultRoutineRepository(
      now: () => DateTime(2026, 11, 27, 9),
    );
    await repository.save(_routine());
    await const DefaultDataDeletionRepository().deleteChildData();

    final viewModel = RoutineEditorViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    expect(viewModel.isNew, isTrue);
    expect(viewModel.name, isEmpty);
    expect(viewModel.description, isEmpty);
    expect(viewModel.steps, isEmpty);
  });

  test('Falha ao verificar a rotina bloqueia o salvamento sem persistir',
      () async {
    final repository = _FailingVerificationRepository();
    await repository.save(_routine());
    final viewModel = RoutineEditorViewModel(repository: repository);
    addTearDown(viewModel.dispose);
    await viewModel.load();
    expect(viewModel.isNew, isFalse);

    viewModel.updateName('Manhã alterada');
    repository.failLoad = true;

    expect(await viewModel.save(), isFalse);
    expect(viewModel.status, RoutineEditorStatus.saveFailure);
    expect(
      viewModel.errorMessage,
      'Ops, não conseguimos salvar a rotina. Tente novamente em instantes.',
    );

    repository.failLoad = false;
    expect((await repository.load()).routine?.name, 'Manhã');
  });
}

Routine _routine() => Routine(
      name: 'Manhã',
      description: 'Calma',
      steps: const <RoutineStep>[RoutineStep(id: 'a', title: 'Acordar')],
    );

class _FailingVerificationRepository extends InMemoryRoutineRepository {
  _FailingVerificationRepository()
      : super(now: () => DateTime(2026, 11, 27, 9));

  bool failLoad = false;

  @override
  Future<RoutineSnapshot> load() async {
    if (failLoad) throw Exception('.storage');
    return super.load();
  }
}

class _FailingRoutineRepository extends InMemoryRoutineRepository {
  _FailingRoutineRepository()
      : super(now: () => DateTime(2026, 11, 27, 9));

  bool shouldFail = true;

  @override
  Future<RoutineSnapshot> load() async {
    if (shouldFail) throw Exception('.storage');
    return super.load();
  }

  @override
  Future<void> save(Routine routine) async {
    if (shouldFail) throw Exception('.storage');
    await super.save(routine);
  }
}
