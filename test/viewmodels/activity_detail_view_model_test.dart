import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/routine.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/routine_repository.dart';
import 'package:ninho/viewmodels/activity_detail_view_model.dart';

void main() {
  test('Estado inicial é neutro e sem erro', () {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);

    expect(viewModel.status, ActivityDetailStatus.idle);
    expect(viewModel.activity, isNull);
    expect(viewModel.errorMessage, isNull);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.isInRoutine, isFalse);
    expect(viewModel.routineStatus, RoutineAdditionStatus.idle);
  });

  test('Carrega os detalhes e reconhece atividade já na rotina', () async {
    final routine = _FakeRoutineRepository(isContained: true);
    final viewModel = _makeViewModel(routineRepository: routine);
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, ActivityDetailStatus.success);
    expect(viewModel.activity?.id, 'pares');
    expect(viewModel.isInRoutine, isTrue);
    expect(viewModel.routineStatus, RoutineAdditionStatus.saved);
    expect(routine.added, isEmpty);
  });

  test('Id desconhecido gera estado de não encontrado', () async {
    final viewModel = _makeViewModel(
      activityRepository: _FakeActivityRepository(returnNull: true),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, ActivityDetailStatus.notFound);
    expect(viewModel.activity, isNull);
    expect(viewModel.errorMessage, isNull);
  });

  test('Falha gera mensagem humana e sem detalhe técnico', () async {
    final viewModel = _makeViewModel(
      activityRepository: _FakeActivityRepository(shouldFail: true),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, ActivityDetailStatus.failure);
    expect(viewModel.activity, isNull);
    expect(
      viewModel.errorMessage,
      'Ops, não conseguimos carregar os detalhes. Tente novamente em instantes.',
    );
    expect(viewModel.errorMessage, isNot(contains('Exception')));
  });

  test('Tentar novamente recarrega os detalhes após falha', () async {
    final repository = _FakeActivityRepository(shouldFail: true);
    final viewModel = _makeViewModel(activityRepository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();
    expect(viewModel.status, ActivityDetailStatus.failure);

    repository.shouldFail = false;
    await viewModel.load();

    expect(viewModel.status, ActivityDetailStatus.success);
    expect(viewModel.errorMessage, isNull);
  });

  test('Adicionar à rotina confirma e evita duplicata', () async {
    final routine = _FakeRoutineRepository();
    final viewModel = _makeViewModel(routineRepository: routine);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    await viewModel.addToRoutine();
    await viewModel.addToRoutine();

    expect(routine.added, <String>['pares']);
    expect(viewModel.isInRoutine, isTrue);
    expect(viewModel.routineStatus, RoutineAdditionStatus.saved);
    expect(viewModel.routineErrorMessage, isNull);
  });

  test('Falha ao adicionar mantém mensagem humana e permite repetir', () async {
    final routine = _FakeRoutineRepository(shouldFail: true);
    final viewModel = _makeViewModel(routineRepository: routine);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    await viewModel.addToRoutine();
    expect(viewModel.routineStatus, RoutineAdditionStatus.failure);
    expect(
      viewModel.routineErrorMessage,
      'Ops, não conseguimos adicionar à rotina. Tente novamente em instantes.',
    );

    routine.shouldFail = false;
    await viewModel.addToRoutine();

    expect(routine.added, <String>['pares']);
    expect(viewModel.routineStatus, RoutineAdditionStatus.saved);
    expect(viewModel.routineErrorMessage, isNull);
  });

  test('Carregamento é exposto enquanto o repositório não responde', () async {
    final completer = Completer<Activity?>();
    final viewModel = _makeViewModel(
      activityRepository: _FakeActivityRepository(completer: completer),
    );
    addTearDown(viewModel.dispose);

    final loading = viewModel.load();
    expect(viewModel.isLoading, isTrue);

    completer.complete(demoActivities.first);
    await loading;

    expect(viewModel.isLoading, isFalse);
    expect(viewModel.status, ActivityDetailStatus.success);
  });

  test('Falha ao consultar a rotina não impede a exibição dos detalhes', () async {
    final viewModel = _makeViewModel(
      routineRepository: _FakeRoutineRepository(shouldFail: true),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, ActivityDetailStatus.success);
    expect(viewModel.activity?.id, 'pares');
    expect(viewModel.isInRoutine, isFalse);
    expect(viewModel.routineStatus, RoutineAdditionStatus.idle);
    expect(viewModel.errorMessage, isNull);
  });

  test('Resultado tardio após dispose é ignorado', () async {
    final activityCompleter = Completer<Activity?>();
    final containsCompleter = Completer<bool>();
    final viewModel = _makeViewModel(
      activityRepository: _FakeActivityRepository(completer: activityCompleter),
      routineRepository: _FakeRoutineRepository(
        containsCompleter: containsCompleter,
      ),
    );

    final loading = viewModel.load();
    activityCompleter.complete(demoActivities.first);
    await Future<void>.delayed(Duration.zero);
    viewModel.dispose();
    containsCompleter.complete(true);
    await loading;

    expect(viewModel.isInRoutine, isFalse);
    expect(viewModel.routineStatus, RoutineAdditionStatus.idle);
  });

  test('Resultado de adição após dispose é ignorado', () async {
    final routine = _FakeRoutineRepository(completer: Completer<void>());
    final viewModel = _makeViewModel(routineRepository: routine);
    await viewModel.load();

    final adding = viewModel.addToRoutine();
    viewModel.dispose();
    routine.completer!.complete();

    await adding;
    expect(viewModel.isInRoutine, isFalse);
    expect(viewModel.routineStatus, RoutineAdditionStatus.saving);
  });
}

