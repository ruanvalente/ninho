import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/routine.dart';
import 'package:ninho/models/repositories/data_deletion_repository.dart';
import 'package:ninho/models/repositories/routine_repository.dart';
import 'package:ninho/viewmodels/routine_editor_view_model.dart';
import 'package:ninho/views/screens/routine/routine_editor_screen.dart';

void main() {
  testWidgets('Editor valida nome e etapas antes de salvar', (tester) async {
    final repository = InMemoryRoutineRepository();
    await _pumpEditor(tester, repository);

    expect(find.text('Criar rotina'), findsOneWidget);
    expect(find.text('Sobre a rotina'), findsOneWidget);
    expect(find.text('Nome da rotina'), findsOneWidget);
    expect(find.text('Descrição (opcional)'), findsOneWidget);
    expect(find.text('Etapas'), findsOneWidget);
    expect(find.bySemanticsLabel('Salvar rotina'), findsOneWidget);

    await _tap(tester, find.text('Salvar rotina'));

    expect(find.text('Dê um nome para a rotina.'), findsOneWidget);
    expect(find.text('Adicione pelo menos uma etapa.'), findsOneWidget);
    expect((await repository.load()).routine, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cria rotina com etapas, salva e volta para a tela anterior',
      (tester) async {
    final repository = InMemoryRoutineRepository();
    await _pumpEditor(tester, repository);

    await tester.enterText(find.byType(TextField).at(0), 'Manhã tranquila');
    await tester.enterText(
      find.byType(TextField).at(1),
      'No seu ritmo',
    );
    await _tap(tester, find.text('Adicionar etapa'));
    await tester.enterText(find.byType(TextField).at(2), 'Acordar');
    await _tap(tester, find.text('Adicionar etapa'));
    await tester.enterText(find.byType(TextField).at(3), 'Escovar os dentes');

    await _tap(tester, find.text('Salvar rotina'));

    final saved = (await repository.load()).routine!;
    expect(saved.name, 'Manhã tranquila');
    expect(saved.description, 'No seu ritmo');
    expect(saved.steps.map((step) => step.title).toList(), <String>[
      'Acordar',
      'Escovar os dentes',
    ]);
    expect(find.text('Voltou para a rotina'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Etapa sem nome bloqueia o salvamento e explica o motivo',
      (tester) async {
    await _pumpEditor(tester, InMemoryRoutineRepository());

    await tester.enterText(find.byType(TextField).at(0), 'Manhã');
    await _tap(tester, find.text('Adicionar etapa'));
    await _tap(tester, find.text('Salvar rotina'));

    expect(find.text('Dê um nome para cada etapa.'), findsOneWidget);
    expect(find.text('Voltou para a rotina'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Carrega rotina existente para edição', (tester) async {
    final repository = InMemoryRoutineRepository();
    await repository.save(
      Routine(
        name: 'Minha rotina',
        description: 'Calma',
        steps: const <RoutineStep>[
          RoutineStep(id: 'a', title: 'Acordar'),
          RoutineStep(id: 'b', title: 'Preparar mochila'),
        ],
      ),
    );
    await _pumpEditor(tester, repository);

    expect(find.text('Editar rotina'), findsOneWidget);
    expect(find.text('Criar rotina'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField).at(0)).controller?.text,
      'Minha rotina',
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).controller?.text,
      'Calma',
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).at(3)).controller?.text,
      'Preparar mochila',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reordena e remove etapas com controles nomeados', (tester) async {
    final repository = InMemoryRoutineRepository();
    await _pumpEditor(tester, repository);

    await tester.enterText(find.byType(TextField).at(0), 'Manhã');
    await _tap(tester, find.text('Adicionar etapa'));
    await tester.enterText(find.byType(TextField).at(2), 'Primeira');
    await _tap(tester, find.text('Adicionar etapa'));
    await tester.enterText(find.byType(TextField).at(3), 'Segunda');

    await _tap(tester, find.byTooltip('Mover Primeira para cima'));

    expect(
      tester.widget<TextField>(find.byType(TextField).at(2)).controller?.text,
      'Primeira',
    );

    await _tap(tester, find.byTooltip('Mover Primeira para baixo'));

    expect(
      tester.widget<TextField>(find.byType(TextField).at(2)).controller?.text,
      'Segunda',
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).at(3)).controller?.text,
      'Primeira',
    );

    await _tap(tester, find.byTooltip('Mover Primeira para baixo'));

    expect(
      tester.widget<TextField>(find.byType(TextField).at(3)).controller?.text,
      'Primeira',
    );

    await _tap(tester, find.byTooltip('Remover Primeira'));

    expect(find.text('Etapa 2'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Falha ao salvar mantém o formulário e permite repetir',
      (tester) async {
    final repository = _FailingSaveRepository();
    await _pumpEditor(tester, repository);

    await tester.enterText(find.byType(TextField).at(0), 'Manhã');
    await _tap(tester, find.text('Adicionar etapa'));
    await tester.enterText(find.byType(TextField).at(2), 'Acordar');
    await _tap(tester, find.text('Salvar rotina'));

    expect(find.text('Nome da rotina'), findsOneWidget);
    expect(
      find.text(
        'Ops, não conseguimos salvar a rotina. Tente novamente em instantes.',
      ),
      findsOneWidget,
    );

    repository.shouldFail = false;
    await _tap(tester, find.text('Salvar rotina'));

    expect((await repository.load()).routine?.steps.single.title, 'Acordar');
    expect(find.text('Voltou para a rotina'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Salvar rascunho de rotina excluída mostra mensagem e mantém o editor aberto',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final repository = DefaultRoutineRepository(
      now: () => DateTime(2026, 11, 27, 9),
    );
    await repository.save(
      Routine(
        name: 'Minha rotina',
        description: 'Calma',
        steps: const <RoutineStep>[
          RoutineStep(id: 'a', title: 'Acordar'),
        ],
      ),
    );
    await _pumpEditor(tester, repository);

    expect(find.text('Editar rotina'), findsOneWidget);

    await const DefaultDataDeletionRepository().deleteChildData();
    await _tap(tester, find.text('Salvar rotina'));

    expect(
      find.text(
        'Ops, essa rotina não existe mais. Você pode criar uma nova quando quiser.',
      ),
      findsOneWidget,
    );
    expect(find.text('Voltou para a rotina'), findsNothing);
    expect(find.text('Nome da rotina'), findsOneWidget);
    expect((await repository.load()).routine, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Falha ao carregar mostra mensagem humana e tenta novamente',
      (tester) async {
    final repository = _FailingLoadRepository();
    await _pumpEditor(tester, repository);

    expect(find.text('Não foi possível carregar agora'), findsOneWidget);
    expect(
      find.text(
        'Ops, não conseguimos carregar a rotina. Tente novamente em instantes.',
      ),
      findsOneWidget,
    );
    expect(find.text('Nome da rotina'), findsNothing);

    repository.shouldFail = false;
    await _tap(tester, find.text('Tentar novamente'));

    expect(find.text('Nome da rotina'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Editor mostra carregamento estático com movimento reduzido',
      (tester) async {
    final completer = Completer<RoutineSnapshot>();
    await _pumpEditor(
      tester,
      _SlowRepository(completer),
      mediaQuery: const MediaQueryData(disableAnimations: true),
      settle: false,
    );

    expect(find.bySemanticsLabel('Carregando rotina'), findsOneWidget);
    expect(find.text('Preparando a rotina...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.hourglass_top_outlined), findsOneWidget);
  });

  testWidgets('Editor a 200% permite adicionar, editar e salvar em 320 dp', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final repository = InMemoryRoutineRepository();
    await _pumpEditor(tester, repository);

    await tester.enterText(find.byKey(const Key('routine-name')), 'Minha manhã');
    await _tap(tester, find.text('Adicionar etapa'));
    final title = find.byType(TextField).at(2);
    await tester.ensureVisible(title);
    await tester.enterText(title, 'Preparar mochila');
    await _tap(tester, find.text('Salvar rotina'));
    expect((await repository.load()).routine?.steps.single.title, 'Preparar mochila');
    expect(find.text('Voltou para a rotina'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in <Size>[
    const Size(1080, 1920),
    const Size(720, 1280),
    const Size(360, 640),
  ]) {
    testWidgets(
      'Editor se adapta a ${size.width.toInt()}x${size.height.toInt()} sem overflow',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await _pumpEditor(tester, InMemoryRoutineRepository());

        expect(find.text('Salvar rotina'), findsOneWidget);
        expect(find.text('Adicionar etapa'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

Future<void> _pumpEditor(
  WidgetTester tester,
  RoutineRepository repository, {
  MediaQueryData? mediaQuery,
  bool settle = true,
}) async {
  await tester.pumpWidget(
    MediaQuery(
      data: mediaQuery ?? const MediaQueryData(),
      child: MaterialApp(
        theme: AppTheme.light(),
        routes: <String, WidgetBuilder>{
          '/': (_) => const Scaffold(body: Text('Voltou para a rotina')),
          '/criar-rotina': (_) => RoutineEditorScreen(
                viewModel: RoutineEditorViewModel(repository: repository),
              ),
        },
      ),
    ),
  );
  final navigator = tester.state<NavigatorState>(find.byType(Navigator));
  navigator.pushNamed('/criar-rotina');
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

class _FailingSaveRepository extends InMemoryRoutineRepository {
  bool shouldFail = true;

  @override
  Future<void> save(Routine routine) async {
    if (shouldFail) throw Exception('.storage');
    await super.save(routine);
  }
}

class _FailingLoadRepository extends InMemoryRoutineRepository {
  bool shouldFail = true;

  @override
  Future<RoutineSnapshot> load() async {
    if (shouldFail) throw Exception('.storage');
    return super.load();
  }
}

class _SlowRepository extends InMemoryRoutineRepository {
  _SlowRepository(this.completer);

  final Completer<RoutineSnapshot> completer;

  @override
  Future<RoutineSnapshot> load() => completer.future;
}
