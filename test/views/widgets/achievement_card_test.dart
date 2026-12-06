import 'dart:ui' show SemanticsAction;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/views/widgets/achievement_card.dart';

void main() {
  testWidgets('exibe título e mensagem da conquista', (tester) async {
    await _pump(
      tester,
      const AchievementCard(
        title: 'Você completou 3 atividades hoje!',
        message: 'Que momento bonito de brincadeira.',
      ),
    );

    expect(find.text('Você completou 3 atividades hoje!'), findsOneWidget);
    expect(find.text('Que momento bonito de brincadeira.'), findsOneWidget);
    expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.star_border_rounded)).color,
      AppTheme.light().colorScheme.tertiary,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('toque no cartão executa a ação', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      AchievementCard(
        title: 'Você completou 3 atividades hoje!',
        message: 'Que momento bonito de brincadeira.',
        onTap: () => taps++,
      ),
    );

    final semantics = tester.ensureSemantics();
    final node = tester.getSemantics(
      find.bySemanticsLabel(
        'Você completou 3 atividades hoje!. Que momento bonito de brincadeira.',
      ),
    );
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

    await tester.tap(find.text('Você completou 3 atividades hoje!'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('sem ação, não expõe toque semântico', (tester) async {
    await _pump(
      tester,
      const AchievementCard(
        title: 'Você completou 3 atividades hoje!',
        message: 'Que momento bonito de brincadeira.',
      ),
    );

    final semantics = tester.ensureSemantics();
    expect(
      find.bySemanticsLabel(
        'Você completou 3 atividades hoje!. Que momento bonito de brincadeira.',
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('não usa linguagem de ranking ou comparação', (tester) async {
    await _pump(
      tester,
      const AchievementCard(
        title: 'Você completou 3 atividades hoje!',
        message: 'Que momento bonito de brincadeira.',
      ),
    );

    expect(find.textContaining('ranking'), findsNothing);
    expect(find.textContaining('melhor que'), findsNothing);
    expect(find.textContaining('pontos'), findsNothing);
    expect(tester.takeException(), isNull);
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
