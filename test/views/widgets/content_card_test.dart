import 'dart:ui' show SemanticsAction;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/views/widgets/content_card.dart';

void main() {
  testWidgets('exibe título, corpo e ação', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      ContentCard(
        icon: Icons.favorite_outline,
        title: 'Sugestão carinhosa para hoje',
        actionLabel: 'Ver atividades',
        actionIcon: Icons.grid_view_outlined,
        onAction: () => taps++,
        child: const Text('Que tal experimentar algo tranquilo?'),
      ),
    );

    expect(find.text('Sugestão carinhosa para hoje'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_outline), findsOneWidget);
    expect(find.text('Que tal experimentar algo tranquilo?'), findsOneWidget);
    expect(find.text('Ver atividades'), findsOneWidget);

    await tester.tap(find.text('Ver atividades'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sem título, mostra apenas o corpo', (tester) async {
    await _pump(
      tester,
      const ContentCard(
        leading: Icon(Icons.spa_outlined),
        child: Text('Tudo bem descansar sempre que você precisar.'),
      ),
    );

    expect(
      find.text('Tudo bem descansar sempre que você precisar.'),
      findsOneWidget,
    );
    expect(find.byType(FilledButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rótulo semântico anuncia o cartão como uma região',
      (tester) async {
    await _pump(
      tester,
      const ContentCard(
        semanticLabel: 'Um olhar carinhoso. Que dia tranquilo.',
        leading: Icon(Icons.eco_outlined),
        child: Text('Que dia tranquilo.'),
      ),
    );

    final semantics = tester.ensureSemantics();
    expect(
      find.bySemanticsLabel('Um olhar carinhoso. Que dia tranquilo.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('toque no cartão expõe ação semântica', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      ContentCard(
        title: 'Perfil ativo',
        onTap: () => taps++,
        child: const Text('Lucas (7 anos)'),
      ),
    );

    final semantics = tester.ensureSemantics();
    final node = tester.getSemantics(find.bySemanticsLabel('Perfil ativo'));
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

    await tester.tap(find.text('Lucas (7 anos)'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}
