import 'dart:async';
import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/guardian_home_summary.dart';
import 'package:ninho/models/entities/home_summary.dart';
import 'package:ninho/models/repositories/guardian_home_repository.dart';
import 'package:ninho/viewmodels/guardian_home_view_model.dart';
import 'package:ninho/views/screens/guardian_home/guardian_home_screen.dart';
import 'package:ninho/views/widgets/ninho_app_shell.dart';

const GuardianHomeSummary _fullSummary = GuardianHomeSummary(
  childName: 'Lucas',
  childAgeLabel: '(7 anos)',
  daySummary: GuardianDaySummary(
    weekdayLabel: 'Segunda-feira',
    activityCount: 4,
    minutesLabel: '32 min',
    routine: HomeRoutineProgress(completed: 4, total: 5),
    routineLabel: 'Rotina matinal e tarde',
  ),
  recentActivities: <GuardianRecentActivity>[
    GuardianRecentActivity(
      category: ActivityCategory.memory,
      title: 'Jogo da Memória: Bichinhos',
      description: '6 de 6 passos · 8 min',
    ),
    GuardianRecentActivity(
      category: ActivityCategory.emotions,
      title: 'Como Estou Me Sentindo?',
      description: '4 de 4 passos · 5 min',
    ),
    GuardianRecentActivity(
      category: ActivityCategory.attention,
      title: 'Labirinto da Calma',
      description: '2 de 5 passos · 3 min',
    ),
  ],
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
  testWidgets('Home do responsável exibe resumo e atividades recentes',
      (tester) async {
    await _pumpScreen(tester, _makeViewModel());
    final semantics = tester.ensureSemantics();

    expect(find.text('Bom dia!'), findsOneWidget);
    expect(find.text('Lucas (7 anos)'), findsOneWidget);
    expect(find.text('Resumo de hoje'), findsOneWidget);
    expect(find.text('Segunda-feira'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('Atividades realizadas'), findsOneWidget);
    expect(find.text('32 min'), findsOneWidget);
    expect(find.text('Tempo em atividades'), findsOneWidget);
    expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, .8);
    expect(find.text('4 de 5 etapas'), findsOneWidget);
    expect(find.text('Atividades recentes'), findsOneWidget);
    expect(find.text('Momentos vivenciados hoje'), findsNothing);
    for (final label in <String>[
      'Memória · 6 de 6 passos · 8 min',
      'Jogo da Memória: Bichinhos',
      'Emoções · 4 de 4 passos · 5 min',
      'Como Estou Me Sentindo?',
      'Atenção · 2 de 5 passos · 3 min',
      'Labirinto da Calma',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.text('Sugestão carinhosa para hoje'), findsNothing);
    expect(find.text('Um olhar carinhoso'), findsNothing);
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
    for (final icon in [
      Icons.home_rounded,
      Icons.grid_view_rounded,
      Icons.calendar_today_outlined,
      Icons.trending_up_rounded,
      Icons.person_outline_rounded,
    ]) {
      expect(
        find.descendant(
          of: find.byKey(const Key('guardian-bottom-nav')),
          matching: find.byIcon(icon),
        ),
        findsOneWidget,
      );
    }

    expect(find.textContaining('melhorou'), findsNothing);
    expect(find.textContaining('diagnóstico'), findsNothing);
    expect(find.textContaining('clínico'), findsNothing);
    expect(find.textContaining('outra criança'), findsNothing);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Ver perfil leva ao resumo da criança', (tester) async {
    await _pumpScreen(tester, _makeViewModel());

    final semantics = tester.ensureSemantics();
    final action = find.semantics.byLabel(RegExp('Ver perfil da criança'));
    expect(action, findsOneWidget);
    final node = action.evaluate().single;
    expect(node.label, 'Ver perfil da criança. Perfil ativo: Lucas (7 anos)');
    expect(node.flagsCollection.isButton, isTrue);
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    await _tapText(tester, 'Ver perfil');
    semantics.dispose();

    expect(find.text('Destino: Perfil da criança'), findsOneWidget);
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

  testWidgets('Perfil ausente mostra empty com CTA para configurar o perfil',
      (tester) async {
    await _pumpScreen(
      tester,
      _makeViewModel(
        repository: _FakeGuardianHomeRepository(summary: _fullSummaryWithoutProfile),
      ),
    );

    expect(find.text('Perfil ativo'), findsOneWidget);
    expect(
      find.text('Configure o perfil da criança para começar.'),
      findsOneWidget,
    );
    expect(find.text('Ver perfil'), findsNothing);
    expect(find.text('Resumo de hoje'), findsOneWidget);

    await _tapText(tester, 'Configurar perfil');
    expect(find.text('Destino: Configurar perfil'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sem sessões e sem rotina, a Home oferece acesso ao catálogo',
      (tester) async {
    await _pumpScreen(
      tester,
      _makeViewModel(
        repository: _FakeGuardianHomeRepository(
          summary: const GuardianHomeSummary(
            childName: 'Lucas',
            quickAccess: <GuardianQuickAccess>[
              GuardianQuickAccess(
                kind: GuardianQuickAccessKind.history,
                label: 'Histórico',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Lucas'), findsOneWidget);
    expect(find.text('Resumo de hoje'), findsOneWidget);
    expect(find.text('Ainda não há atividades hoje.'), findsOneWidget);
    expect(find.text('Atividades recentes'), findsOneWidget);
    expect(find.text('Nenhuma atividade registrada'), findsOneWidget);

    await _tapText(tester, 'Explorar atividades');
    expect(find.text('Destino: Atividades'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rotina sem sessões mostra o card com zeros', (tester) async {
    await _pumpScreen(
      tester,
      _makeViewModel(
        repository: _FakeGuardianHomeRepository(
          summary: const GuardianHomeSummary(
            childName: 'Lucas',
            daySummary: GuardianDaySummary(
              weekdayLabel: 'Segunda-feira',
              activityCount: 0,
              minutesLabel: '0 s',
              routine: HomeRoutineProgress(completed: 0, total: 3),
              routineLabel: 'Rotina da manhã',
            ),
            quickAccess: <GuardianQuickAccess>[
              GuardianQuickAccess(
                kind: GuardianQuickAccessKind.history,
                label: 'Histórico',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Resumo de hoje'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('0 s'), findsOneWidget);
    expect(find.text('0 de 3 etapas'), findsOneWidget);
    expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 0);
    expect(find.text('Ainda não há atividades hoje.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Voltar da Rotina com rotina salva mostra o resumo do dia',
      (tester) async {
    final repository = _FakeGuardianHomeRepository(
      summary: const GuardianHomeSummary(
        childName: 'Lucas',
        quickAccess: <GuardianQuickAccess>[
          GuardianQuickAccess(
            kind: GuardianQuickAccessKind.routine,
            label: 'Rotina',
          ),
        ],
      ),
    );
    await _pumpScreen(tester, _makeViewModel(repository: repository));

    expect(find.text('Ainda não há atividades hoje.'), findsOneWidget);

    await _tapSemantics(tester, 'Rotina');
    expect(find.text('Destino: Rotina'), findsOneWidget);

    repository.summary = const GuardianHomeSummary(
      childName: 'Lucas',
      daySummary: GuardianDaySummary(
        weekdayLabel: 'Segunda-feira',
        activityCount: 0,
        minutesLabel: '0 s',
        routine: HomeRoutineProgress(completed: 1, total: 3),
        routineLabel: 'Rotina da manhã',
      ),
      quickAccess: <GuardianQuickAccess>[
        GuardianQuickAccess(
          kind: GuardianQuickAccessKind.routine,
          label: 'Rotina',
        ),
      ],
    );
    await _tapText(tester, 'Voltar');

    expect(find.text('Resumo de hoje'), findsOneWidget);
    expect(
      find.text('1 de 3 etapas'),
      findsOneWidget,
    );
    expect(find.text('Ainda não há atividades hoje.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Voltar de uma atividade completada atualiza as recentes',
      (tester) async {
    final repository = _FakeGuardianHomeRepository(
      summary: const GuardianHomeSummary(
        childName: 'Lucas',
        quickAccess: <GuardianQuickAccess>[
          GuardianQuickAccess(
            kind: GuardianQuickAccessKind.history,
            label: 'Histórico',
          ),
        ],
      ),
    );
    await _pumpScreen(tester, _makeViewModel(repository: repository));

    expect(find.text('Nenhuma atividade registrada'), findsOneWidget);

    await _tapText(tester, 'Explorar atividades');
    expect(find.text('Destino: Atividades'), findsOneWidget);

    repository.summary = _fullSummary;
    await _tapText(tester, 'Voltar');

    expect(find.text('Jogo da Memória: Bichinhos'), findsOneWidget);
    expect(find.text('Nenhuma atividade registrada'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Resselecionar Início recarrega o resumo', (tester) async {
    final repository = _FakeGuardianHomeRepository(
      summary: const GuardianHomeSummary(
        childName: 'Lucas',
        quickAccess: <GuardianQuickAccess>[
          GuardianQuickAccess(
            kind: GuardianQuickAccessKind.history,
            label: 'Histórico',
          ),
        ],
      ),
    );
    await _pumpScreen(tester, _makeViewModel(repository: repository));

    expect(find.text('Nenhuma atividade registrada'), findsOneWidget);

    await _tapNav(tester, 'Rotina');
    expect(find.text('Destino: Rotina'), findsOneWidget);

    repository.summary = _fullSummary;
    await _tapNav(tester, 'Início');

    expect(find.text('Jogo da Memória: Bichinhos'), findsOneWidget);
    expect(find.text('Nenhuma atividade registrada'), findsNothing);
    expect(tester.takeException(), isNull);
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

    expect(find.text('Bom dia!'), findsOneWidget);

    await _tapNav(tester, 'Início');
    await tester.pumpAndSettle();

    expect(find.text('Bom dia!'), findsOneWidget);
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

    completer.complete(_fullSummary);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Carregando o resumo do dia'), findsNothing);
    expect(find.text('Resumo de hoje'), findsOneWidget);
  });

  testWidgets('Voltar de rota mantém o conteúdo visível durante o reload',
      (tester) async {
    final repository = _FakeGuardianHomeRepository();
    await _pumpScreen(tester, _makeViewModel(repository: repository));

    expect(find.text('Resumo de hoje'), findsOneWidget);

    final reload = Completer<GuardianHomeSummary>();
    repository.nextLoad = reload;
    await _tapSemantics(tester, 'Rotina');
    expect(find.text('Destino: Rotina'), findsOneWidget);

    await _tapText(tester, 'Voltar');

    expect(find.text('Preparando o resumo...'), findsNothing);
    expect(find.text('Resumo de hoje'), findsOneWidget);

    reload.complete(_fullSummary);
    await tester.pumpAndSettle();

    expect(find.text('Resumo de hoje'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Resselecionar Início mantém o conteúdo visível durante o reload',
      (tester) async {
    final repository = _FakeGuardianHomeRepository();
    await _pumpScreen(tester, _makeViewModel(repository: repository));

    expect(find.text('Resumo de hoje'), findsOneWidget);

    await _tapNav(tester, 'Rotina');
    expect(find.text('Destino: Rotina'), findsOneWidget);

    final reload = Completer<GuardianHomeSummary>();
    repository.nextLoad = reload;
    await _tapNav(tester, 'Início');

    expect(find.text('Preparando o resumo...'), findsNothing);
    expect(find.text('Resumo de hoje'), findsOneWidget);

    reload.complete(_fullSummary);
    await tester.pumpAndSettle();

    expect(find.text('Resumo de hoje'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reload com falha mantém o conteúdo anterior visível',
      (tester) async {
    final repository = _FakeGuardianHomeRepository();
    await _pumpScreen(tester, _makeViewModel(repository: repository));

    expect(find.text('Resumo de hoje'), findsOneWidget);

    repository.shouldFail = true;
    await _tapSemantics(tester, 'Rotina');
    await _tapText(tester, 'Voltar');

    expect(find.text('Resumo de hoje'), findsOneWidget);
    expect(find.text('Preparando o resumo...'), findsNothing);
    expect(
      find.text(
        'Não foi possível carregar o resumo agora. Tente novamente em instantes.',
      ),
      findsNothing,
    );

    repository.shouldFail = false;
    repository.summary = const GuardianHomeSummary(
      childName: 'Lucas',
      quickAccess: <GuardianQuickAccess>[
        GuardianQuickAccess(
          kind: GuardianQuickAccessKind.history,
          label: 'Histórico',
        ),
      ],
    );
    await _tapSemantics(tester, 'Rotina');
    await _tapText(tester, 'Voltar');

    expect(find.text('Ainda não há atividades hoje.'), findsOneWidget);
    expect(find.text('Resumo de hoje'), findsOneWidget);
    expect(tester.takeException(), isNull);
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

  testWidgets('Resumo vazio mostra os empties por bloco', (tester) async {
    await _pumpScreen(
      tester,
      _makeViewModel(
        repository: _FakeGuardianHomeRepository(
          summary: const GuardianHomeSummary(),
        ),
      ),
    );

    expect(find.text('Bom dia!'), findsOneWidget);
    expect(find.text('Perfil ativo'), findsOneWidget);
    expect(find.text('Resumo de hoje'), findsOneWidget);
    expect(find.text('Atividades recentes'), findsOneWidget);
    expect(find.text('Acesso rápido'), findsNothing);
    expect(tester.takeException(), isNull);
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

  testWidgets('Home de 320 dp mantém os blocos acessíveis com texto a 200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.highContrast(),
        initialRoute: '/home-responsavel',
        routes: _routes(_makeViewModel()),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            highContrast: true,
            textScaler: const TextScaler.linear(2),
          ),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lucas (7 anos)'), findsOneWidget);
    await _tapSemantics(tester, 'Preferências');
    expect(find.text('Destino: Preferências sensoriais'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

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

const GuardianHomeSummary _fullSummaryWithoutProfile = GuardianHomeSummary(
  daySummary: GuardianDaySummary(
    weekdayLabel: 'Segunda-feira',
    activityCount: 2,
    minutesLabel: '13 min',
  ),
  recentActivities: <GuardianRecentActivity>[
    GuardianRecentActivity(
      category: ActivityCategory.memory,
      title: 'Jogo da Memória: Bichinhos',
      description: '6 de 6 passos · 8 min',
    ),
  ],
  quickAccess: <GuardianQuickAccess>[
    GuardianQuickAccess(
      kind: GuardianQuickAccessKind.history,
      label: 'Histórico',
    ),
  ],
);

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
    now: () => DateTime(2026, 12, 7, 9),
    repository: repository ?? _FakeGuardianHomeRepository(),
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
    '/perfil-crianca': (_) => const Scaffold(
          body: Text('Destino: Perfil da criança'),
        ),
    '/child-profile-setup': (_) => const Scaffold(
          body: Text('Destino: Configurar perfil'),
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
    '/rotina': (_) => Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                const Text('Destino: Rotina'),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Voltar'),
                ),
              ],
            ),
          ),
        ),
  };
  routes['/home-responsavel'] = (_) => NinhoAppShell(
        profile: ShellProfile.guardian,
        home: GuardianHomeScreen(viewModel: viewModel),
        onHomeSelected: viewModel.load,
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
    this.summary = _fullSummary,
    this.shouldFail = false,
    this.completer,
  });

  GuardianHomeSummary summary;
  bool shouldFail;
  final Completer<GuardianHomeSummary>? completer;
  Completer<GuardianHomeSummary>? nextLoad;

  @override
  Future<GuardianHomeSummary> getSummary() async {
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
