import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/models/datasources/activity_session_local_data_source.dart';
import 'package:ninho/models/datasources/account_storage_scope.dart';
import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/activity_session_repository.dart';
import 'package:ninho/models/repositories/data_deletion_repository.dart';
import 'package:ninho/models/repositories/local_account_repositories.dart';
import 'package:ninho/viewmodels/activity_session_view_model.dart';
import 'package:ninho/viewmodels/history_view_model.dart';
import 'package:ninho/viewmodels/progress_view_model.dart';
import 'package:ninho/views/screens/progress/progress_screen.dart';
import 'package:ninho/views/widgets/ninho_app_shell.dart';

void main() {
  for (final profile in ShellProfile.values) {
    testWidgets('${profile.name}: atualiza ao voltar sem trocar o filtro', (
      tester,
    ) async {
      final repository = _ControlledSessionStore();
      final viewModel = await _openProgress(tester, profile, repository.reader);

      await _selectTab(tester, 'Atividades');
      await _completeActivity(repository.reader);
      await _selectTab(tester, 'Progresso');

      expect(viewModel.completedCount, 2);
      expect(viewModel.period, ProgressPeriod.all);
      expect(find.text('Tudo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('${profile.name}: atualiza depois de gravar sem sair da aba', (
      tester,
    ) async {
      final repository = _ControlledSessionStore();
      final viewModel = await _openProgress(tester, profile, repository.reader);
      final write = Completer<void>();
      repository.data.writeGate = write;

      await _selectTab(tester, 'Atividades');
      await _completeActivity(repository.reader);
      await _selectTab(tester, 'Progresso');
      expect(viewModel.completedCount, 1);

      write.complete();
      await tester.pumpAndSettle();
      expect((await repository.reader.load()).length, 2);
      expect(viewModel.completedCount, 2);
      expect(viewModel.period, ProgressPeriod.all);
      expect(tester.takeException(), isNull);
    });

    testWidgets('${profile.name}: falha persistente não inventa atividade', (
      tester,
    ) async {
      final repository = _ControlledSessionStore();
      final viewModel = await _openProgress(tester, profile, repository.reader);
      final write = Completer<void>();
      repository.data.writeGate = write;

      await _selectTab(tester, 'Atividades');
      await _completeActivity(repository.reader);
      await _selectTab(tester, 'Progresso');
      write.completeError(StateError('falha simulada ao gravar a sessão'));
      await tester.pumpAndSettle();

      await _selectTab(tester, 'Início');
      await _selectTab(tester, 'Progresso');
      expect(viewModel.completedCount, 1);
      expect(viewModel.period, ProgressPeriod.all);
      expect(tester.takeException(), isNull);
    });

    testWidgets('${profile.name}: exclusão reflete estado vazio na aba aberta', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final repository = _ControlledSessionStore();
      final viewModel = await _openProgress(tester, profile, repository.reader);

      await DefaultDataDeletionRepository(
        activitySessionRepository: repository.deletion,
      ).deleteChildData();
      await tester.pumpAndSettle();

      expect(viewModel.completedCount, 0);
      expect(viewModel.period, ProgressPeriod.all);
      expect(find.text('Nada por aqui ainda.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('limpeza aguarda gravação pendente e não restaura histórico removido', () async {
    final store = _ControlledSessionStore();
    final gate = Completer<void>();
    var changes = 0;
    final subscription = store.reader.changes.listen((_) => changes++);
    addTearDown(subscription.cancel);
    store.data.writeGate = gate;

    await _completeActivity(store.reader);
    final clear = store.deletion.clear();
    expect(await store.reader.load(), isEmpty);
    expect(changes, 0);

    gate.complete();
    await clear;
    await Future<void>.delayed(Duration.zero);

    expect(await store.reader.load(), isEmpty);
    expect(changes, 2);
  });

  test('Histórico atualiza por conta e não notifica depois do descarte', () async {
    SharedPreferences.setMockInitialValues({});
    var currentAccount = 'a';
    final updates = ActivitySessionUpdates();
    final first = LocalAccountRepositories(
      AccountStorageScope('a', isCurrent: () => currentAccount == 'a'),
      sessionUpdates: updates,
    );
    final firstDeletion = LocalAccountRepositories(
      const AccountStorageScope('a'),
      sessionUpdates: updates,
    );
    final second = LocalAccountRepositories(const AccountStorageScope('b'));
    final history = HistoryViewModel(repository: first.sessions);
    final otherHistory = HistoryViewModel(repository: second.sessions);
    addTearDown(otherHistory.dispose);
    await history.load();
    await otherHistory.load();
    await _completeActivity(first.sessions);
    await Future<void>.delayed(Duration.zero);
    expect(history.groups.single.sessions, hasLength(1));
    expect(otherHistory.groups, isEmpty);

    await _completeActivity(second.sessions);
    await Future<void>.delayed(Duration.zero);
    expect(otherHistory.groups.single.sessions, hasLength(1));
    var notifications = 0;
    history.addListener(() => notifications++);
    history.dispose();
    currentAccount = 'b';
    await firstDeletion.deletion.deleteChildData();
    await Future<void>.delayed(Duration.zero);
    expect(notifications, 0);
    expect(await second.sessions.load(), hasLength(1));
    await expectLater(first.sessions.load(), throwsStateError);
  });
}

final _now = DateTime(2026, 12, 6, 12);

Future<ProgressViewModel> _openProgress(
  WidgetTester tester,
  ShellProfile profile,
  ActivitySessionRepository repository,
) async {
  final activity = await const InMemoryActivityRepository().getActivityById(
    'objeto',
  );
  final old = _now.subtract(const Duration(days: 14));
  await repository.save(
    ActivitySession(
      activity: activity!,
      startedAt: old,
      finishedAt: old.add(const Duration(minutes: 3)),
      totalSteps: 1,
      completedSteps: 1,
    ),
  );

  final viewModel = ProgressViewModel(repository: repository, now: () => _now);
  addTearDown(viewModel.dispose);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(platform: TargetPlatform.android),
      home: NinhoAppShell(
        profile: profile,
        home: const Scaffold(body: Text('Home')),
        tabRoutes: {
          '/progresso': (_) => ProgressScreen(
            viewModel: viewModel,
            profile: profile,
          ),
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _selectTab(tester, 'Progresso');
  expect(viewModel.completedCount, 0);
  await tester.tap(find.text('Tudo'));
  await tester.pumpAndSettle();
  expect(viewModel.completedCount, 1);
  return viewModel;
}

Future<void> _selectTab(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(NavigationDestination, label));
  await tester.pumpAndSettle();
}

Future<void> _completeActivity(ActivitySessionRepository repository) async {
  final viewModel = ActivitySessionViewModel(
    activityRepository: const InMemoryActivityRepository(),
    activityId: 'objeto',
    activitySessionRepository: repository,
    now: () => _now,
  );
  await viewModel.load();
  for (var index = 0; index < viewModel.totalSteps; index++) {
    viewModel.advanceStep();
  }
  expect(viewModel.session, isNotNull);
  viewModel.dispose();
}

class _ControlledSessionStore {
  final data = _ControlledSessionDataSource();
  final _updates = ActivitySessionUpdates();

  late final reader = DefaultActivitySessionRepository(
    dataSource: data,
    updates: _updates,
  );
  late final deletion = DefaultActivitySessionRepository(
    dataSource: data,
    updates: _updates,
  );
}

class _ControlledSessionDataSource implements ActivitySessionLocalDataSource {
  List<ActivitySession> _sessions = [];
  Completer<void>? writeGate;

  @override
  Future<List<ActivitySession>> read() async => [..._sessions];

  @override
  Future<void> write(List<ActivitySession> sessions) async {
    await writeGate?.future;
    _sessions = sessions;
  }
}
