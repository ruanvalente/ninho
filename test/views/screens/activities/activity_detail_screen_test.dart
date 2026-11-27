import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/routine.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/routine_repository.dart';
import 'package:ninho/viewmodels/activity_detail_view_model.dart';
import 'package:ninho/views/screens/activities/activity_detail_screen.dart';

void main() {
  testWidgets('Detalhe exibe objetivo, instruções e CTAs sem linguagem clínica',
      (tester) async {
    await _pumpScreen(tester, _makeViewModel());

    expect(find.text('Detalhes da atividade'), findsOneWidget);
    expect(find.text('Encontre os Pares'), findsOneWidget);
    expect(find.text('Memória'), findsOneWidget);
    expect(find.text('Fácil · 5 min'), findsOneWidget);
    expect(find.text('Sem contagem regressiva ou pontuações.'), findsOneWidget);
    expect(find.text('O que vamos praticar?'), findsOneWidget);
    expect(find.text('Associação visual e memória.'), findsOneWidget);
    expect(find.text('Como funciona?'), findsOneWidget);
    expect(find.text('Observe as figuras com calma.'), findsOneWidget);
    expect(_findSemanticsLabel('Passo 1: Observe as figuras com calma.'),
        findsOneWidget);
    expect(find.text('Começar atividade'), findsOneWidget);
    expect(find.text('Adicionar à rotina'), findsOneWidget);

    expect(find.textContaining('diagnóstico'), findsNothing);
    expect(find.textContaining('clínico'), findsNothing);
    expect(find.textContaining('melhorou'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Começar atividade leva o id para a execução', (tester) async {
    await _pumpScreen(tester, _makeViewModel());

    await _tap(tester, find.text('Começar atividade'));

    expect(find.text('Execução: pares'), findsOneWidget);
  });

  testWidgets('Concluir a execução volta ao catálogo', (tester) async {
    await _pumpScreen(tester, _makeViewModel(), completeExecution: true);

    await _tap(tester, find.text('Começar atividade'));
    await _tap(tester, find.text('Concluir execução'));

    expect(find.text('Catálogo de destino'), findsOneWidget);
    expect(find.text('Execução: pares'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Adicionar à rotina confirma e desabilita o CTA', (tester) async {
    final routine = InMemoryRoutineRepository();
    await _pumpScreen(tester, _makeViewModel(routineRepository: routine));

    await _tap(tester, find.text('Adicionar à rotina'));

    expect(routine.activityIds, <String>['pares']);
    expect(find.text('Adicionada à rotina'), findsOneWidget);
    expect(
      _findSemanticsLabel('Atividade adicionada à rotina.'),
      findsOneWidget,
    );
  });

  testWidgets('Id desconhecido mostra estado acolhedor e volta ao catálogo',
      (tester) async {
    await _pumpScreen(
      tester,
      _makeViewModel(
        activityRepository: _FakeActivityRepository(returnNull: true),
      ),
    );

    expect(find.text('Não encontramos essa atividade'), findsOneWidget);
    expect(find.text('Ver atividades'), findsOneWidget);

    await _tap(tester, find.text('Ver atividades'));

    expect(find.text('Catálogo de destino'), findsOneWidget);
  });

  testWidgets('Falha mostra mensagem humana e permite tentar de novo',
      (tester) async {
    final repository = _FakeActivityRepository(shouldFail: true);
    await _pumpScreen(tester, _makeViewModel(activityRepository: repository));

    expect(
      find.text(
        'Ops, não conseguimos carregar os detalhes. Tente novamente em instantes.',
      ),
      findsOneWidget,
    );
    expect(find.text('Tentar novamente'), findsOneWidget);

    repository.shouldFail = false;
    await _tap(tester, find.text('Tentar novamente'));

    expect(find.text('Encontre os Pares'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Exibe carregamento e depois o conteúdo', (tester) async {
    final completer = Completer<Activity?>();
    await _pumpScreen(
      tester,
      _makeViewModel(
        activityRepository: _FakeActivityRepository(completer: completer),
      ),
      settle: false,
    );

    expect(_findSemanticsLabel('Carregando detalhes da atividade'),
        findsOneWidget);
    expect(find.text('Preparando os detalhes...'), findsOneWidget);

    completer.complete(demoActivities.first);
    await tester.pumpAndSettle();

    expect(find.text('Encontre os Pares'), findsOneWidget);
  });

  for (final size in <Size>[
    const Size(1080, 1920),
    const Size(720, 1280),
    const Size(360, 640),
  ]) {
    testWidgets(
      'Detalhe se adapta a ${size.width.toInt()}x${size.height.toInt()} sem overflow',
      (tester) async {
        await _pumpScreen(tester, _makeViewModel(), size: size);

        expect(find.text('Encontre os Pares'), findsOneWidget);
        expect(find.text('Começar atividade'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Finder _findSemanticsLabel(String label) {
  return find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == label,
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

ActivityDetailViewModel _makeViewModel({
  ActivityRepository? activityRepository,
  RoutineRepository? routineRepository,
}) {
  return ActivityDetailViewModel(
    activityRepository: activityRepository ?? _FakeActivityRepository(),
    routineRepository: routineRepository ?? _FakeRoutineRepository(),
    activityId: 'pares',
  );
}

Future<void> _pumpScreen(
  WidgetTester tester,
  ActivityDetailViewModel viewModel, {
  Size? size,
  bool settle = true,
  bool completeExecution = false,
}) async {
  if (size != null) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      initialRoute: '/detalhe',
      routes: <String, WidgetBuilder>{
        '/detalhe': (_) => ActivityDetailScreen(viewModel: viewModel),
        '/atividades': (_) => const Scaffold(
              body: Text('Catálogo de destino'),
            ),
      },
      onGenerateRoute: (settings) {
        if (settings.name != '/execucao-atividade') return null;
        return MaterialPageRoute<bool>(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                Text('Execução: ${settings.arguments}'),
                if (completeExecution)
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Concluir execução'),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

class _FakeActivityRepository implements ActivityRepository {
  _FakeActivityRepository({
    Activity? activity,
    this.returnNull = false,
    this.shouldFail = false,
    this.completer,
  }) : activity = activity ?? demoActivities.first;

  Activity? activity;
  bool returnNull;
  bool shouldFail;
  final Completer<Activity?>? completer;

  @override
  Future<List<Activity>> getActivities() async => demoActivities;

  @override
  Future<Activity?> getActivityById(String id) async {
    if (shouldFail) throw Exception('.storage');
    if (completer != null) return completer!.future;
    if (returnNull) return null;
    return activity;
  }
}

class _FakeRoutineRepository implements RoutineRepository {
  @override
  Future<RoutineSnapshot> load() async => RoutineSnapshot(
        routine: null,
        dayProgress: RoutineDayProgress(date: DateTime(2026, 11, 27)),
      );

  @override
  Future<void> save(Routine routine) async {}

  @override
  Future<void> setStepCompleted(String stepId, {required bool completed}) async {}

  @override
  Future<bool> contains(String activityId) async => false;

  @override
  Future<void> addActivity(String activityId, {String? title}) async {}
}
