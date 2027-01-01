import 'dart:ui' show SemanticsAction, Tristate;

import 'package:cupertino_native_better/cupertino_native_better.dart';
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' show DefaultCupertinoLocalizations;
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

  // flutter test roda no host macOS; sem isso o CNTabBar criaria um AppKitView.
  setUp(() {
    PlatformVersion.debugForceFallbacks = true;
    addTearDown(PlatformVersion.reset);
  });

  test('rotas das abas respeitam o perfil', () {
    expect(ShellTab.home.routeFor(ShellProfile.child), '/home');
    expect(ShellTab.home.routeFor(ShellProfile.guardian), '/home-responsavel');
    expect(ShellTab.activities.routeFor(ShellProfile.child), '/atividades');
    expect(ShellTab.profile.routeFor(ShellProfile.guardian), '/perfil');
  });

  test('temas configuram a NavigationBar com rótulos sempre visíveis', () {
    for (final theme in <ThemeData>[
      AppTheme.light(),
      AppTheme.highContrast(),
    ]) {
      final navigationTheme = theme.navigationBarTheme;

      expect(
        navigationTheme.labelBehavior,
        NavigationDestinationLabelBehavior.alwaysShow,
      );
      expect(
        navigationTheme.backgroundColor,
        theme.colorScheme.surfaceContainerLowest,
      );
      expect(navigationTheme.indicatorColor, Colors.transparent);
    }
  });

  testWidgets('iOS usa o UITabBar nativo (CNTabBar) com os cinco destinos', (
    tester,
  ) async {
    await _pumpShell(
      tester,
      profile: ShellProfile.child,
      platform: TargetPlatform.iOS,
    );
    final semantics = tester.ensureSemantics();
    final navigation = find.byKey(const Key('child-bottom-nav'));

    expect(find.byType(CNTabBar), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    final background =
        find
                .ancestor(of: navigation, matching: find.byType(ColoredBox))
                .evaluate()
                .first
                .widget
            as ColoredBox;
    expect(background.color, AppTheme.light().scaffoldBackgroundColor);

    final cnTabBar = tester.widget<CNTabBar>(find.byType(CNTabBar));
    expect(cnTabBar.iconSize, 22);
    expect(cnTabBar.items.map((item) => item.label), labels);
    for (final item in cnTabBar.items) {
      expect(item.semanticLabel, item.label, reason: item.label);
      expect(item.icon, isNotNull, reason: item.label);
      expect(item.activeIcon, isNotNull, reason: item.label);
    }

    for (final label in labels) {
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

    await _tapTab(tester, const Key('child-bottom-nav'), 'Atividades');
    expect(find.text('Atividades em construção.'), findsOneWidget);
    expect(tester.widget<CNTabBar>(find.byType(CNTabBar)).currentIndex, 1);
    expect(
      _navSemantics(tester, 'Atividades').flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(tester.takeException(), isNull);

    semantics.dispose();
  });

  testWidgets(
    'Android usa NavigationBar Material fixa com a superfície branca',
    (tester) async {
      await _pumpShell(
        tester,
        profile: ShellProfile.child,
        platform: TargetPlatform.android,
      );

      expect(find.byType(NavigationBar), findsOneWidget);
      final selected = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is ShapeDecoration &&
              (widget.decoration! as ShapeDecoration).color ==
                  const Color(0xFFE5EEFF),
        ),
      );
      expect(selected.hitTestable(), findsOneWidget);
      expect(tester.getSize(selected.hitTestable()), const Size(46, 27));
      expect(
        find.byIcon(Icons.grid_view_rounded).hitTestable(),
        findsOneWidget,
      );
      expect(find.byType(CNTabBar), findsNothing);
      expect(
        find.byWidgetPredicate((widget) => widget is BackdropFilter),
        findsNothing,
      );
      expect(
        NavigationBarTheme.of(tester.element(find.byType(NavigationBar)))
            .backgroundColor,
        AppTheme.light().colorScheme.surfaceContainerLowest,
      );
    },
  );

  for (final platform in <TargetPlatform>[
    TargetPlatform.android,
    TargetPlatform.iOS,
  ]) {
    for (final scale in <double>[1.4, 2.0]) {
      testWidgets(
        'mantém rótulos visíveis e tocáveis em tela estreita, alto contraste e texto ${scale}x (${platform.name})',
        (tester) async {
          tester.view.physicalSize = const Size(360, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: MaterialApp(
                localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                  DefaultCupertinoLocalizations.delegate,
                ],
                theme: AppTheme.highContrast().copyWith(platform: platform),
                home: NinhoAppShell(
                  profile: ShellProfile.guardian,
                  home: const PlaceholderScreen(title: 'Casa do responsável'),
                  tabRoutes: _tabRoutes(),
                ),
              ),
            ),
          );
          // O guard do CNTabBar agenda 500 ms em debug; conclui o timer.
          await tester.pump(const Duration(milliseconds: 600));
          await tester.pumpAndSettle();

          final navigation = find.byKey(const Key('guardian-bottom-nav'));
          for (final label in labels) {
            expect(
              find.descendant(of: navigation, matching: find.text(label)),
              findsOneWidget,
              reason: label,
            );
          }
          await _tapTab(tester, const Key('guardian-bottom-nav'), 'Atividades');
          expect(find.text('Atividades em construção.'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('usa a chave padrão por perfil e permite sobrescrever', (
    tester,
  ) async {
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

  testWidgets('oferece cinco destinos com ícone, texto e estado selecionado', (
    tester,
  ) async {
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
      Icons.home_rounded,
      Icons.grid_view_rounded,
      Icons.calendar_today_outlined,
      Icons.trending_up_rounded,
      Icons.person_outline_rounded,
    ]) {
      expect(
        find.descendant(of: navigation, matching: find.byIcon(icon)),
        findsOneWidget,
        reason: icon.toString(),
      );
    }

    semantics.dispose();
  });

  testWidgets('trocar de aba move a cápsula ativa e mantém os ícones', (
    tester,
  ) async {
    await _pumpShell(tester, profile: ShellProfile.child);
    final indicator = find
        .byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is ShapeDecoration &&
              (widget.decoration! as ShapeDecoration).color ==
                  const Color(0xFFE5EEFF),
        )
        .hitTestable();
    expect(indicator, findsOneWidget);
    final before = tester.getCenter(indicator).dx;

    await _tapTab(tester, const Key('child-bottom-nav'), 'Atividades');

    expect(indicator, findsOneWidget);
    expect(tester.getCenter(indicator).dx, greaterThan(before));
    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    expect(find.byIcon(Icons.grid_view_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('visibilidade da aba notifica dependentes na troca de aba', (
    tester,
  ) async {
    final transitions = <bool>[];
    await _pumpShell(
      tester,
      profile: ShellProfile.child,
      tabRoutes: <String, WidgetBuilder>{
        ..._tabRoutes(),
        '/progresso': (_) => _VisibilitySpy(onChanged: transitions.add),
      },
    );
    const navigationKey = Key('child-bottom-nav');

    expect(transitions, isEmpty);

    await _tapTab(tester, navigationKey, 'Progresso');
    expect(transitions, <bool>[true]);

    await _tapTab(tester, navigationKey, 'Início');
    expect(transitions, <bool>[true, false]);

    await _tapTab(tester, navigationKey, 'Progresso');
    expect(transitions, <bool>[true, false, true]);

    await _tapTab(tester, navigationKey, 'Progresso');
    expect(transitions, <bool>[true, false, true]);
    expect(tester.takeException(), isNull);
  });

  for (final profile in ShellProfile.values) {
    testWidgets('cada aba abre a rota correspondente (${profile.name})', (
      tester,
    ) async {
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

  testWidgets(
    'mantém a pilha de cada aba e reinicia a aba ativa ao tocar nela',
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
    },
  );

  testWidgets('o botão de voltar fecha primeiro a pilha da aba ativa', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          DefaultCupertinoLocalizations.delegate,
        ],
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
  TargetPlatform platform = TargetPlatform.android,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        DefaultCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light().copyWith(platform: platform),
      home: NinhoAppShell(
        profile: profile,
        home:
            home ??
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
  // O guard do CNTabBar agenda 500 ms em debug; conclui o timer.
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pumpAndSettle();
}

Future<void> _tapTab(
  WidgetTester tester,
  Key navigationKey,
  String label,
) async {
  final finder = find.descendant(
    of: find.byKey(navigationKey),
    matching: find.text(label),
  );
  expect(finder, findsOneWidget, reason: label);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

SemanticsNode _navSemantics(WidgetTester tester, String label) {
  final candidates = find.semantics
      .byLabel(
        RegExp(
          '^${RegExp.escape(label)}'
          r'(\n|$)',
        ),
      )
      .evaluate()
      .where((node) {
        final data = node.getSemanticsData();
        return data.label.contains('Tab ') ||
            data.hint.contains(RegExp(r'Tab \d+ of \d+'));
      })
      .toList();
  expect(candidates, hasLength(1), reason: label);
  return candidates.single;
}

Map<String, WidgetBuilder> _tabRoutes() => <String, WidgetBuilder>{
  for (final label in <String>['Atividades', 'Rotina', 'Progresso', 'Perfil'])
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

/// Records every change of [ShellTabVisibility] it observes, so the shell
/// test can assert the tab switch notifies dependents.
class _VisibilitySpy extends StatefulWidget {
  const _VisibilitySpy({required this.onChanged});

  final void Function(bool active) onChanged;

  @override
  State<_VisibilitySpy> createState() => _VisibilitySpyState();
}

class _VisibilitySpyState extends State<_VisibilitySpy> {
  bool? _wasActive;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = ShellTabVisibility.of(context);
    final wasActive = _wasActive;
    _wasActive = active;
    if (wasActive != null && wasActive != active) {
      widget.onChanged(active);
    }
  }

  @override
  Widget build(BuildContext context) => const Text('Espiã');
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
