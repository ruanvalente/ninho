import 'dart:async';
import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/home_summary.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/home_repository.dart';
import 'package:ninho/viewmodels/home_view_model.dart';
import 'package:ninho/views/screens/home/home_screen.dart';
import 'package:ninho/views/widgets/ninho_app_shell.dart';

const HomeSummary _fullSummary = HomeSummary(
  routine: HomeRoutineProgress(
    completed: 3,
    total: 5,
    nextStep: 'Preparar mochila',
  ),
  categories: <ActivityCategory>[
    ActivityCategory.attention,
    ActivityCategory.memory,
    ActivityCategory.emotions,
    ActivityCategory.communication,
  ],
  achievement: HomeAchievement(
    title: 'Você completou 3 atividades hoje!',
    message:
        'Parabéns pelo seu tempo e dedicação{name}! Cada passo conta muito no seu próprio ritmo.',
  ),
);

void main() {
  testWidgets('Home exibe saudação, cards e navegação com ícone e texto',
      (tester) async {
    await _pumpScreen(tester, _makeViewModel(childName: 'Luna'));
    final semantics = tester.ensureSemantics();

    expect(find.text('Bom dia, Luna 👋'), findsOneWidget);
    expect(find.text('O que vamos fazer hoje?'), findsOneWidget);
    expect(find.text('Minha rotina de hoje'), findsOneWidget);
    expect(find.text('3 de 5 etapas concluídas'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
    expect(find.text('Próximo: Preparar mochila'), findsOneWidget);
    expect(find.text('Continue de onde parou'), findsNothing);
    expect(find.text('Para você'), findsOneWidget);
    for (final label in <String>[
      'Atenção',
      'Memória',
      'Emoções',
      'Comunicação',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('Você completou 3 atividades hoje!'), findsOneWidget);
    expect(find.textContaining('Parabéns pelo seu tempo e dedicação, Luna!'),
        findsOneWidget);
    expect(find.text('Pausa para respirar'), findsOneWidget);

    for (final label in <String>[
      'Início',
      'Atividades',
      'Rotina',
      'Progresso',
      'Perfil',
    ]) {
      final node = _navSemantics(tester, label);
      expect(node.flagsCollection.isButton, isTrue, reason: label);
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: label,
      );
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(
      _navSemantics(tester, 'Início').flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(
      _semantics(
        tester,
        'Memória. Abrir atividades',
      ).properties.onTap,
      isNotNull,
    );
    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.grid_view_outlined), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month_outlined), findsNWidgets(2));
    expect(find.byIcon(Icons.trending_up_outlined), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);

    expect(find.textContaining('diagnóstico'), findsNothing);
    expect(find.textContaining('clínico'), findsNothing);
    expect(find.textContaining('melhorou'), findsNothing);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Botões e cards levam às telas seguintes', (tester) async {
    await _pumpScreen(tester, _makeViewModel(childName: 'Luna'));

    await _tapText(tester, 'Ver minha rotina');
    expect(find.text('Destino: Rotina'), findsOneWidget);

    await _restartHome(tester);
    await _tapSemantics(
      tester,
      'Memória. Abrir atividades',
    );
    expect(find.text('Destino: Atividades'), findsOneWidget);

    await _restartHome(tester);
    await _tapNav(tester, 'Perfil');
    expect(find.text('Destino: Perfil'), findsOneWidget);
  });

  testWidgets('Rotina ausente mostra empty com CTA para criar rotina',
      (tester) async {
    await _pumpScreen(
      tester,
      _makeViewModel(
        homeRepository: _FakeHomeRepository(
          summary: const HomeSummary(
            categories: <ActivityCategory>[ActivityCategory.memory],
          ),
        ),
      ),
    );

    expect(find.text('Sua rotina'), findsOneWidget);
    expect(
      find.text('Crie uma rotina para organizar seu dia.'),
      findsOneWidget,
    );
    expect(find.text('Minha rotina de hoje'), findsNothing);
    expect(find.text('Para você'), findsOneWidget);
    expect(find.text('Pequenas conquistas de hoje'), findsOneWidget);
    expect(find.text('Suas conquistas aparecerão aqui.'), findsOneWidget);

    await _tapText(tester, 'Criar rotina');
    expect(find.text('Destino: Criar rotina'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Rotina com zero concluído mostra o card; conquista ausente mostra empty sem CTA',
      (tester) async {
    await _pumpScreen(
      tester,
      _makeViewModel(
        homeRepository: _FakeHomeRepository(
          summary: const HomeSummary(
            routine: HomeRoutineProgress(completed: 0, total: 2),
            categories: <ActivityCategory>[ActivityCategory.memory],
          ),
        ),
      ),
    );

    expect(find.text('Minha rotina de hoje'), findsOneWidget);
    expect(find.text('0 de 2 etapas concluídas'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('Pequenas conquistas de hoje'), findsOneWidget);
    expect(find.text('Suas conquistas aparecerão aqui.'), findsOneWidget);
    expect(find.text('Criar rotina'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Voltar de Criar rotina com rotina salva mostra o card da rotina',
      (tester) async {
    final repository = _FakeHomeRepository(
      summary: const HomeSummary(
        categories: <ActivityCategory>[ActivityCategory.memory],
      ),
    );
    await _pumpScreen(tester, _makeViewModel(homeRepository: repository));

    expect(find.text('Criar rotina'), findsOneWidget);
    expect(find.text('Minha rotina de hoje'), findsNothing);

    await _tapText(tester, 'Criar rotina');
    expect(find.text('Destino: Criar rotina'), findsOneWidget);

    repository.summary = const HomeSummary(
      routine: HomeRoutineProgress(
        completed: 1,
        total: 3,
        nextStep: 'Escovar os dentes',
      ),
      categories: <ActivityCategory>[ActivityCategory.memory],
    );
    await _tapText(tester, 'Salvar rotina');

    expect(find.text('Minha rotina de hoje'), findsOneWidget);
    expect(find.text('1 de 3 etapas concluídas'), findsOneWidget);
    expect(find.text('Criar rotina'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Voltar de uma atividade completada atualiza as conquistas de hoje',
      (tester) async {
    final repository = _FakeHomeRepository(
      summary: const HomeSummary(
        categories: <ActivityCategory>[ActivityCategory.memory],
      ),
    );
    await _pumpScreen(tester, _makeViewModel(homeRepository: repository));

    expect(find.text('Suas conquistas aparecerão aqui.'), findsOneWidget);

    await _tapSemantics(tester, 'Memória. Abrir atividades');
    expect(find.text('Destino: Atividades'), findsOneWidget);

    repository.summary = _fullSummary;
    await _tapText(tester, 'Voltar');

    expect(find.text('Você completou 3 atividades hoje!'), findsOneWidget);
    expect(find.text('Suas conquistas aparecerão aqui.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Resselecionar Início recarrega o resumo', (tester) async {
    final repository = _FakeHomeRepository(
      summary: const HomeSummary(
        categories: <ActivityCategory>[ActivityCategory.memory],
      ),
    );
    await _pumpScreen(tester, _makeViewModel(homeRepository: repository));

    expect(find.text('Suas conquistas aparecerão aqui.'), findsOneWidget);

    await _tapNav(tester, 'Rotina');
    expect(find.text('Destino: Rotina'), findsOneWidget);

    repository.summary = _fullSummary;
    await _tapNav(tester, 'Início');

    expect(find.text('Você completou 3 atividades hoje!'), findsOneWidget);
    expect(find.text('Suas conquistas aparecerão aqui.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Exibe carregamento e depois o conteúdo', (tester) async {
    final completer = Completer<HomeSummary>();
    await _pumpScreen(
      tester,
      _makeViewModel(homeRepository: _FakeHomeRepository(completer: completer)),
      settle: false,
    );

    expect(find.bySemanticsLabel('Carregando sua página inicial'), findsOneWidget);
    expect(find.text('Preparando seu espaço...'), findsOneWidget);

    completer.complete(_fullSummary);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Carregando sua página inicial'), findsNothing);
    expect(find.text('Bom dia!'), findsOneWidget);
  });

  testWidgets('Voltar de rota mantém o conteúdo visível durante o reload',
      (tester) async {
    final repository = _FakeHomeRepository();
    await _pumpScreen(tester, _makeViewModel(homeRepository: repository));

    expect(find.text('Minha rotina de hoje'), findsOneWidget);

    final reload = Completer<HomeSummary>();
    repository.nextLoad = reload;
    await _tapSemantics(tester, 'Memória. Abrir atividades');
    expect(find.text('Destino: Atividades'), findsOneWidget);

    await _tapText(tester, 'Voltar');

    expect(find.text('Preparando seu espaço...'), findsNothing);
    expect(find.text('Minha rotina de hoje'), findsOneWidget);

    reload.complete(_fullSummary);
    await tester.pumpAndSettle();

    expect(find.text('Minha rotina de hoje'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Resselecionar Início mantém o conteúdo visível durante o reload',
      (tester) async {
    final repository = _FakeHomeRepository();
    await _pumpScreen(tester, _makeViewModel(homeRepository: repository));

    expect(find.text('Minha rotina de hoje'), findsOneWidget);

    await _tapNav(tester, 'Rotina');
    expect(find.text('Destino: Rotina'), findsOneWidget);

    final reload = Completer<HomeSummary>();
    repository.nextLoad = reload;
    await _tapNav(tester, 'Início');

    expect(find.text('Preparando seu espaço...'), findsNothing);
    expect(find.text('Minha rotina de hoje'), findsOneWidget);

    reload.complete(_fullSummary);
    await tester.pumpAndSettle();

    expect(find.text('Minha rotina de hoje'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reload com falha mantém o conteúdo anterior visível',
      (tester) async {
    final repository = _FakeHomeRepository();
    await _pumpScreen(tester, _makeViewModel(homeRepository: repository));

    expect(find.text('Minha rotina de hoje'), findsOneWidget);

    repository.shouldFail = true;
    await _tapSemantics(tester, 'Memória. Abrir atividades');
    await _tapText(tester, 'Voltar');

    expect(find.text('Minha rotina de hoje'), findsOneWidget);
    expect(find.text('Preparando seu espaço...'), findsNothing);
    expect(
      find.text(
        'Não foi possível carregar sua página inicial. Tente novamente em instantes.',
      ),
      findsNothing,
    );

    repository.shouldFail = false;
    repository.summary = const HomeSummary(
      categories: <ActivityCategory>[ActivityCategory.memory],
    );
    await _tapSemantics(tester, 'Memória. Abrir atividades');
    await _tapText(tester, 'Voltar');

    expect(find.text('Criar rotina'), findsOneWidget);
    expect(find.text('Minha rotina de hoje'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Falha mostra mensagem humana e permite tentar de novo',
      (tester) async {
    final homeRepository = _FakeHomeRepository(shouldFail: true);
    await _pumpScreen(
      tester,
      _makeViewModel(homeRepository: homeRepository),
    );

    expect(
      find.text(
        'Não foi possível carregar sua página inicial. Tente novamente em instantes.',
      ),
      findsOneWidget,
    );
    expect(find.text('Tentar novamente'), findsOneWidget);

    homeRepository.shouldFail = false;
    await _tapText(tester, 'Tentar novamente');

    expect(find.text('Minha rotina de hoje'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Resumo vazio mostra os empties por bloco', (tester) async {
    await _pumpScreen(
      tester,
      _makeViewModel(
        homeRepository: _FakeHomeRepository(summary: HomeSummary.empty()),
      ),
    );

    expect(find.text('Sua rotina'), findsOneWidget);
    expect(find.text('Pequenas conquistas de hoje'), findsOneWidget);
    expect(find.text('Para você'), findsNothing);
    expect(find.text('Pausa para respirar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in <Size>[
    const Size(1080, 1920),
    const Size(720, 1280),
    const Size(360, 640),
  ]) {
    testWidgets(
      'Home se adapta a ${size.width.toInt()}x${size.height.toInt()} sem overflow',
      (tester) async {
        await _pumpScreen(
          tester,
          _makeViewModel(childName: 'Luna'),
          size: size,
        );

        expect(find.text('Minha rotina de hoje'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('child-bottom-nav')),
            matching: find.text('Perfil'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Categorias mantêm largura legível em viewport intermediária',
      (tester) async {
    await _pumpScreen(
      tester,
      _makeViewModel(childName: 'Luna'),
      size: const Size(500, 1000),
    );

    final sizedBox = tester.widget<SizedBox>(
      find
          .ancestor(
            of: find.text('Memória'),
            matching: find.byType(SizedBox),
          )
          .first,
    );

    expect(sizedBox.width, greaterThanOrEqualTo(132));
    expect(sizedBox.width, lessThan(300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Texto ampliado mantém navegação legível e sem overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
        child: MaterialApp(
          theme: AppTheme.light(),
          initialRoute: '/home',
          routes: _routes(_makeViewModel(childName: 'Luna')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final label in <String>['Atividades', 'Progresso']) {
      expect(
        find.descendant(
          of: find.byKey(const Key('child-bottom-nav')),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }

    final labels = <String>[
      'Início',
      'Atividades',
      'Rotina',
      'Progresso',
      'Perfil',
    ];
    final rects = <Rect>[for (final label in labels) tester.getRect(find.text(label))];
    for (var index = 1; index < rects.length; index++) {
      expect(
        rects[index - 1].right,
        lessThanOrEqualTo(rects[index].left + 1),
        reason: '${labels[index - 1]} / ${labels[index]}',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Carregamento estático respeita redução de movimento',
      (tester) async {
    final completer = Completer<HomeSummary>();
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: AppTheme.light(),
          initialRoute: '/home',
          routes: _routes(
            _makeViewModel(
              homeRepository: _FakeHomeRepository(completer: completer),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.hourglass_top_outlined), findsOneWidget);
  });
}

Future<void> _tapText(WidgetTester tester, String label) async {
  final finder = find.text(label);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapSemantics(WidgetTester tester, String label) async {
  final finder = find.bySemanticsLabel(label);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapNav(WidgetTester tester, String label) async {
  final finder = find.descendant(
    of: find.byKey(const Key('child-bottom-nav')),
    matching: find.text(label),
  );
  expect(finder, findsOneWidget, reason: label);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

SemanticsNode _navSemantics(WidgetTester tester, String label) {
  final finder = find.semantics.byLabel(
    RegExp('^${RegExp.escape(label)}\\nTab '),
  );
  expect(finder, findsOneWidget, reason: label);
  return finder.evaluate().single;
}

Semantics _semantics(WidgetTester tester, String label) {
  final finder = find.bySemanticsLabel(label);
  expect(finder, findsOneWidget, reason: label);
  return tester.widget<Semantics>(finder);
}

HomeViewModel _makeViewModel({
  String? childName,
  HomeRepository? homeRepository,
}) {
  final now = DateTime(2026, 11, 24);
  return HomeViewModel(
    homeRepository: homeRepository ?? _FakeHomeRepository(),
    childProfileRepository: _FakeChildProfileRepository(
      childName == null
          ? null
          : ChildProfile(
              id: 'child-1',
              name: childName,
              createdAt: now,
              updatedAt: now,
            ),
    ),
    now: () => DateTime(2026, 11, 25, 9),
  );
}

Map<String, WidgetBuilder> _routes(HomeViewModel viewModel) {
  final routes = <String, WidgetBuilder>{
    for (final destination in <String>[
      'Atividade',
      'Atividades',
      'Rotina',
      'Progresso',
      'Perfil',
    ])
      '/${destination.toLowerCase()}': (_) => Scaffold(
            body: Text('Destino: $destination'),
          ),
    '/criar-rotina': (_) => Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                const Text('Destino: Criar rotina'),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Salvar rotina'),
                ),
              ],
            ),
          ),
        ),
    '/atividades': (_) => Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                const Text('Destino: Atividades'),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Voltar'),
                ),
              ],
            ),
          ),
        ),
  };
  routes['/home'] = (_) => NinhoAppShell(
        profile: ShellProfile.child,
        home: HomeScreen(viewModel: viewModel),
        onHomeSelected: viewModel.load,
        tabRoutes: routes,
      );
  return routes;
}

Future<void> _pumpScreen(
  WidgetTester tester,
  HomeViewModel viewModel, {
  Size? size,
  bool settle = true,
}) async {
  if (size != null) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      initialRoute: '/home',
      routes: _routes(viewModel),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

Future<void> _restartHome(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  await _pumpScreen(tester, _makeViewModel(childName: 'Luna'));
}

class _FakeHomeRepository implements HomeRepository {
  _FakeHomeRepository({
    this.summary = _fullSummary,
    this.shouldFail = false,
    this.completer,
  });

  HomeSummary summary;
  bool shouldFail;
  final Completer<HomeSummary>? completer;
  Completer<HomeSummary>? nextLoad;

  @override
  Future<HomeSummary> getSummary() async {
    if (shouldFail) throw Exception('.storage');
    final pending = nextLoad;
    if (pending != null) {
      nextLoad = null;
      return pending.future;
    }
    if (completer != null) return completer!.future;
    return summary;
  }
}

class _FakeChildProfileRepository implements ChildProfileRepository {
  _FakeChildProfileRepository(this.profile);

  final ChildProfile? profile;

  @override
  Future<ChildProfile?> getProfile() async => profile;

  @override
  Future<void> saveProfile(ChildProfile profile) async =>
      throw UnimplementedError();

  @override
  Future<void> clearProfile() async => throw UnimplementedError();
}
