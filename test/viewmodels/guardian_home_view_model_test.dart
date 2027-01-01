import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/guardian_home_summary.dart';
import 'package:ninho/models/entities/home_summary.dart';
import 'package:ninho/models/repositories/guardian_home_repository.dart';
import 'package:ninho/viewmodels/guardian_home_view_model.dart';

const GuardianHomeSummary _summary = GuardianHomeSummary(
  childName: 'Luna',
  childAgeLabel: '(7 a 9 anos)',
  daySummary: GuardianDaySummary(
    weekdayLabel: 'Sexta-feira',
    activityCount: 2,
    minutesLabel: '13 min',
    routine: HomeRoutineProgress(completed: 1, total: 3),
    routineLabel: 'Rotina da manhã',
  ),
  quickAccess: <GuardianQuickAccess>[
    GuardianQuickAccess(
      kind: GuardianQuickAccessKind.history,
      label: 'Histórico',
    ),
    GuardianQuickAccess(
      kind: GuardianQuickAccessKind.routine,
      label: 'Rotina',
    ),
    GuardianQuickAccess(
      kind: GuardianQuickAccessKind.activities,
      label: 'Atividades',
    ),
    GuardianQuickAccess(
      kind: GuardianQuickAccessKind.preferences,
      label: 'Preferências',
    ),
  ],
);

