import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/activity_session_repository.dart';
import 'package:ninho/viewmodels/progress_view_model.dart';

ActivitySession _session({
  String activityId = 'pares',
  DateTime? finishedAt,
  int minutes = 5,
}) {
  final activity = demoActivities.firstWhere(
    (item) => item.id == activityId,
  );
  final end = finishedAt ?? DateTime(2026, 11, 27, 10);
  return ActivitySession(
    activity: activity,
    startedAt: end.subtract(Duration(minutes: minutes)),
    finishedAt: end,
    totalSteps: 3,
    completedSteps: 3,
  );
}

Future<InMemoryActivitySessionRepository> _seededRepository() async {
  final repository = InMemoryActivitySessionRepository();
  // Semana atual (segunda 23/11 a sexta 27/11): duas sessões no mesmo dia.
  await repository.save(_session(finishedAt: DateTime(2026, 11, 27, 10)));
  await repository.save(
    _session(finishedAt: DateTime(2026, 11, 27, 18), activityId: 'objeto'),
  );
  await repository.save(_session(finishedAt: DateTime(2026, 11, 24, 10)));
  // Semana anterior: fora do recorte "Esta semana".
  await repository.save(_session(finishedAt: DateTime(2026, 11, 20, 10)));
  return repository;
}

void main() {
  test('Estado inicial é neutro, sem erro e no filtro desta semana', () {
    final viewModel = ProgressViewModel(
      repository: InMemoryActivitySessionRepository(),
    );
    addTearDown(viewModel.dispose);

    expect(viewModel.status, ProgressStatus.idle);
    expect(viewModel.period, ProgressPeriod.thisWeek);
    expect(viewModel.sessions, isEmpty);
    expect(viewModel.errorMessage, isNull);
  });

  test('Métricas da semana contam dias distintos, não sessões', () async {
    final viewModel = ProgressViewModel(
      repository: await _seededRepository(),
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, ProgressStatus.ready);
    expect(viewModel.completedCount, 3);
    expect(viewModel.totalTime, const Duration(minutes: 15));
    expect(viewModel.totalTimeLabel, '15 min');
    // Duas sessões no mesmo dia contam como um único dia ativo.
    expect(viewModel.activeDays, 2);
    expect(
      viewModel.activeDaysSummaryLabel,
      '2 de 7 dias com atividades esta semana',
    );
    expect(viewModel.mostPracticedCategory, ActivityCategory.memory);
    expect(
      viewModel.sessionsByCategory
          .map((entry) => '${entry.key.label}:${entry.value}')
          .toList(),
      <String>['Memória:2', 'Atenção:1'],
    );
    expect(viewModel.recentSessions.length, 3);
  });

  test('Filtro Tudo inclui sessões de semanas anteriores', () async {
    final viewModel = ProgressViewModel(
      repository: await _seededRepository(),
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();

    await viewModel.setPeriod(ProgressPeriod.all);

    expect(viewModel.period, ProgressPeriod.all);
    expect(viewModel.completedCount, 4);
    expect(viewModel.activeDays, 3);
    expect(
      viewModel.activeDaysSummaryLabel,
      '3 dias com atividades no total',
    );
  });

  test('Troca de período com falha mantém período e dados coerentes', () async {
    final repository = _ToggleableRepository(await _seededRepository());
    final viewModel = ProgressViewModel(
      repository: repository,
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();

    repository.shouldFail = true;
    await viewModel.setPeriod(ProgressPeriod.all);

    expect(viewModel.period, ProgressPeriod.thisWeek);
    expect(viewModel.completedCount, 3);
    expect(viewModel.activeDays, 2);
    expect(
      viewModel.activeDaysSummaryLabel,
      '2 de 7 dias com atividades esta semana',
    );
    expect(viewModel.status, ProgressStatus.ready);
    expect(viewModel.errorMessage, isNull);

    repository.shouldFail = false;
    await viewModel.setPeriod(ProgressPeriod.all);

    expect(viewModel.period, ProgressPeriod.all);
    expect(viewModel.completedCount, 4);
  });

  test('Troca de Tudo para a semana com falha mantém o período Tudo', () async {
    final repository = _ToggleableRepository(await _seededRepository());
    final viewModel = ProgressViewModel(
      repository: repository,
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();
    await viewModel.setPeriod(ProgressPeriod.all);

    repository.shouldFail = true;
    await viewModel.setPeriod(ProgressPeriod.thisWeek);

    expect(viewModel.period, ProgressPeriod.all);
    expect(viewModel.completedCount, 4);
    expect(viewModel.activeDays, 3);
    expect(
      viewModel.activeDaysSummaryLabel,
      '3 dias com atividades no total',
    );
    expect(viewModel.status, ProgressStatus.ready);
    expect(viewModel.errorMessage, isNull);
  });

  test('Load com falha e conteúdo exibido não muda nada', () async {
    final repository = _ToggleableRepository(await _seededRepository());
    final viewModel = ProgressViewModel(
      repository: repository,
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();

    repository.shouldFail = true;
    await viewModel.load();

    expect(viewModel.period, ProgressPeriod.thisWeek);
    expect(viewModel.completedCount, 3);
    expect(viewModel.activeDays, 2);
    expect(
      viewModel.activeDaysSummaryLabel,
      '2 de 7 dias com atividades esta semana',
    );
    expect(viewModel.status, ProgressStatus.ready);
    expect(viewModel.errorMessage, isNull);
  });

  test('Trocar para o período atual não dispara load', () async {
    final repository = _ToggleableRepository(await _seededRepository());
    final viewModel = ProgressViewModel(
      repository: repository,
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();
    expect(repository.loadCalls, 1);

    await viewModel.setPeriod(ProgressPeriod.thisWeek);

    expect(repository.loadCalls, 1);
    expect(viewModel.period, ProgressPeriod.thisWeek);
    expect(viewModel.completedCount, 3);
    expect(viewModel.status, ProgressStatus.ready);
  });

  test('Falha sem conteúdo na troca e retry retenta o período pedido', () async {
    final repository = _FailingRepository();
    final viewModel = ProgressViewModel(
      repository: repository,
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(viewModel.dispose);

    await viewModel.setPeriod(ProgressPeriod.all);

    expect(viewModel.status, ProgressStatus.failure);
    expect(
      viewModel.errorMessage,
      'Ops, não conseguimos carregar seu progresso. Tente novamente em instantes.',
    );
    expect(viewModel.period, ProgressPeriod.thisWeek);

    repository.shouldFail = false;
    await viewModel.retry();

    expect(viewModel.period, ProgressPeriod.all);
    expect(viewModel.status, ProgressStatus.empty);
    expect(viewModel.errorMessage, isNull);
  });

  test('Troca rápida de período: só o último pedido vence', () async {
    final repository = _GatedRepository(await _seededRepository());
    final viewModel = ProgressViewModel(
      repository: repository,
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(viewModel.dispose);
    final firstLoad = viewModel.load();
    repository.gates[0].complete();
    await firstLoad;

    final toAll = viewModel.setPeriod(ProgressPeriod.all);
    final toWeek = viewModel.setPeriod(ProgressPeriod.thisWeek);
    repository.gates[1].complete();
    repository.gates[2].complete();
    await toAll;
    await toWeek;

    expect(viewModel.period, ProgressPeriod.thisWeek);
    expect(viewModel.completedCount, 3);
    expect(viewModel.activeDays, 2);
    expect(
      viewModel.activeDaysSummaryLabel,
      '2 de 7 dias com atividades esta semana',
    );
    expect(viewModel.status, ProgressStatus.ready);
  });

  test('Troca rápida de período: ordem inversa de resolução também vence o último pedido', () async {
    final repository = _GatedRepository(await _seededRepository());
    final viewModel = ProgressViewModel(
      repository: repository,
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(viewModel.dispose);
    final firstLoad = viewModel.load();
    repository.gates[0].complete();
    await firstLoad;

    final toAll = viewModel.setPeriod(ProgressPeriod.all);
    final toWeek = viewModel.setPeriod(ProgressPeriod.thisWeek);
    repository.gates[2].complete();
    repository.gates[1].complete();
    await toAll;
    await toWeek;

    expect(viewModel.period, ProgressPeriod.thisWeek);
    expect(viewModel.completedCount, 3);
    expect(viewModel.status, ProgressStatus.ready);
  });

  test('Load concorrente durante a troca mantém período e dados coerentes', () async {
    final repository = _GatedRepository(await _seededRepository());
    final viewModel = ProgressViewModel(
      repository: repository,
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(viewModel.dispose);
    final firstLoad = viewModel.load();
    repository.gates[0].complete();
    await firstLoad;

    final toAll = viewModel.setPeriod(ProgressPeriod.all);
    final concurrent = viewModel.load();
    expect(repository.loadCalls, 3);
    repository.gates[1].complete();
    repository.gates[2].complete();
    await toAll;
    await concurrent;

    expect(viewModel.period, ProgressPeriod.all);
    expect(viewModel.completedCount, 4);
    expect(viewModel.activeDays, 3);
    expect(
      viewModel.activeDaysSummaryLabel,
      '3 dias com atividades no total',
    );
    expect(viewModel.status, ProgressStatus.ready);
  });

  test('Sem sessões o estado é vazio', () async {
    final viewModel = ProgressViewModel(
      repository: InMemoryActivitySessionRepository(),
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, ProgressStatus.empty);
    expect(viewModel.completedCount, 0);
    expect(viewModel.activeDays, 0);
  });

  test('Falha gera mensagem humana e retry recarrega', () async {
    final repository = _FailingRepository();
    final viewModel = ProgressViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, ProgressStatus.failure);
    expect(
      viewModel.errorMessage,
      'Ops, não conseguimos carregar seu progresso. Tente novamente em instantes.',
    );
    expect(viewModel.errorMessage, isNot(contains('Exception')));

    repository.shouldFail = false;
    await viewModel.retry();

    expect(viewModel.status, ProgressStatus.empty);
    expect(viewModel.errorMessage, isNull);
  });
}

class _FailingRepository implements ActivitySessionRepository {
  bool shouldFail = true;

  @override
  Future<List<ActivitySession>> load() async {
    if (shouldFail) throw StateError('falha de leitura');
    return <ActivitySession>[];
  }

  @override
  Future<void> save(ActivitySession session) async {}

  @override
  Future<void> clear() async {}
}

class _ToggleableRepository implements ActivitySessionRepository {
  _ToggleableRepository(this._inner);

  final ActivitySessionRepository _inner;
  bool shouldFail = false;
  int loadCalls = 0;

  @override
  Future<List<ActivitySession>> load() async {
    loadCalls++;
    if (shouldFail) throw StateError('falha de leitura');
    return _inner.load();
  }

  @override
  Future<void> save(ActivitySession session) => _inner.save(session);

  @override
  Future<void> clear() => _inner.clear();
}

class _GatedRepository implements ActivitySessionRepository {
  _GatedRepository(this._inner);

  final ActivitySessionRepository _inner;
  final List<Completer<void>> gates = <Completer<void>>[];
  int loadCalls = 0;

  @override
  Future<List<ActivitySession>> load() async {
    loadCalls++;
    final gate = Completer<void>();
    gates.add(gate);
    await gate.future;
    return _inner.load();
  }

  @override
  Future<void> save(ActivitySession session) => _inner.save(session);

  @override
  Future<void> clear() => _inner.clear();
}
