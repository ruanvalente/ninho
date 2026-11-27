import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/routine.dart';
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
