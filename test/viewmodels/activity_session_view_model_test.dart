import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/activity_session_repository.dart';
import 'package:ninho/viewmodels/activity_session_view_model.dart';

void main() {
  test('Estado inicial é neutro e sem erro', () {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);

    expect(viewModel.status, ActivitySessionStatus.idle);
    expect(viewModel.activity, isNull);
    expect(viewModel.session, isNull);
    expect(viewModel.errorMessage, isNull);
    expect(viewModel.progress, 0);
    expect(viewModel.elapsed, Duration.zero);
  });

  test('Carrega a atividade na primeira etapa com tempo zerado', () async {
    final viewModel = _makeViewModel(now: () => DateTime.utc(2026, 1, 1, 10));
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, ActivitySessionStatus.ready);
    expect(viewModel.activity?.id, 'pares');
    expect(viewModel.currentInstruction, 'Observe as figuras com calma.');
    expect(viewModel.completedSteps, 0);
    expect(viewModel.totalSteps, 3);
    expect(viewModel.progress, 0);
    expect(viewModel.isLastStep, isFalse);
    expect(viewModel.elapsed, Duration.zero);
  });

  test('Id desconhecido gera estado de não encontrado', () async {
    final viewModel = _makeViewModel(
      activityRepository: _FakeActivityRepository(returnNull: true),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, ActivitySessionStatus.notFound);
    expect(viewModel.activity, isNull);
    expect(viewModel.errorMessage, isNull);
  });

  test('Atividade sem instruções gera estado de não encontrado', () async {
    const activity = Activity(
      id: 'sem-etapas',
      title: 'Sem etapas',
      description: 'Atividade sem etapas cadastradas.',
      category: ActivityCategory.attention,
      difficulty: ActivityDifficulty.calm,
      estimatedMinutes: 1,
      objective: 'Observar com calma.',
      instructions: <String>[],
    );
    final viewModel = _makeViewModel(
      activityRepository: _FakeActivityRepository(activity: activity),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, ActivitySessionStatus.notFound);
    expect(viewModel.activity, isNull);
  });

  test('Falha gera mensagem humana e sem detalhe técnico', () async {
    final viewModel = _makeViewModel(
      activityRepository: _FakeActivityRepository(shouldFail: true),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, ActivitySessionStatus.failure);
    expect(viewModel.errorMessage,
        'Ops, não conseguimos preparar a atividade. Tente novamente em instantes.');
    expect(viewModel.errorMessage, isNot(contains('Exception')));
  });

  test('Tentar novamente recarrega a atividade após falha', () async {
    final repository = _FakeActivityRepository(shouldFail: true);
    final viewModel = _makeViewModel(activityRepository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();
    expect(viewModel.status, ActivitySessionStatus.failure);

    repository.shouldFail = false;
    await viewModel.load();

    expect(viewModel.status, ActivitySessionStatus.ready);
    expect(viewModel.errorMessage, isNull);
  });

  test('Avançar etapas conclui a sessão sem linguagem clínica', () async {
    var now = DateTime.utc(2026, 1, 1, 10);
    final viewModel = _makeViewModel(now: () => now);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    viewModel.advanceStep();
    expect(viewModel.completedSteps, 1);
    expect(viewModel.currentInstruction,
        'Vire duas cartas e compare o que aparece.');
    expect(viewModel.progress, closeTo(1 / 3, 0.0001));

    viewModel.advanceStep();
    expect(viewModel.isLastStep, isTrue);
    expect(viewModel.currentInstruction,
        'Encontre os pares no seu próprio ritmo.');

    now = now.add(const Duration(seconds: 1));
    viewModel.advanceStep();

    expect(viewModel.status, ActivitySessionStatus.completed);
    expect(viewModel.session, isNotNull);
    expect(viewModel.session!.activity.id, 'pares');
    expect(viewModel.session!.totalSteps, 3);
    expect(viewModel.session!.completedSteps, 3);
    expect(viewModel.session!.isFinished, isTrue);
    expect(viewModel.session!.elapsed, const Duration(seconds: 1));
    expect(viewModel.progress, 1);
    expect(viewModel.currentInstruction, isNull);
  });

  test('Avançar após conclusão não altera a sessão', () async {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();

    for (var step = 0; step < 3; step++) {
      viewModel.advanceStep();
    }
    final session = viewModel.session;

    viewModel.advanceStep();

    expect(viewModel.session, same(session));
    expect(viewModel.completedSteps, 3);
  });

  test('Recarregar reinicia o progresso da sessão', () async {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.advanceStep();

    await viewModel.load();

    expect(viewModel.status, ActivitySessionStatus.ready);
    expect(viewModel.completedSteps, 0);
    expect(viewModel.session, isNull);
    expect(viewModel.progress, 0);
  });

  test('Concluir a sessão persiste localmente sem mudar o fluxo', () async {
    final sessionRepository = _FakeActivitySessionRepository();
    final viewModel = _makeViewModel(
      activitySessionRepository: sessionRepository,
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();

    for (var step = 0; step < 3; step++) {
      viewModel.advanceStep();
    }
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.status, ActivitySessionStatus.completed);
    expect(sessionRepository.saved.length, 1);
    expect(sessionRepository.saved.single.activity.id, 'pares');
    expect(sessionRepository.saved.single.isFinished, isTrue);
    expect(sessionRepository.saved.single.completedSteps, 3);
  });

  test('Falha ao persistir não altera a conclusão nem mostra erro', () async {
    final sessionRepository = _FakeActivitySessionRepository(shouldFail: true);
    final viewModel = _makeViewModel(
      activitySessionRepository: sessionRepository,
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();

    for (var step = 0; step < 3; step++) {
      viewModel.advanceStep();
    }
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.status, ActivitySessionStatus.completed);
    expect(viewModel.session, isNotNull);
    expect(viewModel.errorMessage, isNull);
  });
}

ActivitySessionViewModel _makeViewModel({
  ActivityRepository? activityRepository,
  ActivitySessionRepository? activitySessionRepository,
  DateTime Function()? now,
}) {
  return ActivitySessionViewModel(
    activityRepository: activityRepository ?? const InMemoryActivityRepository(),
    activityId: 'pares',
    activitySessionRepository: activitySessionRepository,
    now: now,
  );
}

class _FakeActivitySessionRepository implements ActivitySessionRepository {
  _FakeActivitySessionRepository({this.shouldFail = false});

  final List<ActivitySession> saved = <ActivitySession>[];
  bool shouldFail;

  @override
  Future<List<ActivitySession>> load() async => saved;

  @override
  Future<void> save(ActivitySession session) async {
    if (shouldFail) throw StateError('falha de escrita');
    saved.add(session);
  }

  @override
  Future<void> clear() async => saved.clear();
}

class _FakeActivityRepository implements ActivityRepository {
  _FakeActivityRepository({
    Activity? activity,
    this.returnNull = false,
    this.shouldFail = false,
  }) : activity = activity ?? demoActivities.first;

  Activity activity;
  bool returnNull;
  bool shouldFail;

  @override
  Future<List<Activity>> getActivities() async => demoActivities;

  @override
  Future<Activity?> getActivityById(String id) async {
    if (shouldFail) throw StateError('falha de leitura');
    if (returnNull) return null;
    return activity;
  }
}
