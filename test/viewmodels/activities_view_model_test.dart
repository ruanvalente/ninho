import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/viewmodels/activities_view_model.dart';

void main() {
  test('Estado inicial é neutro e sem erro', () {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);

    expect(viewModel.status, ActivitiesStatus.idle);
    expect(viewModel.activities, isEmpty);
    expect(viewModel.query, isEmpty);
    expect(viewModel.selectedCategory, isNull);
    expect(viewModel.hasFilters, isFalse);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.errorMessage, isNull);
  });

  test('Carrega o catálogo e mantém a ordem das atividades', () async {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, ActivitiesStatus.success);
    expect(viewModel.activities, demoActivities);
    expect(viewModel.visibleActivities, hasLength(5));
    expect(viewModel.errorMessage, isNull);
  });

  test('Expõe carregamento enquanto o repositório não responde', () async {
    final completer = Completer<List<Activity>>();
    final viewModel = _makeViewModel(
      repository: _FakeActivityRepository(completer: completer),
    );
    addTearDown(viewModel.dispose);

    final loading = viewModel.load();

    expect(viewModel.status, ActivitiesStatus.loading);
    expect(viewModel.isLoading, isTrue);

    completer.complete(demoActivities);
    await loading;

    expect(viewModel.isLoading, isFalse);
    expect(viewModel.activities, hasLength(5));
  });

  test('Falha gera mensagem humana e sem detalhes técnicos', () async {
    final viewModel = _makeViewModel(
      repository: _FakeActivityRepository(shouldFail: true),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, ActivitiesStatus.failure);
    expect(viewModel.activities, isEmpty);
    expect(
      viewModel.errorMessage,
      'Ops, não conseguimos carregar as atividades. Tente novamente em instantes.',
    );
    expect(viewModel.errorMessage, isNot(contains('Exception')));
  });

  test('Tentar novamente recarrega após falha', () async {
    final repository = _FakeActivityRepository(shouldFail: true);
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();
    expect(viewModel.status, ActivitiesStatus.failure);

    repository.shouldFail = false;
    await viewModel.retry();

    expect(viewModel.status, ActivitiesStatus.success);
    expect(viewModel.visibleActivities, isNotEmpty);
    expect(viewModel.errorMessage, isNull);
  });

  test('Busca filtra por nome e categoria sem diferenciar maiúsculas', () async {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();

    viewModel.setQuery('MEMÓRIA');

    expect(viewModel.hasFilters, isTrue);
    expect(
      viewModel.visibleActivities.map((activity) => activity.id).toList(),
      <String>['pares'],
    );

    viewModel.setQuery('encontre');

    expect(viewModel.visibleActivities, hasLength(2));
  });

  test('Filtro por categoria pode ser combinado com a busca', () async {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();

    viewModel.setCategory(ActivityCategory.attention);
    expect(viewModel.visibleActivities, hasLength(2));

    viewModel.setQuery('objeto');
    expect(
      viewModel.visibleActivities.map((activity) => activity.id).toList(),
      <String>['objeto'],
    );

    viewModel.setQuery('nada por aqui');
    expect(viewModel.visibleActivities, isEmpty);
  });

  test('Limpar filtros restabelece todo o catálogo', () async {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();

    viewModel.setQuery('pares');
    viewModel.setCategory(ActivityCategory.emotions);
    viewModel.clearFilters();

    expect(viewModel.query, isEmpty);
    expect(viewModel.selectedCategory, isNull);
    expect(viewModel.hasFilters, isFalse);
    expect(viewModel.visibleActivities, hasLength(5));
  });

  test('Resultado recebido após dispose é ignorado', () async {
    final completer = Completer<List<Activity>>();
    final viewModel = _makeViewModel(
      repository: _FakeActivityRepository(completer: completer),
    );

    final loading = viewModel.load();
    viewModel.dispose();
    completer.complete(demoActivities);
    await loading;

    expect(viewModel.status, ActivitiesStatus.loading);
    expect(viewModel.activities, isEmpty);
  });
}

ActivitiesViewModel _makeViewModel({ActivityRepository? repository}) {
  return ActivitiesViewModel(
    repository: repository ?? const InMemoryActivityRepository(),
  );
}

class _FakeActivityRepository implements ActivityRepository {
  _FakeActivityRepository({this.shouldFail = false, this.completer});

  bool shouldFail;
  final Completer<List<Activity>>? completer;

  @override
  Future<List<Activity>> getActivities() async {
    if (shouldFail) throw Exception('.storage');
    if (completer != null) return completer!.future;
    return demoActivities;
  }

  @override
  Future<Activity?> getActivityById(String id) async => null;
}
