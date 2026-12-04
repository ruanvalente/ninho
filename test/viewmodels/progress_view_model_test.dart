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
