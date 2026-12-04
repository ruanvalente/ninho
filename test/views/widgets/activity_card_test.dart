import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/views/widgets/activity_card.dart';

void main() {
  testWidgets('exibe título, descrição, duração e metadados',
      (tester) async {
    await _pump(tester, ActivityCard(activity: _activity()));

    expect(find.text('Brincar com blocos'), findsOneWidget);
    expect(
      find.text('Montar uma torre com blocos coloridos.'),
      findsOneWidget,
    );
    expect(find.text('10 min'), findsOneWidget);
    expect(find.text('Atenção · 10 min · Fácil'), findsOneWidget);
    expect(find.byIcon(Icons.center_focus_strong_outlined), findsOneWidget);
    expect(find.byIcon(Icons.schedule_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final entry in <(ActivityCategory, IconData)>[
    (ActivityCategory.attention, Icons.center_focus_strong_outlined),
    (ActivityCategory.memory, Icons.psychology_outlined),
    (ActivityCategory.emotions, Icons.sentiment_satisfied_outlined),
    (ActivityCategory.communication, Icons.chat_bubble_outline),
    (ActivityCategory.social, Icons.diversity_1_outlined),
    (ActivityCategory.autonomy, Icons.eco_outlined),
  ]) {
    testWidgets('exibe o ícone da categoria ${entry.$1.label}',
        (tester) async {
      await _pump(
        tester,
        ActivityCard(activity: _activity(category: entry.$1)),
      );

      expect(find.byIcon(entry.$2), findsOneWidget);
      expect(find.textContaining(entry.$1.label), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('com ação, mostra "Começar" e responde ao toque',
      (tester) async {
    var taps = 0;
    await _pump(
      tester,
      ActivityCard(activity: _activity(), onTap: () => taps++),
    );

    expect(find.text('Começar'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward), findsOneWidget);

    await tester.tap(find.text('Começar'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sem ação, não mostra "Começar"', (tester) async {
    await _pump(tester, ActivityCard(activity: _activity()));

    expect(find.text('Começar'), findsNothing);
    expect(find.byIcon(Icons.arrow_forward), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sem ação, o rótulo semântico descreve o cartão',
      (tester) async {
    await _pump(tester, ActivityCard(activity: _activity()));

    const label = 'Atenção. Brincar com blocos. 10 min. Fácil';
    expect(find.bySemanticsLabel(label), findsOneWidget);
    expect(
      tester.widget<Semantics>(find.bySemanticsLabel(label)).properties.button,
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('com ação, o rótulo semântico anuncia abrir a atividade',
      (tester) async {
    await _pump(
      tester,
      ActivityCard(activity: _activity(), onTap: () {}),
    );

    const label = 'Atenção. Brincar com blocos. 10 min. Fácil. Abrir atividade';
    expect(find.bySemanticsLabel(label), findsOneWidget);
    expect(
      tester.widget<Semantics>(find.bySemanticsLabel(label)).properties.button,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('não usa linguagem de avaliação ou comparação',
      (tester) async {
    await _pump(
      tester,
      ActivityCard(activity: _activity(), onTap: () {}),
    );

    expect(find.textContaining('melhorou'), findsNothing);
    expect(find.textContaining('Excelente'), findsNothing);
    expect(find.textContaining('atrasado'), findsNothing);
    expect(find.textContaining('ruim'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Activity _activity({
  ActivityCategory category = ActivityCategory.attention,
  ActivityDifficulty difficulty = ActivityDifficulty.easy,
  int estimatedMinutes = 10,
}) {
  return Activity(
    id: 'atividade-1',
    title: 'Brincar com blocos',
    description: 'Montar uma torre com blocos coloridos.',
    category: category,
    difficulty: difficulty,
    estimatedMinutes: estimatedMinutes,
    objective: 'Explorar formas e cores.',
    instructions: const ['Separe os blocos.', 'Monte a torre.'],
  );
}

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}
