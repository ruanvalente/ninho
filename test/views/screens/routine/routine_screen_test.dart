import 'dart:async';
import 'dart:ui' show CheckedState;

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/routine.dart';
import 'package:ninho/models/repositories/data_deletion_repository.dart';
import 'package:ninho/models/repositories/routine_repository.dart';
import 'package:ninho/viewmodels/routine_view_model.dart';
import 'package:ninho/views/screens/routine/routine_screen.dart';
import 'package:ninho/views/widgets/ninho_app_shell.dart';

void main() {
  testWidgets('Rotina mostra etapas, progresso e estados sem tom avaliativo',
      (tester) async {
    await _pumpScreen(tester, await _makeViewModel());
    final semantics = tester.ensureSemantics();

    expect(find.text('Hoje · Sexta-feira'), findsOneWidget);
    expect(find.text('Manhã tranquila · no seu ritmo'), findsOneWidget);
    expect(find.text('0 de 3 etapas concluídas no seu ritmo'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('Etapas do dia'), findsOneWidget);
    for (final title in <String>[
      'Acordar',
      'Escovar os dentes',
      'Preparar mochila',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    expect(find.bySemanticsLabel(RegExp(r'^Acordar\. Não concluída\.')),
        findsOneWidget);
    expect(find.text('Editar rotina'), findsOneWidget);

    for (final label in <String>[
      'Excelente progresso',
      'Etapa atual',
      'diagnóstico',
      'clínico',
      'áudio',
    ]) {
      expect(find.textContaining(label), findsNothing, reason: label);
    }
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Toque conclui e desmarca etapa com rótulo e estado acessíveis',
      (tester) async {
    final repository = await _makeRepository();
    await _pumpScreen(tester, await _makeViewModel(repository));
    final semantics = tester.ensureSemantics();

    final toComplete = find.bySemanticsLabel(
      'Acordar. Não concluída. Toque para concluir.',
    );
    expect(toComplete, findsOneWidget);
    await _tap(tester, toComplete);

    expect(find.text('1 de 3 etapas concluídas no seu ritmo'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Acordar. Concluída. Toque para desmarcar.'),
      findsOneWidget,
    );

    final toggle = _nodeByLabel(
      'Acordar. Concluída. Toque para desmarcar.',
    );
    expect(toggle.flagsCollection.isChecked, CheckedState.isTrue);

    await _tap(
      tester,
      find.bySemanticsLabel('Acordar. Concluída. Toque para desmarcar.'),
    );

    expect(find.text('0 de 3 etapas concluídas no seu ritmo'), findsOneWidget);
    expect(
      (await repository.load()).dayProgress.completedIds,
      isEmpty,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Falha ao concluir mantém a lista e mostra mensagem humana',
      (tester) async {
    final repository = _FailingCompletionRepository();
    await _pumpScreen(tester, await _makeViewModel(await repository.seed()));

    await _tap(
      tester,
      find.bySemanticsLabel('Acordar. Não concluída. Toque para concluir.'),
    );

    expect(find.text('Acordar'), findsOneWidget);
    expect(
      find.text(
        'Ops, não conseguimos atualizar esta etapa. Tente novamente em instantes.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sem rotina salva oferece criação', (tester) async {
    await _pumpScreen(
      tester,
      await _makeViewModel(InMemoryRoutineRepository()),
      editorRoute: true,
    );

    expect(find.text('Crie uma rotina para organizar seu dia.'), findsOneWidget);
    expect(
      find.text('Você pode acrescentar etapas no seu próprio ritmo.'),
      findsOneWidget,
    );

    await _tap(tester, find.text('Criar rotina'));

    expect(find.text('Destino: Editor'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Falha de carregamento mostra erro e permite tentar de novo',
      (tester) async {
    final repository = _FailingLoadRepository();
    await repository.save(_routine());
    await _pumpScreen(tester, await _makeViewModel(repository));

    expect(find.text('Não foi possível carregar agora'), findsOneWidget);
    expect(
      find.text(
        'Ops, não conseguimos carregar sua rotina. Tente novamente em instantes.',
      ),
      findsOneWidget,
    );
    expect(find.text('Preparando sua rotina...'), findsNothing);

    repository.shouldFail = false;
    await _tap(tester, find.text('Tentar novamente'));

    expect(find.text('Manhã tranquila · no seu ritmo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Carregamento é discreto e respeita redução de movimento',
      (tester) async {
    final completer = Completer<RoutineSnapshot>();
    await _pumpScreen(
      tester,
      await _makeViewModel(_SlowRepository(completer)),
      mediaQuery: const MediaQueryData(disableAnimations: true),
      settle: false,
    );

    expect(find.bySemanticsLabel('Carregando rotina'), findsOneWidget);
    expect(find.text('Preparando sua rotina...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.hourglass_top_outlined), findsOneWidget);
  });

  testWidgets('mostra o estado vazio ao ativar a aba após excluir os dados',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final repository = DefaultRoutineRepository(
      now: () => DateTime(2026, 11, 27, 9),
    );
    await repository.save(_routine());
    final viewModel = await _makeViewModel(repository);

    await _pumpWithVisibility(tester, viewModel, active: false);
    expect(find.text('Manhã tranquila · no seu ritmo'), findsOneWidget);

    await const DefaultDataDeletionRepository().deleteChildData();
    await _pumpWithVisibility(tester, viewModel, active: true);

    expect(find.text('Crie uma rotina para organizar seu dia.'), findsOneWidget);
    expect(find.text('Manhã tranquila · no seu ritmo'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('refresh na ativação é silencioso e mostra o conteúdo atualizado',
      (tester) async {
    final repository = await _makeRepository();
    final viewModel = await _makeViewModel(repository);

    await _pumpWithVisibility(tester, viewModel, active: false);
    expect(find.text('Manhã tranquila · no seu ritmo'), findsOneWidget);

    await repository.save(
      Routine(
        name: 'Tarde calma',
        description: '',
        steps: const <RoutineStep>[
          RoutineStep(
            id: 'acordar',
            title: 'Acordar',
            icon: RoutineStepIcon.sunrise,
          ),
          RoutineStep(
            id: 'dentes',
            title: 'Escovar os dentes',
            icon: RoutineStepIcon.toothbrush,
          ),
          RoutineStep(
            id: 'mochila',
            title: 'Preparar mochila',
            icon: RoutineStepIcon.backpack,
          ),
        ],
      ),
    );
    await _pumpWithVisibility(tester, viewModel, active: true);

    expect(find.text('Tarde calma · no seu ritmo'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('recarrega ao ativar a aba depois de concluir uma etapa fora dela',
      (tester) async {
    final repository = await _makeRepository();
    final viewModel = await _makeViewModel(repository);

    await _pumpWithVisibility(tester, viewModel, active: false);
    expect(find.text('0 de 3 etapas concluídas no seu ritmo'), findsOneWidget);

    await repository.setStepCompleted('acordar', completed: true);
    await _pumpWithVisibility(tester, viewModel, active: true);

    expect(find.text('1 de 3 etapas concluídas no seu ritmo'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ativar a aba já ativa não re-dispara o refresh',
      (tester) async {
    final repository = _CountingLoadRepository();
    await repository.save(_routine());
    final viewModel = await _makeViewModel(repository);

    await _pumpWithVisibility(tester, viewModel, active: true);
    expect(repository.loadCalls, 1);

    await _pumpWithVisibility(tester, viewModel, active: true);
    expect(repository.loadCalls, 1);

    await _pumpWithVisibility(tester, viewModel, active: false);
    expect(repository.loadCalls, 1);

    await _pumpWithVisibility(tester, viewModel, active: true);
    expect(repository.loadCalls, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ativação sem mudança no store mantém o conteúdo exibido',
      (tester) async {
    final repository = await _makeRepository();
    final viewModel = await _makeViewModel(repository);

    await _pumpWithVisibility(tester, viewModel, active: false);
    expect(find.text('Manhã tranquila · no seu ritmo'), findsOneWidget);

    await _pumpWithVisibility(tester, viewModel, active: true);

    expect(find.text('Manhã tranquila · no seu ritmo'), findsOneWidget);
    expect(find.text('Etapas do dia'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('falha no refresh com conteúdo mantém a rotina exibida',
      (tester) async {
    final repository = _FailingAfterFirstLoadRepository();
    await repository.save(_routine());
    final viewModel = await _makeViewModel(repository);

    await _pumpWithVisibility(tester, viewModel, active: false);
    expect(find.text('Manhã tranquila · no seu ritmo'), findsOneWidget);

    await _pumpWithVisibility(tester, viewModel, active: true);

    expect(find.text('Manhã tranquila · no seu ritmo'), findsOneWidget);
    expect(find.text('Não foi possível carregar agora'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final size in <Size>[
    const Size(1080, 1920),
    const Size(720, 1280),
    const Size(360, 640),
  ]) {
    testWidgets(
      'Rotina se adapta a ${size.width.toInt()}x${size.height.toInt()} sem overflow',
      (tester) async {
        await _pumpScreen(tester, await _makeViewModel(), size: size);

        expect(find.text('Etapas do dia'), findsOneWidget);
        expect(find.text('Preparar mochila'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Future<void> _pumpWithVisibility(
  WidgetTester tester,
  RoutineViewModel viewModel, {
  required bool active,
}) async {
  await tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(),
      child: MaterialApp(
        theme: AppTheme.light(),
        home: ShellTabVisibility(
          active: active,
          child: RoutineScreen(viewModel: viewModel),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpScreen(
  WidgetTester tester,
  RoutineViewModel viewModel, {
  Size? size,
  MediaQueryData? mediaQuery,
  bool editorRoute = false,
  bool settle = true,
}) async {
  if (size != null) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  await tester.pumpWidget(
    MediaQuery(
      data: mediaQuery ?? const MediaQueryData(),
      child: MaterialApp(
        theme: AppTheme.light(),
        initialRoute: '/rotina',
        routes: <String, WidgetBuilder>{
          '/rotina': (_) => RoutineScreen(viewModel: viewModel),
          if (editorRoute)
            '/criar-rotina': (_) => const Scaffold(
                  body: Text('Destino: Editor'),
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
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

SemanticsNode _nodeByLabel(String label) {
  final finder = find.semantics.byLabel(RegExp('^${RegExp.escape(label)}\$'));
  expect(finder, findsOneWidget, reason: label);
  return finder.evaluate().single;
}

Future<RoutineViewModel> _makeViewModel([
  RoutineRepository? repository,
]) async =>
    RoutineViewModel(
      repository: repository ?? await _makeRepository(),
      now: () => DateTime(2026, 11, 27, 9),
    );

Future<InMemoryRoutineRepository> _makeRepository() async {
  final repository = InMemoryRoutineRepository(
    now: () => DateTime(2026, 11, 27, 9),
  );
  await repository.save(_routine());
  return repository;
}

Routine _routine() => Routine(
      name: 'Manhã tranquila',
      description: '',
      steps: const <RoutineStep>[
        RoutineStep(id: 'acordar', title: 'Acordar', icon: RoutineStepIcon.sunrise),
        RoutineStep(
          id: 'dentes',
          title: 'Escovar os dentes',
          icon: RoutineStepIcon.toothbrush,
        ),
        RoutineStep(
          id: 'mochila',
          title: 'Preparar mochila',
          icon: RoutineStepIcon.backpack,
        ),
      ],
    );

class _FailingLoadRepository extends InMemoryRoutineRepository {
  _FailingLoadRepository() : super(now: () => DateTime(2026, 11, 27, 9));

  bool shouldFail = true;

  @override
  Future<RoutineSnapshot> load() async {
    if (shouldFail) throw Exception('.storage');
    return super.load();
  }
}

class _FailingCompletionRepository extends InMemoryRoutineRepository {
  _FailingCompletionRepository()
      : super(now: () => DateTime(2026, 11, 27, 9));

  Future<InMemoryRoutineRepository> seed() async {
    await save(_routine());
    return this;
  }

  @override
  Future<void> setStepCompleted(String stepId, {required bool completed}) async {
    throw Exception('.storage');
  }
}

class _SlowRepository extends InMemoryRoutineRepository {
  _SlowRepository(this.completer)
      : super(now: () => DateTime(2026, 11, 27, 9));

  final Completer<RoutineSnapshot> completer;

  @override
  Future<RoutineSnapshot> load() => completer.future;
}

class _CountingLoadRepository extends InMemoryRoutineRepository {
  _CountingLoadRepository() : super(now: () => DateTime(2026, 11, 27, 9));

  int loadCalls = 0;

  @override
  Future<RoutineSnapshot> load() async {
    loadCalls++;
    return super.load();
  }
}

class _FailingAfterFirstLoadRepository extends InMemoryRoutineRepository {
  _FailingAfterFirstLoadRepository()
      : super(now: () => DateTime(2026, 11, 27, 9));

  bool _loadedOnce = false;

  @override
  Future<RoutineSnapshot> load() async {
    if (_loadedOnce) throw Exception('.storage');
    _loadedOnce = true;
    return super.load();
  }
}
