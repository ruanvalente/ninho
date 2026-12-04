import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/views/widgets/progress_card.dart';

void main() {
  testWidgets('exibe métricas, progresso e porcentagem', (tester) async {
    await _pump(
      tester,
      const ProgressCard(
        title: 'Resumo de hoje',
        subtitle: 'Segunda-feira',
        metrics: [
          ProgressMetric(value: '4', caption: 'atividades no ritmo da criança'),
          ProgressMetric(value: '32 m', caption: 'tempo leve e guiado'),
        ],
        progressTitle: 'Rotina matinal e tarde',
        progressValue: 0.8,
        progressSummaryLabel: '4 de 5 etapas concluídas, rotina concluída',
        progressSemanticLabel: '4 de 5 etapas concluídas',
        percentLabel: '80%',
      ),
    );

    expect(find.text('Resumo de hoje'), findsOneWidget);
    expect(find.text('Segunda-feira'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('atividades no ritmo da criança'), findsOneWidget);
    expect(find.text('32 m'), findsOneWidget);
    expect(find.text('tempo leve e guiado'), findsOneWidget);
    expect(find.text('Rotina matinal e tarde'), findsOneWidget);
    expect(
      find.text('4 de 5 etapas concluídas, rotina concluída'),
      findsOneWidget,
    );
    expect(find.text('80%'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sem métricas, mostra só título e progresso', (tester) async {
    await _pump(
      tester,
      const ProgressCard(
        title: '0 de 3 etapas concluídas no seu ritmo',
        icon: null,
        progressValue: 0,
        progressSemanticLabel: '0 de 3 etapas concluídas',
        percentLabel: '0%',
      ),
    );

    expect(
      find.text('0 de 3 etapas concluídas no seu ritmo'),
      findsOneWidget,
    );
    expect(find.text('0%'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('barra de progresso anuncia o resumo', (tester) async {
    await _pump(
      tester,
      const ProgressCard(
        title: 'Resumo de hoje',
        progressValue: 0.8,
        progressSummaryLabel: '4 de 5 etapas concluídas',
        percentLabel: '80%',
      ),
    );

    final semantics = tester.ensureSemantics();
    final progressNode = tester.getSemantics(
      find.byType(LinearProgressIndicator),
    );
    expect(
      progressNode.getSemanticsData().label,
      '4 de 5 etapas concluídas',
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('rótulo semântico anuncia o cartão como uma região',
      (tester) async {
    await _pump(
      tester,
      const ProgressCard(
        title: 'Resumo de hoje',
        progressValue: 0.8,
        progressSummaryLabel: '4 de 5 etapas concluídas',
        percentLabel: '80%',
        semanticLabel:
            'Segunda-feira. 4 atividades no ritmo da criança. 32 m de tempo leve e guiado.',
      ),
    );

    final semantics = tester.ensureSemantics();
    expect(
      find.bySemanticsLabel(
        'Segunda-feira. 4 atividades no ritmo da criança. 32 m de tempo leve e guiado.',
      ),
      findsOneWidget,
    );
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
