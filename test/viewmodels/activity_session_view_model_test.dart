import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/entities/memory_pair.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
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
    expect(viewModel.activity?.id, 'objeto');
    expect(viewModel.currentInstruction, 'Olhe a cena com atenção.');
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
    expect(viewModel.currentInstruction, 'Procure o objeto pedido.');
    expect(viewModel.progress, closeTo(1 / 3, 0.0001));

    viewModel.advanceStep();
    expect(viewModel.isLastStep, isTrue);
    expect(viewModel.currentInstruction,
        'Aponte para o objeto quando o encontrar.');

    now = now.add(const Duration(seconds: 1));
    viewModel.advanceStep();

    expect(viewModel.status, ActivitySessionStatus.completed);
    expect(viewModel.session, isNotNull);
    expect(viewModel.session!.activity.id, 'objeto');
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
    expect(sessionRepository.saved.single.activity.id, 'objeto');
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

  test('Prévia manual revela as cartas e não conta tempo nem tentativas', () async {
    var now = DateTime.utc(2026);
    final viewModel = _makeMemoryViewModel(now: () => now);
    addTearDown(viewModel.dispose);
    await viewModel.load();

    final order = viewModel.deck.map((card) => card.pairId).toList();
    expect(viewModel.deck.every((card) => card.isFaceUp), isTrue);
    viewModel.flipCard(0);
    viewModel.flipCard(1);
    now = now.add(const Duration(minutes: 1));
    expect(viewModel.elapsed, Duration.zero);
    expect(viewModel.attempts, 0);
    expect(viewModel.progress, 0);
    expect(viewModel.status, ActivitySessionStatus.preview);

    viewModel.startMemoryGame();
    expect(viewModel.status, ActivitySessionStatus.ready);
    expect(viewModel.deck.every((card) => !card.isFaceUp), isTrue);
    expect(viewModel.deck.map((card) => card.pairId), order);
    now = now.add(const Duration(seconds: 2));
    expect(viewModel.elapsed, const Duration(seconds: 2));
  });

  test('Prévia cronometrada aguarda três segundos e não duplica o início', () async {
    final delay = Completer<void>();
    final durations = <Duration>[];
    final viewModel = _makeMemoryViewModel(delay: (duration) {
      durations.add(duration);
      return delay.future;
    });
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.startAfterPreview();
    viewModel.startAfterPreview();

    expect(durations, [const Duration(seconds: 3)]);
    expect(viewModel.isPreviewCountingDown, isTrue);
    expect(viewModel.elapsed, Duration.zero);
    delay.complete();
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.status, ActivitySessionStatus.ready);
    expect(viewModel.isPreviewCountingDown, isFalse);
    expect(viewModel.deck.any((card) => card.isFaceUp), isFalse);
  });

  test('Prévia antiga não inicia após reiniciar ou descartar a sessão', () async {
    final delays = [Completer<void>(), Completer<void>()];
    var nextDelay = 0;
    final viewModel = _makeMemoryViewModel(
      delay: (_) => delays[nextDelay++].future,
    );
    await viewModel.load();
    viewModel.startAfterPreview();
    await viewModel.load();
    delays[0].complete();
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.status, ActivitySessionStatus.preview);
    expect(viewModel.deck.every((card) => card.isFaceUp), isTrue);

    viewModel.startAfterPreview();
    viewModel.dispose();
    delays[1].complete();
    await Future<void>.delayed(Duration.zero);
    expect(viewModel.status, ActivitySessionStatus.preview);
  });

  test('Jogo monta baralho com 12 cartas e 6 pares', () async {
    final viewModel = _makeMemoryViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();

    expect(viewModel.isMemoryGame, isTrue);
    expect(viewModel.status, ActivitySessionStatus.preview);
    expect(viewModel.deck.length, 12);
    expect(viewModel.totalPairs, 6);
    expect(viewModel.totalSteps, 6);
    expect(viewModel.completedSteps, 0);
    expect(viewModel.progress, 0);
    expect(viewModel.currentInstruction, 'Observe as figuras com calma.');
    for (final pair in memoryPairs) {
      expect(
        viewModel.deck.where((card) => card.pairId == pair.id).length,
        2,
      );
    }
  });

  test('Mesma seed embaralha o baralho na mesma ordem', () async {
    final first = _makeMemoryViewModel(random: Random(7));
    final second = _makeMemoryViewModel(random: Random(7));
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    await first.load();
    await second.load();

    expect(
      first.deck.map((card) => card.pairId).toList(),
      second.deck.map((card) => card.pairId).toList(),
    );
  });

  test('Virar uma carta não conta tentativa', () async {
    final viewModel = _makeMemoryViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.startMemoryGame();

    viewModel.flipCard(0);

    expect(viewModel.deck[0].isFaceUp, isTrue);
    expect(viewModel.attempts, 0);
    expect(viewModel.feedbackKind, MemoryFeedbackKind.none);
  });

  test('Segundo toque na mesma carta é ignorado', () async {
    final viewModel = _makeMemoryViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.startMemoryGame();

    viewModel.flipCard(0);
    viewModel.flipCard(0);

    expect(viewModel.deck.where((card) => card.isFaceUp).length, 1);
    expect(viewModel.attempts, 0);
  });

  test('Par certo conta tentativa e acerto com feedback exato', () async {
    final viewModel = _makeMemoryViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.startMemoryGame();
    final indices = _indicesOf(viewModel, viewModel.deck[0].pairId);
    final label = memoryPairs
        .firstWhere((pair) => pair.id == viewModel.deck[0].pairId)
        .label;

    viewModel.flipCard(indices[0]);
    viewModel.flipCard(indices[1]);

    expect(viewModel.attempts, 1);
    expect(viewModel.correctAnswers, 1);
    expect(viewModel.matchedPairs, 1);
    expect(viewModel.completedSteps, 1);
    expect(viewModel.progress, closeTo(1 / 6, 0.0001));
    expect(viewModel.feedbackKind, MemoryFeedbackKind.match);
    expect(
      viewModel.feedbackMessage,
      'Você encontrou um par! É o $label.',
    );
    expect(viewModel.deck[indices[0]].isMatched, isTrue);
    expect(viewModel.deck[indices[1]].isMatched, isTrue);
  });

  test('Par errado volta as cartas após o atraso injetado', () async {
    final delayCompleter = Completer<void>();
    final viewModel = _makeMemoryViewModel(
      delay: (_) => delayCompleter.future,
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.startMemoryGame();
    final indices = _mismatchIndices(viewModel);

    viewModel.flipCard(indices[0]);
    viewModel.flipCard(indices[1]);

    expect(viewModel.attempts, 1);
    expect(viewModel.correctAnswers, 0);
    expect(viewModel.isComparing, isTrue);
    expect(viewModel.feedbackKind, MemoryFeedbackKind.mismatch);
    expect(viewModel.feedbackMessage,
        'São diferentes. Tudo bem, vamos tentar de novo.');

    viewModel.flipCard(_otherIndex(viewModel, indices));
    expect(viewModel.deck[_otherIndex(viewModel, indices)].isFaceUp, isFalse);

    delayCompleter.complete();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.isComparing, isFalse);
    expect(viewModel.feedbackKind, MemoryFeedbackKind.none);
    expect(viewModel.deck[indices[0]].isFaceUp, isFalse);
    expect(viewModel.deck[indices[1]].isFaceUp, isFalse);
  });

  test('Sexto par conclui e persiste a sessão com tentativas', () async {
    final sessionRepository = _FakeActivitySessionRepository();
    final viewModel = _makeMemoryViewModel(
      activitySessionRepository: sessionRepository,
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.startMemoryGame();

    for (final pair in memoryPairs) {
      final indices = _indicesOf(viewModel, pair.id);
      viewModel.flipCard(indices[0]);
      viewModel.flipCard(indices[1]);
    }
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.status, ActivitySessionStatus.completed);
    expect(viewModel.session, isNotNull);
    expect(viewModel.session!.totalSteps, 6);
    expect(viewModel.session!.completedSteps, 6);
    expect(viewModel.session!.attempts, 6);
    expect(viewModel.session!.correctAnswers, 6);
    expect(viewModel.session!.totalQuestions, 6);
    expect(sessionRepository.saved.length, 1);
    expect(sessionRepository.saved.single.attempts, 6);
  });

  test('Avançar etapa não faz nada no jogo', () async {
    final viewModel = _makeMemoryViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.startMemoryGame();

    viewModel.advanceStep();

    expect(viewModel.status, ActivitySessionStatus.ready);
    expect(viewModel.completedSteps, 0);
  });

  test('Recarregar reembaralha, zera contadores e invalida atraso', () async {
    final delayCompleter = Completer<void>();
    final random = Random(7);
    final viewModel = _makeMemoryViewModel(
      random: random,
      delay: (_) => delayCompleter.future,
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();
    viewModel.startMemoryGame();
    final indices = _mismatchIndices(viewModel);
    viewModel.flipCard(indices[0]);
    viewModel.flipCard(indices[1]);
    expect(viewModel.isComparing, isTrue);

    await viewModel.load();
    viewModel.startMemoryGame();

    expect(viewModel.status, ActivitySessionStatus.ready);
    expect(viewModel.attempts, 0);
    expect(viewModel.isComparing, isFalse);
    expect(viewModel.deck.where((card) => card.isFaceUp).length, 0);

    delayCompleter.complete();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.status, ActivitySessionStatus.ready);
    expect(viewModel.deck.where((card) => card.isFaceUp).length, 0);
    expect(viewModel.isComparing, isFalse);
  });

  test('Descartar durante a comparação não notifica', () async {
    final delayCompleter = Completer<void>();
    final viewModel = _makeMemoryViewModel(
      delay: (_) => delayCompleter.future,
    );
    await viewModel.load();
    viewModel.startMemoryGame();
    var notifications = 0;
    viewModel.addListener(() => notifications += 1);
    final indices = _mismatchIndices(viewModel);
    viewModel.flipCard(indices[0]);
    viewModel.flipCard(indices[1]);
    final notified = notifications;

    viewModel.dispose();
    delayCompleter.complete();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(notifications, notified);
  });

  test('Durações de virada e pausa seguem o modo de animação', () async {
    final viewModel = _makeMemoryViewModel();
    addTearDown(viewModel.dispose);

    expect(viewModel.flipDuration, const Duration(milliseconds: 150));
    expect(viewModel.mismatchPause, const Duration(milliseconds: 600));

    viewModel.setAnimationMode(AnimationMode.normal);
    expect(viewModel.flipDuration, const Duration(milliseconds: 300));
    expect(viewModel.mismatchPause, const Duration(milliseconds: 900));

    viewModel.setAnimationMode(AnimationMode.disabled);
    expect(viewModel.flipDuration, Duration.zero);
    expect(viewModel.mismatchPause, const Duration(milliseconds: 700));
  });
}