void main() {
  test('Estado inicial é neutro e saudação genérica', () {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);

    expect(viewModel.status, GuardianHomeStatus.idle);
    expect(viewModel.summary, isNull);
    expect(viewModel.greeting, 'Bom dia!');
  });

  test('Carrega resumo mantendo a saudação genérica', () async {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, GuardianHomeStatus.success);
    expect(viewModel.summary, same(_summary));
    expect(viewModel.greeting, 'Bom dia!');
    expect(viewModel.errorMessage, isNull);
  });

  test('Saudação permanece genérica sem perfil da criança', () async {
    final viewModel = _makeViewModel(
      repository: _FakeGuardianHomeRepository(
        summary: const GuardianHomeSummary(daySummary: _emptyDay),
      ),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.greeting, 'Bom dia!');
    expect(viewModel.summary?.isEmpty, isFalse);
  });

  test('Falha gera mensagem humana e sem detalhes técnicos', () async {
    final viewModel = _makeViewModel(
      repository: _FakeGuardianHomeRepository(shouldFail: true),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, GuardianHomeStatus.failure);
    expect(viewModel.summary, isNull);
    expect(
      viewModel.errorMessage,
      'Não foi possível carregar o resumo agora. Tente novamente em instantes.',
    );
    expect(viewModel.errorMessage, isNot(contains('Exception')));
  });

  test('Tentar novamente recarrega após falha', () async {
    final repository = _FakeGuardianHomeRepository(shouldFail: true);
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();
    expect(viewModel.status, GuardianHomeStatus.failure);

    repository.shouldFail = false;
    await viewModel.retry();

    expect(viewModel.status, GuardianHomeStatus.success);
    expect(viewModel.errorMessage, isNull);
  });

  test('Expõe carregamento enquanto a fonte não responde', () async {
    final completer = Completer<GuardianHomeSummary>();
    final viewModel = _makeViewModel(
      repository: _FakeGuardianHomeRepository(completer: completer),
    );
    addTearDown(viewModel.dispose);

    final loading = viewModel.load();
    await Future<void>.delayed(Duration.zero);

    expect(viewModel.status, GuardianHomeStatus.loading);

    completer.complete(_summary);
    await loading;

    expect(viewModel.status, GuardianHomeStatus.success);
  });

  test('Recarregar com conteúdo não volta para loading', () async {
    final first = Completer<GuardianHomeSummary>();
    final second = Completer<GuardianHomeSummary>();
    final viewModel = _makeViewModel(
      repository: _QueuedGuardianHomeRepository(<Future<GuardianHomeSummary>>[
        first.future,
        second.future,
      ]),
    );
    addTearDown(viewModel.dispose);

    final firstLoad = viewModel.load();
    first.complete(_summary);
    await firstLoad;
    expect(viewModel.status, GuardianHomeStatus.success);

    final reload = viewModel.load();

    expect(viewModel.status, GuardianHomeStatus.success);
    expect(viewModel.summary, same(_summary));

    second.complete(_summary);
    await reload;

    expect(viewModel.status, GuardianHomeStatus.success);
    expect(viewModel.summary, same(_summary));
  });

  test('Recarregar com falha preserva o último resumo válido', () async {
    final repository = _FakeGuardianHomeRepository();
    final viewModel = _makeViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await viewModel.load();
    expect(viewModel.status, GuardianHomeStatus.success);

    repository.shouldFail = true;
    await viewModel.load();

    expect(viewModel.status, GuardianHomeStatus.success);
    expect(viewModel.summary, same(_summary));
    expect(viewModel.errorMessage, isNull);

    repository.shouldFail = false;
    await viewModel.load();

    expect(viewModel.status, GuardianHomeStatus.success);
    expect(viewModel.summary, same(_summary));
  });

  test('Resultado recebido após dispose é ignorado', () async {
    final completer = Completer<GuardianHomeSummary>();
    final viewModel = _makeViewModel(
      repository: _FakeGuardianHomeRepository(completer: completer),
    );

    final loading = viewModel.load();
    viewModel.dispose();
    completer.complete(_summary);
    await loading;

    expect(viewModel.status, GuardianHomeStatus.loading);
    expect(viewModel.summary, isNull);
  });

  test('Carga mais recente vence quando as respostas chegam fora de ordem',
      () async {
    final first = Completer<GuardianHomeSummary>();
    final second = Completer<GuardianHomeSummary>();
    final newerSummary = GuardianHomeSummary(
      daySummary: const GuardianDaySummary(
        weekdayLabel: 'Terça-feira',
        activityCount: 1,
        minutesLabel: '10 min',
        routine: HomeRoutineProgress(completed: 1, total: 3),
        routineLabel: 'Rotina da tarde',
      ),
    );
    final viewModel = _makeViewModel(
      repository: _QueuedGuardianHomeRepository(<Future<GuardianHomeSummary>>[
        first.future,
        second.future,
      ]),
    );
    addTearDown(viewModel.dispose);

    final olderLoad = viewModel.load();
    final newerLoad = viewModel.load();

    second.complete(newerSummary);
    await newerLoad;
    first.complete(_summary);
    await olderLoad;

    expect(viewModel.summary, same(newerSummary));
  });

  test('Resumo vazio é reconhecido sem erro', () async {
    final viewModel = _makeViewModel(
      repository: _FakeGuardianHomeRepository(
        summary: const GuardianHomeSummary(),
      ),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, GuardianHomeStatus.success);
    expect(viewModel.summary?.isEmpty, isTrue);
    expect(_summary.isEmpty, isFalse);
  });
}

const GuardianDaySummary _emptyDay = GuardianDaySummary(
  weekdayLabel: 'Segunda-feira',
  activityCount: 0,
  minutesLabel: '0 s',
);

GuardianHomeViewModel _makeViewModel({
  GuardianHomeRepository? repository,
}) {
  return GuardianHomeViewModel(
    now: () => DateTime(2026, 12, 7, 9),
    repository: repository ?? _FakeGuardianHomeRepository(),
  );
}

class _FakeGuardianHomeRepository implements GuardianHomeRepository {
  _FakeGuardianHomeRepository({
    this.summary = _summary,
    this.shouldFail = false,
    this.completer,
  });

  GuardianHomeSummary summary;
  bool shouldFail;
  final Completer<GuardianHomeSummary>? completer;

  @override
  Future<GuardianHomeSummary> getSummary() async {
    if (shouldFail) throw Exception('.storage');
    if (completer != null) return completer!.future;
    return summary;
  }
}

class _QueuedGuardianHomeRepository implements GuardianHomeRepository {
  _QueuedGuardianHomeRepository(this.responses);

  final List<Future<GuardianHomeSummary>> responses;
  int _calls = 0;

  @override
  Future<GuardianHomeSummary> getSummary() => responses[_calls++];
}