ActivityDetailViewModel _makeViewModel({
  ActivityRepository? activityRepository,
  RoutineRepository? routineRepository,
}) {
  return ActivityDetailViewModel(
    activityRepository: activityRepository ?? _FakeActivityRepository(),
    routineRepository: routineRepository ?? _FakeRoutineRepository(),
    activityId: 'pares',
  );
}

class _FakeActivityRepository implements ActivityRepository {
  _FakeActivityRepository({
    Activity? activity,
    this.returnNull = false,
    this.shouldFail = false,
    this.completer,
  }) : activity = activity ?? demoActivities.first;

  Activity? activity;
  bool returnNull;
  bool shouldFail;
  final Completer<Activity?>? completer;

  @override
  Future<List<Activity>> getActivities() async => demoActivities;

  @override
  Future<Activity?> getActivityById(String id) async {
    if (shouldFail) throw Exception('.storage');
    if (completer != null) return completer!.future;
    if (returnNull) return null;
    return activity;
  }
}

class _FakeRoutineRepository implements RoutineRepository {
  _FakeRoutineRepository({
    this.isContained = false,
    this.shouldFail = false,
    this.completer,
    this.containsCompleter,
  });

  bool isContained;
  bool shouldFail;
  Completer<void>? completer;
  Completer<bool>? containsCompleter;
  final List<String> added = <String>[];

  @override
  Future<RoutineSnapshot> load() async => RoutineSnapshot(
        routine: isContained
            ? Routine(
                name: 'Minha rotina',
                description: '',
                steps: <RoutineStep>[
                  RoutineStep(id: 'pares', title: 'Encontre os Pares'),
                ],
              )
            : null,
        dayProgress: RoutineDayProgress(date: DateTime(2026, 11, 27)),
      );

  @override
  Future<void> save(Routine routine) async {}

  @override
  Future<void> setStepCompleted(String stepId, {required bool completed}) async {}

  @override
  Future<bool> contains(String activityId) async {
    if (containsCompleter != null) return containsCompleter!.future;
    if (shouldFail) throw Exception('.storage');
    return isContained;
  }

  @override
  Future<void> addActivity(String activityId, {String? title}) async {
    if (completer != null) return completer!.future;
    if (shouldFail) throw Exception('.storage');
    added.add(activityId);
  }
}
