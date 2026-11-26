import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/views/screens/placeholder_screen.dart';
import 'package:ninho/views/widgets/ninho_app_shell.dart';

void main() {
  const labels = <String>[
    'Início',
    'Atividades',
    'Rotina',
    'Progresso',
    'Perfil',
  ];

  test('rotas das abas respeitam o perfil', () {
    expect(ShellTab.home.routeFor(ShellProfile.child), '/home');
    expect(ShellTab.home.routeFor(ShellProfile.guardian), '/home-responsavel');
    expect(ShellTab.activities.routeFor(ShellProfile.child), '/atividades');
    expect(ShellTab.profile.routeFor(ShellProfile.guardian), '/perfil');
  });

  test('temas configuram a NavigationBar com rótulos sempre visíveis', () {
    for (final theme in <ThemeData>[AppTheme.light(), AppTheme.highContrast()]) {
      final navigationTheme = theme.navigationBarTheme;

      expect(
        navigationTheme.labelBehavior,
        NavigationDestinationLabelBehavior.alwaysShow,
      );
      expect(navigationTheme.backgroundColor, theme.colorScheme.surfaceContainer);
      expect(navigationTheme.indicatorColor, theme.colorScheme.secondaryContainer);
    }
  });

  testWidgets('usa a chave padrão por perfil e permite sobrescrever',
      (tester) async {
    await _pumpShell(tester, profile: ShellProfile.child);
    expect(find.byKey(const Key('child-bottom-nav')), findsOneWidget);

    await _pumpShell(tester, profile: ShellProfile.guardian);
    expect(find.byKey(const Key('guardian-bottom-nav')), findsOneWidget);

    await _pumpShell(
      tester,
      profile: ShellProfile.child,
      navigationKey: const Key('custom-nav'),
    );
    expect(find.byKey(const Key('custom-nav')), findsOneWidget);
    expect(find.byKey(const Key('child-bottom-nav')), findsNothing);
  });

  testWidgets('oferece cinco destinos com ícone, texto e estado selecionado',
      (tester) async {
    await _pumpShell(tester, profile: ShellProfile.child);
    final semantics = tester.ensureSemantics();
    final navigation = find.byKey(const Key('child-bottom-nav'));

    for (final label in labels) {
      final node = _navSemantics(tester, label);
      expect(node.flagsCollection.isButton, isTrue, reason: label);
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: label,
      );
      expect(
        find.descendant(of: navigation, matching: find.text(label)),
        findsOneWidget,
        reason: label,
      );
    }
    expect(
      _navSemantics(tester, 'Início').flagsCollection.isSelected,
      Tristate.isTrue,
    );

    for (final icon in <IconData>[
      Icons.home,
      Icons.grid_view_outlined,
      Icons.calendar_month_outlined,
      Icons.trending_up_outlined,
      Icons.person_outline,
    ]) {
      expect(
        find.descendant(of: navigation, matching: find.byIcon(icon)),
        findsOneWidget,
        reason: icon.toString(),
      );
    }

    semantics.dispose();
  });

  for (final profile in ShellProfile.values) {
    testWidgets('cada aba abre a rota correspondente (${profile.name})',
        (tester) async {
      await _pumpShell(tester, profile: profile);
      final navigationKey = _navigationKey(profile);

      for (final entry in <String, String>{
        'Atividades': 'Atividades',
        'Rotina': 'Rotina',
        'Progresso': 'Progresso',
        'Perfil': 'Perfil',
      }.entries) {
        await _tapTab(tester, navigationKey, entry.key);
        expect(
          find.text('${entry.value} em construção.'),
          findsOneWidget,
          reason: entry.key,
        );
      }

      await _tapTab(tester, navigationKey, 'Início');
      final homeTitle = switch (profile) {
        ShellProfile.child => 'Casa da criança',
        ShellProfile.guardian => 'Casa do responsável',
      };
      expect(find.text('$homeTitle em construção.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('mantém a pilha de cada aba e reinicia a aba ativa ao tocar nela',
      (tester) async {
    await _pumpShell(
      tester,
      profile: ShellProfile.child,
      home: const _HomeWithDetail(title: 'Casa da criança'),
      tabRoutes: _tabRoutesWithDetail(),
    );
    const navigationKey = Key('child-bottom-nav');

    await tester.tap(find.text('Abrir detalhe'));
    await tester.pumpAndSettle();
    expect(find.text('Detalhe em construção.'), findsOneWidget);

    await _tapTab(tester, navigationKey, 'Atividades');
    expect(find.text('Atividades em construção.'), findsOneWidget);
    expect(find.text('Detalhe em construção.'), findsNothing);

    await _tapTab(tester, navigationKey, 'Início');
    expect(find.text('Detalhe em construção.'), findsOneWidget);

    await _tapTab(tester, navigationKey, 'Início');
    expect(find.text('Detalhe em construção.'), findsNothing);
    expect(find.text('Abrir detalhe'), findsOneWidget);
  });

  testWidgets('o botão de voltar fecha primeiro a pilha da aba ativa',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        initialRoute: '/entrada',
        routes: <String, WidgetBuilder>{
          '/entrada': (_) => const _EntryScreen(),
          '/home': (_) => NinhoAppShell(
                profile: ShellProfile.child,
                home: const _HomeWithDetail(title: 'Casa da criança'),
                tabRoutes: _tabRoutesWithDetail(),
              ),
        },
      ),
    );

    await tester.tap(find.text('Abrir shell'));
    await tester.pumpAndSettle();
    expect(find.text('Casa da criança em construção.'), findsOneWidget);

    await tester.tap(find.text('Abrir detalhe'));
    await tester.pumpAndSettle();
    expect(find.text('Detalhe em construção.'), findsOneWidget);

    final popScopeElement = find
        .byWidgetPredicate((widget) => widget is PopScope)
        .evaluate()
        .single;
    final popScope = popScopeElement.widget as PopScope;
    final invokePop = popScope.onPopInvokedWithResult;
    expect(invokePop, isNotNull);

    invokePop!(false, null);
    await tester.pumpAndSettle();
    expect(find.text('Detalhe em construção.'), findsNothing);
    expect(find.text('Abrir detalhe'), findsOneWidget);
    expect(find.byKey(const Key('child-bottom-nav')), findsOneWidget);

    invokePop(false, null);
    await tester.pumpAndSettle();
    expect(find.text('Entrada'), findsOneWidget);
    expect(find.byKey(const Key('child-bottom-nav')), findsNothing);
  });

  testWidgets('mantém rótulos visíveis em tela estreita e alto contraste',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
        child: MaterialApp(
          theme: AppTheme.highContrast(),
          home: NinhoAppShell(
            profile: ShellProfile.guardian,
            home: const PlaceholderScreen(title: 'Casa do responsável'),
            tabRoutes: _tabRoutes(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final navigation = find.byKey(const Key('guardian-bottom-nav'));
    for (final label in labels) {
      expect(
        find.descendant(of: navigation, matching: find.text(label)),
        findsOneWidget,
        reason: label,
      );
    }
    expect(tester.takeException(), isNull);
  });
}

Key _navigationKey(ShellProfile profile) => switch (profile) {
      ShellProfile.child => const Key('child-bottom-nav'),
      ShellProfile.guardian => const Key('guardian-bottom-nav'),
    };

Future<void> _pumpShell(
  WidgetTester tester, {
  required ShellProfile profile,
  Widget? home,
  Map<String, WidgetBuilder>? tabRoutes,
  Key? navigationKey,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: NinhoAppShell(
        profile: profile,
        home: home ??
            PlaceholderScreen(
              title: switch (profile) {
                ShellProfile.child => 'Casa da criança',
                ShellProfile.guardian => 'Casa do responsável',
              },
            ),
        tabRoutes: tabRoutes ?? _tabRoutes(),
        bottomNavigationKey: navigationKey,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapTab(WidgetTester tester, Key navigationKey, String label) async {
  final finder = find.descendant(
    of: find.byKey(navigationKey),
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

Map<String, WidgetBuilder> _tabRoutes() => <String, WidgetBuilder>{
      for (final label in <String>[
        'Atividades',
        'Rotina',
        'Progresso',
        'Perfil',
      ])
        '/${label.toLowerCase()}': (_) => PlaceholderScreen(title: label),
    };

Map<String, WidgetBuilder> _tabRoutesWithDetail() => <String, WidgetBuilder>{
      ..._tabRoutes(),
      '/detalhe': (_) => const PlaceholderScreen(title: 'Detalhe'),
    };

class _EntryScreen extends StatelessWidget {
  const _EntryScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Entrada'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pushNamed('/home'),
              child: const Text('Abrir shell'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeWithDetail extends StatelessWidget {
  const _HomeWithDetail({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$title em construção.'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pushNamed('/detalhe'),
              child: const Text('Abrir detalhe'),
            ),
          ],
        ),
      ),
    );
  }
}
