import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/home_summary.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/home_repository.dart';
import 'package:ninho/viewmodels/home_view_model.dart';

const HomeSummary _summary = HomeSummary(
  routine: HomeRoutineProgress(completed: 1, total: 2),
  categories: <ActivityCategory>[ActivityCategory.memory],
  achievement: HomeAchievement(
    title: 'Você completou 1 atividade hoje!',
    message:
        'Parabéns pelo seu tempo e dedicação{name}! Cada passo conta muito no seu próprio ritmo.',
  ),
);

void main() {
  test('Estado inicial é neutro e sem erro', () {
    final viewModel = _makeViewModel();
    addTearDown(viewModel.dispose);

    expect(viewModel.status, HomeStatus.idle);
    expect(viewModel.summary, isNull);
    expect(viewModel.errorMessage, isNull);
    expect(viewModel.isLoading, isFalse);
  });

  test('Carrega resumo e saudação com o nome do perfil', () async {
    final viewModel = _makeViewModel(
      now: () => DateTime(2026, 11, 25, 9),
      childProfile: _profile('Luna'),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, HomeStatus.success);
    expect(viewModel.summary, same(_summary));
    expect(viewModel.headline, 'Bom dia, Luna 👋');
    expect(viewModel.achievementMessage, contains('dedicação, Luna!'));
    expect(viewModel.errorMessage, isNull);
  });

  test('Saudação acompanha o período do dia', () async {
    for (final entry in <(int, String)>[
      (8, 'Bom dia'),
      (15, 'Boa tarde'),
      (20, 'Boa noite'),
    ]) {
      final viewModel = _makeViewModel(
        now: () => DateTime(2026, 11, 25, entry.$1),
        childProfile: _profile('Luna'),
      );
      addTearDown(viewModel.dispose);

      await viewModel.load();

      expect(viewModel.headline, startsWith(entry.$2));
    }
  });

  test('Falha ao ler o perfil não impede mostrar a Home', () async {
    final viewModel = _makeViewModel(
      childProfileRepository: _FakeChildProfileRepository(shouldFail: true),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, HomeStatus.success);
    expect(viewModel.summary, isNotNull);
    expect(viewModel.headline, 'Bom dia!');
    expect(
      viewModel.achievementMessage,
      'Parabéns pelo seu tempo e dedicação! Cada passo conta muito no seu próprio ritmo.',
    );
  });

  test('Falha ao ler o resumo gera mensagem humana e sem detalhes técnicos',
      () async {
    final viewModel = _makeViewModel(
      homeRepository: _FakeHomeRepository(shouldFail: true),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, HomeStatus.failure);
    expect(viewModel.summary, isNull);
    expect(
      viewModel.errorMessage,
      'Não foi possível carregar sua página inicial. Tente novamente em instantes.',
    );
    expect(viewModel.errorMessage, isNot(contains('Exception')));
  });

  test('Tentar novamente recarrega após falha', () async {
    final homeRepository = _FakeHomeRepository(shouldFail: true);
    final viewModel = _makeViewModel(homeRepository: homeRepository);
    addTearDown(viewModel.dispose);

    await viewModel.load();
    expect(viewModel.status, HomeStatus.failure);

    homeRepository.shouldFail = false;
    await viewModel.retry();

    expect(viewModel.status, HomeStatus.success);
    expect(viewModel.summary, isNotNull);
    expect(viewModel.errorMessage, isNull);
  });

  test('Expõe carregamento enquanto as fontes não respondem', () async {
    final completer = Completer<HomeSummary>();
    final viewModel = _makeViewModel(
      homeRepository: _FakeHomeRepository(completer: completer),
    );
    addTearDown(viewModel.dispose);

    final loading = viewModel.load();

    expect(viewModel.status, HomeStatus.loading);
    expect(viewModel.isLoading, isTrue);

    completer.complete(_summary);
    await loading;

    expect(viewModel.isLoading, isFalse);
  });

  test('Recarregar com conteúdo não volta para loading', () async {
    final first = Completer<HomeSummary>();
    final second = Completer<HomeSummary>();
    final viewModel = _makeViewModel(
      homeRepository: _QueuedHomeRepository(<Future<HomeSummary>>[
        first.future,
        second.future,
      ]),
    );
    addTearDown(viewModel.dispose);

    final firstLoad = viewModel.load();
    first.complete(_summary);
    await firstLoad;
    expect(viewModel.status, HomeStatus.success);

    final reload = viewModel.load();

    expect(viewModel.status, HomeStatus.success);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.summary, same(_summary));

    second.complete(_summary);
    await reload;

    expect(viewModel.status, HomeStatus.success);
    expect(viewModel.summary, same(_summary));
  });

  test('Recarregar com falha preserva o último resumo válido', () async {
    final homeRepository = _FakeHomeRepository();
    final viewModel = _makeViewModel(homeRepository: homeRepository);
    addTearDown(viewModel.dispose);

    await viewModel.load();
    expect(viewModel.status, HomeStatus.success);

    homeRepository.shouldFail = true;
    await viewModel.load();

    expect(viewModel.status, HomeStatus.success);
    expect(viewModel.summary, same(_summary));
    expect(viewModel.errorMessage, isNull);

    homeRepository.shouldFail = false;
    await viewModel.load();

    expect(viewModel.status, HomeStatus.success);
    expect(viewModel.summary, same(_summary));
  });

  test('Resultado recebido após dispose é ignorado', () async {
    final completer = Completer<HomeSummary>();
    final viewModel = _makeViewModel(
      homeRepository: _FakeHomeRepository(completer: completer),
    );

    final loading = viewModel.load();
    viewModel.dispose();
    completer.complete(_summary);
    await loading;

    expect(viewModel.status, HomeStatus.loading);
    expect(viewModel.summary, isNull);
  });

  test('Carga mais recente vence quando as respostas chegam fora de ordem',
      () async {
    final first = Completer<HomeSummary>();
    final second = Completer<HomeSummary>();
    final newerSummary = HomeSummary(
      routine: HomeRoutineProgress(completed: 1, total: 2),
    );
    final viewModel = _makeViewModel(
      homeRepository: _QueuedHomeRepository(<Future<HomeSummary>>[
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

  test('Resumo vazio é carregado sem erro', () async {
    final viewModel = _makeViewModel(
      homeRepository: _FakeHomeRepository(summary: HomeSummary.empty()),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load();

    expect(viewModel.status, HomeStatus.success);
    expect(viewModel.summary?.isEmpty, isTrue);
    expect(_summary.isEmpty, isFalse);
  });
}

HomeViewModel _makeViewModel({
  HomeRepository? homeRepository,
  ChildProfileRepository? childProfileRepository,
  ChildProfile? childProfile,
  DateTime Function()? now,
}) {
  return HomeViewModel(
    homeRepository: homeRepository ?? _FakeHomeRepository(),
    childProfileRepository:
        childProfileRepository ??
            _FakeChildProfileRepository(profile: childProfile),
    now: now ?? () => DateTime(2026, 11, 25, 9),
  );
}

ChildProfile _profile(String name) {
  final now = DateTime(2026, 11, 24);
  return ChildProfile(
    id: 'child-1',
    name: name,
    createdAt: now,
    updatedAt: now,
  );
}

class _FakeHomeRepository implements HomeRepository {
  _FakeHomeRepository({
    this.summary = _summary,
    this.shouldFail = false,
    this.completer,
  });

  final HomeSummary summary;
  bool shouldFail;
  final Completer<HomeSummary>? completer;

  @override
  Future<HomeSummary> getSummary() async {
    if (shouldFail) throw Exception('.storage');
    if (completer != null) return completer!.future;
    return summary;
  }
}

class _QueuedHomeRepository implements HomeRepository {
  _QueuedHomeRepository(this.responses);

  final List<Future<HomeSummary>> responses;
  int _calls = 0;

  @override
  Future<HomeSummary> getSummary() => responses[_calls++];
}

class _FakeChildProfileRepository implements ChildProfileRepository {
  _FakeChildProfileRepository({this.profile, this.shouldFail = false});

  ChildProfile? profile;
  final bool shouldFail;

  @override
  Future<ChildProfile?> getProfile() async {
    if (shouldFail) throw Exception('.storage');
    return profile;
  }

  @override
  Future<void> saveProfile(ChildProfile profile) async => throw UnimplementedError();

  @override
  Future<void> clearProfile() async => throw UnimplementedError();
}
