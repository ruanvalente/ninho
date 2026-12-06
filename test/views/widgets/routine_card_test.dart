import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/views/widgets/routine_card.dart';

void main() {
  testWidgets('exibe progresso, próximo passo e ação', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      RoutineCard(
        title: 'Minha rotina de hoje',
        nextStep: 'Preparar mochila',
        progressValue: 0.6,
        progressSummaryLabel: '3 de 5 etapas concluídas',
        percentLabel: '60%',
        actionLabel: 'Ver minha rotina',
        actionIcon: Icons.calendar_month_outlined,
        onAction: () => taps++,
      ),
    );

    expect(find.text('Minha rotina de hoje'), findsOneWidget);
    expect(find.text('A seguir no seu ritmo'), findsOneWidget);
    expect(find.text('Próximo: Preparar mochila'), findsOneWidget);
    expect(find.text('3 de 5 etapas concluídas'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
    expect(find.text('Ver minha rotina'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await tester.tap(find.text('Ver minha rotina'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sem próximo passo, esconde a linha "Próximo"',
      (tester) async {
    await _pump(
      tester,
      const RoutineCard(
        title: 'Minha rotina de hoje',
        progressValue: 1,
        progressSummaryLabel: '5 de 5 etapas concluídas',
        percentLabel: '100%',
      ),
    );

    expect(find.text('A seguir no seu ritmo'), findsNothing);
    expect(find.textContaining('Próximo:'), findsNothing);
    expect(find.text('5 de 5 etapas concluídas'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('barra de progresso anuncia o resumo', (tester) async {
    await _pump(
      tester,
      const RoutineCard(
        title: 'Minha rotina de hoje',
        progressValue: 0.6,
        progressSummaryLabel: '3 de 5 etapas concluídas',
        percentLabel: '60%',
      ),
    );

    final semantics = tester.ensureSemantics();
    final progressNode = tester.getSemantics(
      find.byType(LinearProgressIndicator),
    );
    expect(
      progressNode.getSemanticsData().label,
      '3 de 5 etapas concluídas',
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('não usa linguagem de avaliação ou comparação',
      (tester) async {
    await _pump(
      tester,
      const RoutineCard(
        title: 'Minha rotina de hoje',
        progressValue: 0.4,
        progressSummaryLabel: '2 de 5 etapas concluídas',
        percentLabel: '40%',
      ),
    );

    expect(find.textContaining('melhorou'), findsNothing);
    expect(find.textContaining('Excelente'), findsNothing);
    expect(find.textContaining('atrasado'), findsNothing);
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