ActivitySessionViewModel _makeViewModel({
  ActivityRepository? activityRepository,
  ActivitySessionRepository? activitySessionRepository,
  DateTime Function()? now,
  String activityId = 'objeto',
  Random? random,
  Future<void> Function(Duration)? delay,
}) {
  return ActivitySessionViewModel(
    activityRepository: activityRepository ?? const InMemoryActivityRepository(),
    activityId: activityId,
    activitySessionRepository: activitySessionRepository,
    now: now,
    random: random,
    delay: delay,
  );
}

ActivitySessionViewModel _makeMemoryViewModel({
  ActivitySessionRepository? activitySessionRepository,
  Random? random,
  DateTime Function()? now,
  Future<void> Function(Duration)? delay,
}) {
  return _makeViewModel(
    activityId: 'pares',
    activitySessionRepository: activitySessionRepository,
    random: random ?? Random(7),
    delay: delay,
    now: now,
  );
}

List<int> _indicesOf(ActivitySessionViewModel viewModel, String pairId) {
  return viewModel.deck
      .indexed
      .where((entry) => entry.$2.pairId == pairId)
      .map((entry) => entry.$1)
      .toList();
}

List<int> _mismatchIndices(ActivitySessionViewModel viewModel) {
  final second = viewModel.deck.indexWhere(
    (card) => card.pairId != viewModel.deck[0].pairId,
  );
  return <int>[0, second];
}

int _otherIndex(ActivitySessionViewModel viewModel, List<int> used) {
  for (var index = 0; index < viewModel.deck.length; index++) {
    if (!used.contains(index)) return index;
  }
  return 0;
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
    this.activity,
    this.returnNull = false,
    this.shouldFail = false,
  });

  Activity? activity;
  bool returnNull;
  bool shouldFail;

  @override
  Future<List<Activity>> getActivities() async => demoActivities;

  @override
  Future<Activity?> getActivityById(String id) async {
    if (shouldFail) throw StateError('falha de leitura');
    if (returnNull) return null;
    final fixed = activity;
    if (fixed != null) return fixed;
    return demoActivities.firstWhere(
      (candidate) => candidate.id == id,
      orElse: () => demoActivities.first,
    );
  }
}
