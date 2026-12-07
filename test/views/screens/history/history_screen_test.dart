import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/activity_session_repository.dart';
import 'package:ninho/models/repositories/data_deletion_repository.dart';
import 'package:ninho/viewmodels/history_view_model.dart';
import 'package:ninho/views/screens/history/history_screen.dart';
import 'package:ninho/views/widgets/ninho_app_shell.dart';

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

Future<InMemoryActivitySessionRepository> _seededRepository() async {
  final repository = InMemoryActivitySessionRepository();
  await repository.save(_session(finishedAt: DateTime(2026, 11, 27, 10)));
  await repository.save(
    _session(finishedAt: DateTime(2026, 11, 27, 18), activityId: 'objeto'),
  );
  await repository.save(
    _session(finishedAt: DateTime(2026, 11, 25, 10), activityId: 'sentimentos'),
  );
  return repository;
}

void main() {
  testWidgets('Histórico agrupa por data com passos e tempo', (tester) async {
    await _pumpScreen(tester, await _seededRepository());

    expect(find.text('Sexta-feira, 27 de novembro'), findsOneWidget);
    expect(find.text('Quarta-feira, 25 de novembro'), findsOneWidget);
    expect(find.text('Encontre os Pares'), findsOneWidget);
    expect(find.text('Encontre o Objeto'), findsOneWidget);
    expect(find.text('Memória · 3 de 3 passos concluídos'),
        findsOneWidget);
    expect(find.text('Atenção · 3 de 3 passos concluídos'),
        findsOneWidget);
    expect(find.text('5 min'), findsNWidgets(3));
    expect(
      find.bySemanticsLabel(
        'Encontre os Pares. Memória. 3 de 3 passos concluídos. Tempo: 5 min.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Histórico mantém passos e duração em 320 dp com texto a 200%', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpScreen(tester, await _seededRepository());

    final duration = find.text('5 min').first;
    await tester.ensureVisible(duration);
    await tester.pumpAndSettle();
    expect(tester.getRect(duration).top, lessThan(568));
    expect(
      find.bySemanticsLabel('Encontre os Pares. Memória. 3 de 3 passos concluídos. Tempo: 5 min.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sem sessões mostra vazio e oferece explorar atividades',
      (tester) async {
    await _pumpScreen(
      tester,
      InMemoryActivitySessionRepository(),
      activitiesRoute: true,
    );

    expect(
      find.text('Você ainda não realizou nenhuma atividade.'),
      findsOneWidget,
    );
    expect(
      find.text('Quando terminar uma atividade, ela aparece aqui.'),
      findsOneWidget,
    );

    await _tap(tester, find.text('Explorar atividades'));

    expect(find.text('Destino: Atividades'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('recarrega ao voltar do catálogo após concluir uma atividade',
      (tester) async {
    final repository = InMemoryActivitySessionRepository();
    await _pumpScreen(tester, repository, activitiesRoute: true);

    expect(
      find.text('Você ainda não realizou nenhuma atividade.'),
      findsOneWidget,
    );

    await _tap(tester, find.text('Explorar atividades'));
    expect(find.text('Destino: Atividades'), findsOneWidget);

    await _tap(tester, find.text('Concluir atividade'));

    expect(find.text('Sexta-feira, 27 de novembro'), findsOneWidget);
    expect(find.text('Encontre os Pares'), findsOneWidget);
    expect(
      find.text('Você ainda não realizou nenhuma atividade.'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('voltar do catálogo sem concluir mantém o estado vazio',
      (tester) async {
    await _pumpScreen(
      tester,
      InMemoryActivitySessionRepository(),
      activitiesRoute: true,
    );

    await _tap(tester, find.text('Explorar atividades'));
    await _tap(tester, find.text('Voltar'));

    expect(
      find.text('Você ainda não realizou nenhuma atividade.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Falha de carregamento mostra erro e permite tentar de novo',
      (tester) async {
    final repository = _FailingRepository();
    await _pumpScreen(tester, repository);

    expect(find.text('Não foi possível carregar agora'), findsOneWidget);
    expect(
      find.text(
        'Ops, não conseguimos carregar seu histórico. Tente novamente em instantes.',
      ),
      findsOneWidget,
    );

    repository.shouldFail = false;
    await _tap(tester, find.text('Tentar novamente'));

    expect(
      find.text('Você ainda não realizou nenhuma atividade.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Carregamento é discreto e respeita redução de movimento',
      (tester) async {
    final completer = Completer<List<ActivitySession>>();
    await _pumpScreen(
      tester,
      _SlowRepository(completer),
      mediaQuery: const MediaQueryData(disableAnimations: true),
      settle: false,
    );

    expect(find.bySemanticsLabel('Carregando histórico'), findsOneWidget);
    expect(find.text('Preparando seu histórico...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.hourglass_top_outlined), findsOneWidget);
  });

  testWidgets('recarrega ao ativar a aba e mantém a ordem por dia',
      (tester) async {
    final repository = await _seededRepository();
    final viewModel = HistoryViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await _pumpWithVisibility(tester, viewModel, active: false);
    expect(find.text('Quinta-feira, 26 de novembro'), findsNothing);

    await repository.save(
      _session(finishedAt: DateTime(2026, 11, 26, 10), activityId: 'sentimentos'),
    );
    await _pumpWithVisibility(tester, viewModel, active: true);

    expect(find.text('Quinta-feira, 26 de novembro'), findsOneWidget);
    expect(find.text('Como ele está se sentindo?'), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    final friday = tester.getTopLeft(find.text('Sexta-feira, 27 de novembro'));
    final thursday =
        tester.getTopLeft(find.text('Quinta-feira, 26 de novembro'));
    final wednesday =
        tester.getTopLeft(find.text('Quarta-feira, 25 de novembro'));
    expect(friday.dy, lessThan(thursday.dy));
    expect(thursday.dy, lessThan(wednesday.dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('mostra o estado vazio ao ativar a aba após a exclusão',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final repository = await _seededRepository();
    final viewModel = HistoryViewModel(repository: repository);
    addTearDown(viewModel.dispose);

    await _pumpWithVisibility(tester, viewModel, active: false);
    expect(find.text('Sexta-feira, 27 de novembro'), findsOneWidget);

    await DefaultDataDeletionRepository(
      activitySessionRepository: repository,
    ).deleteChildData();
    await _pumpWithVisibility(tester, viewModel, active: true);

    expect(
      find.text('Você ainda não realizou nenhuma atividade.'),
      findsOneWidget,
    );
    expect(find.text('Sexta-feira, 27 de novembro'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpWithVisibility(
  WidgetTester tester,
  HistoryViewModel viewModel, {
  required bool active,
}) async {
  await tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(),
      child: MaterialApp(
        theme: AppTheme.light(),
        home: ShellTabVisibility(
          active: active,
          child: HistoryScreen(viewModel: viewModel),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpScreen(
  WidgetTester tester,
  ActivitySessionRepository repository, {
  MediaQueryData? mediaQuery,
  bool activitiesRoute = false,
  bool settle = true,
}) async {
  final viewModel = HistoryViewModel(repository: repository);
  addTearDown(viewModel.dispose);

  await tester.pumpWidget(
    MediaQuery(
      data: mediaQuery ?? const MediaQueryData(),
      child: MaterialApp(
        theme: AppTheme.light(),
        initialRoute: '/historico',
        routes: <String, WidgetBuilder>{
          '/historico': (_) => HistoryScreen(viewModel: viewModel),
          if (activitiesRoute)
            '/atividades': (context) => Scaffold(
                  body: Column(
                    children: [
                      const Text('Destino: Atividades'),
                      TextButton(
                        onPressed: () async {
                          await repository.save(_session());
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: const Text('Concluir atividade'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Voltar'),
                      ),
                    ],
                  ),
                ),
        },
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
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

class _SlowRepository implements ActivitySessionRepository {
  _SlowRepository(this.completer);

  final Completer<List<ActivitySession>> completer;

  @override
  Future<List<ActivitySession>> load() => completer.future;

  @override
  Future<void> save(ActivitySession session) async {}

  @override
  Future<void> clear() async {}
}
