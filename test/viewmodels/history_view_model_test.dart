import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/activity_session_repository.dart';
import 'package:ninho/viewmodels/history_view_model.dart';

ActivitySession _session({
  String activityId = 'pares',
  DateTime? finishedAt,
}) {
  final activity = demoActivities.firstWhere(
    (item) => item.id == activityId,
  );
  final end = finishedAt ?? DateTime(2026, 11, 27, 10);
  return ActivitySession(
    activity: activity,
    startedAt: end.subtract(const Duration(minutes: 5)),
    finishedAt: end,
    totalSteps: 3,
    completedSteps: 3,
  );
}

void main() {
  test('Estado inicial é neutro e sem erro', () {
    final viewModel = HistoryViewModel(
      repository: InMemoryActivitySessionRepository(),
    );
    addTearDown(viewModel.dispose);

    expect(viewModel.status, HistoryStatus.idle);
    expect(viewModel.groups, isEmpty);
    expect(viewModel.errorMessage, isNull);
  });

  test('Carrega sessões agrupadas por data, mais recente primeiro', () async {
    final repository = InMemoryActivitySessionRepository();
    await repository.save(_session(finishedAt: DateTime(2026, 11, 25, 10)));
    await repository.save(
      _session(finishedAt: DateTime(2026, 11, 27, 10), activityId: 'objeto'),
    );
    await repository.save(_session(finishedAt: DateTime(2026, 11, 27, 18)));
    final viewModel = HistoryViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, HistoryStatus.ready);
    expect(viewModel.groups.length, 2);
    expect(viewModel.groups.first.label, 'Sexta-feira, 27 de novembro');
    expect(viewModel.groups.first.sessions.length, 2);
    expect(viewModel.groups.last.label, 'Quarta-feira, 25 de novembro');
    expect(viewModel.groups.last.sessions.length, 1);
  });

  test('Sem sessões o estado é vazio', () async {
    final viewModel = HistoryViewModel(
      repository: InMemoryActivitySessionRepository(),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, HistoryStatus.empty);
    expect(viewModel.groups, isEmpty);
  });

  test('Falha gera mensagem humana e retry recarrega', () async {
    final repository = _FailingRepository();
    final viewModel = HistoryViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, HistoryStatus.failure);
    expect(
      viewModel.errorMessage,
      'Ops, não conseguimos carregar seu histórico. Tente novamente em instantes.',
    );
    expect(viewModel.errorMessage, isNot(contains('Exception')));

    repository.shouldFail = false;
    await viewModel.retry();

    expect(viewModel.status, HistoryStatus.empty);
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
