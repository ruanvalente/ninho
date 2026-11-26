import 'dart:async';
import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/guardian_home_summary.dart';
import 'package:ninho/models/repositories/guardian_home_repository.dart';
import 'package:ninho/viewmodels/guardian_home_view_model.dart';
import 'package:ninho/views/screens/guardian_home/guardian_home_screen.dart';
import 'package:ninho/views/widgets/ninho_app_shell.dart';

void main() {
  testWidgets('Home do responsável exibe resumo, atividades e sugestão',
      (tester) async {
    await _pumpScreen(tester, _makeViewModel());
    final semantics = tester.ensureSemantics();

    expect(find.text('Olá, Ana 👋'), findsOneWidget);
    expect(
      find.text('Veja como foi o dia do Lucas hoje com carinho e tranquilidade.'),
      findsOneWidget,
    );
    expect(find.text('Lucas (7 anos)'), findsOneWidget);
    expect(find.text('Resumo de hoje'), findsOneWidget);
    expect(find.text('Segunda-feira'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('atividades no ritmo da criança'), findsOneWidget);
    expect(find.text('32 m'), findsOneWidget);
    expect(find.text('tempo leve e guiado'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('4 de 5 etapas concluídas, rotina concluída'), findsOneWidget);
    expect(find.text('Atividades recentes'), findsOneWidget);
    expect(find.text('Momentos vivenciados hoje'), findsOneWidget);
    for (final label in <String>[
      'Memória e Atenção',
      'Concluída (8 min)',
      'Jogo da Memória: Bichinhos',
      'Expressão Emocional',
      'Como Estou Me Sentindo?',
      'Foco e Respiração',
      'Labirinto da Calma',
      'Pausado com calma',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('Sugestão carinhosa para hoje'), findsOneWidget);
    expect(find.textContaining('Que tal experimentar'), findsOneWidget);
    expect(find.text('Acesso rápido'), findsOneWidget);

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
      expect(
        find.descendant(
          of: find.byKey(const Key('guardian-bottom-nav')),
          matching: find.text(label),
        ),
        findsOneWidget,
        reason: label,
      );
    }
    expect(
      _navSemantics(tester, 'Início').flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.grid_view_outlined), findsWidgets);
    expect(find.byIcon(Icons.calendar_month_outlined), findsWidgets);
    expect(find.byIcon(Icons.trending_up_outlined), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);

    expect(find.textContaining('melhorou'), findsNothing);
    expect(find.textContaining('diagnóstico'), findsNothing);
    expect(find.textContaining('clínico'), findsNothing);
    expect(find.textContaining('outra criança'), findsNothing);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Trocar perfil leva à seleção de perfil', (tester) async {
    await _pumpScreen(tester, _makeViewModel());

    await _tapText(tester, 'Trocar');

    expect(find.text('Destino: Seleção de perfil'), findsOneWidget);
  });

  testWidgets('Acesso rápido de histórico leva ao destino', (tester) async {
    await _pumpScreen(tester, _makeViewModel());

    await _tapSemantics(tester, 'Histórico');

    expect(find.text('Destino: Histórico'), findsOneWidget);
  });

  testWidgets('Acesso rápido de preferências leva ao destino', (tester) async {
    await _pumpScreen(tester, _makeViewModel());

    await _tapSemantics(tester, 'Preferências');

    expect(find.text('Destino: Preferências sensoriais'), findsOneWidget);
  });

  testWidgets('Início permanece na Home do responsável ao voltar da pilha',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        initialRoute: '/historico',
        routes: _routes(_makeViewModel()),
      ),
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/home-responsavel');
    await tester.pumpAndSettle();

    expect(find.text('Olá, Ana 👋'), findsOneWidget);

    await _tapNav(tester, 'Início');
    await tester.pumpAndSettle();

    expect(find.text('Olá, Ana 👋'), findsOneWidget);
    expect(find.text('Destino: Histórico'), findsNothing);
  });

  testWidgets('Exibe carregamento e depois o conteúdo', (tester) async {
    final completer = Completer<GuardianHomeSummary>();
    await _pumpScreen(
      tester,
      _makeViewModel(
        repository: _FakeGuardianHomeRepository(completer: completer),
      ),
      settle: false,
    );

    expect(find.bySemanticsLabel('Carregando o resumo do dia'), findsOneWidget);
    expect(find.text('Preparando o resumo...'), findsOneWidget);

    completer.complete(demoGuardianHomeSummary);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Carregando o resumo do dia'), findsNothing);
    expect(find.text('Resumo de hoje'), findsOneWidget);
  });

  testWidgets('Falha mostra mensagem humana e permite tentar de novo',
      (tester) async {
    final repository = _FakeGuardianHomeRepository(shouldFail: true);
    await _pumpScreen(
      tester,
      _makeViewModel(repository: repository),
    );

    expect(
      find.text(
        'Não foi possível carregar o resumo agora. Tente novamente em instantes.',
      ),
      findsOneWidget,
    );
    expect(find.text('Tentar novamente'), findsOneWidget);

    repository.shouldFail = false;
    await _tapText(tester, 'Tentar novamente');

    expect(find.text('Resumo de hoje'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Resumo vazio tem mensagem acolhedora e ação', (tester) async {
    await _pumpScreen(
      tester,
      _makeViewModel(
        repository: _FakeGuardianHomeRepository(
          summary: const GuardianHomeSummary(),
        ),
      ),
    );

    expect(find.text('Ainda não há novidades para mostrar'), findsOneWidget);
    expect(
      find.text('Quando houver atividades, elas aparecem neste espaço.'),
      findsOneWidget,
    );
    await _tapText(tester, 'Explorar atividades');
    expect(find.text('Destino: Atividades'), findsOneWidget);
  });

  for (final size in <Size>[
    const Size(1080, 1920),
    const Size(720, 1280),
    const Size(360, 640),
  ]) {
    testWidgets(
      'Home do responsável se adapta a ${size.width.toInt()}x${size.height.toInt()} sem overflow',
      (tester) async {
        await _pumpScreen(tester, _makeViewModel(), size: size);

        expect(find.text('Resumo de hoje'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('guardian-bottom-nav')),
            matching: find.text('Perfil'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final theme in <(String, ThemeData)>[
    ('tema suave', AppTheme.light()),
    ('alto contraste', AppTheme.highContrast()),
  ]) {
    testWidgets(
      'Texto ampliado mantém navegação legível e sem overflow (${theme.$1})',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
            child: MaterialApp(
              theme: theme.$2,
              initialRoute: '/home-responsavel',
              routes: _routes(_makeViewModel()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final labels = <String>[
          'Início',
          'Atividades',
          'Rotina',
          'Progresso',
          'Perfil',
        ];
        final nav = find.byKey(const Key('guardian-bottom-nav'));
        final rects = <Rect>[
          for (final label in labels)
            tester.getRect(
              find.descendant(of: nav, matching: find.text(label)),
            ),
        ];
        for (var index = 1; index < rects.length; index++) {
          expect(
            rects[index - 1].right,
            lessThanOrEqualTo(rects[index].left + 1),
            reason: '${labels[index - 1]} / ${labels[index]}',
          );
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Carregamento estático respeita redução de movimento',
      (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: AppTheme.light(),
          initialRoute: '/home-responsavel',
          routes: _routes(
            _makeViewModel(
              repository: _FakeGuardianHomeRepository(
                completer: Completer<GuardianHomeSummary>(),
              ),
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
    of: find.byKey(const Key('guardian-bottom-nav')),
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

GuardianHomeViewModel _makeViewModel({
  GuardianHomeRepository? repository,
}) {
  return GuardianHomeViewModel(
    repository: repository ?? const InMemoryGuardianHomeRepository(),
  );
}

Map<String, WidgetBuilder> _routes(GuardianHomeViewModel viewModel) {
  final routes = <String, WidgetBuilder>{
    for (final entry in <String, String>{
      '/atividades': 'Atividades',
      '/rotina': 'Rotina',
      '/progresso': 'Progresso',
      '/perfil': 'Perfil',
      '/historico': 'Histórico',
      '/preferencias-sensoriais': 'Preferências sensoriais',
    }.entries)
      entry.key: (_) => Scaffold(body: Text('Destino: ${entry.value}')),
    '/selecao-perfil': (_) => const Scaffold(
          body: Text('Destino: Seleção de perfil'),
        ),
  };
  routes['/home-responsavel'] = (_) => NinhoAppShell(
        profile: ShellProfile.guardian,
        home: GuardianHomeScreen(viewModel: viewModel),
        tabRoutes: routes,
      );
  return routes;
}

Future<void> _pumpScreen(
  WidgetTester tester,
  GuardianHomeViewModel viewModel, {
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
      initialRoute: '/home-responsavel',
      routes: _routes(viewModel),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

class _FakeGuardianHomeRepository implements GuardianHomeRepository {
  _FakeGuardianHomeRepository({
    this.summary = demoGuardianHomeSummary,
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
