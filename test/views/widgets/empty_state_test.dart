import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/views/widgets/empty_state.dart';

void main() {
  testWidgets('exibe título, mensagem e ação', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      EmptyState(
        title: 'Tudo bem por aqui',
        message: 'Não encontramos nada com esses termos.',
        actionLabel: 'Ver todas as atividades',
        actionIcon: Icons.grid_view_outlined,
        onAction: () => taps++,
      ),
    );

    expect(find.text('Tudo bem por aqui'), findsOneWidget);
    expect(
      find.text('Não encontramos nada com esses termos.'),
      findsOneWidget,
    );
    expect(find.text('Ver todas as atividades'), findsOneWidget);
    expect(find.byIcon(Icons.spa_outlined), findsOneWidget);
    expect(
      tester
          .widget<Icon>(find.byIcon(Icons.spa_outlined))
          .color,
      AppTheme.light().colorScheme.primary,
    );

    await tester.tap(find.text('Ver todas as atividades'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sem ação, não mostra botão', (tester) async {
    await _pump(
      tester,
      const EmptyState(
        title: 'Nenhuma atividade por aqui ainda',
        message: 'Quando houver novidades, elas aparecem aqui.',
      ),
    );

    expect(find.text('Nenhuma atividade por aqui ainda'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);
    expect(find.byType(TextButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('título é cabeçalho semântico e ação tem alvo generoso',
      (tester) async {
    await _pump(
      tester,
      EmptyState(
        title: 'Suas conquistas aparecerão aqui.',
        message: 'Aos poucos, os momentos vão se juntando.',
        actionLabel: 'Explorar atividades',
        onAction: () {},
      ),
    );

    expect(
      find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.header == true,
      ),
      findsOneWidget,
    );
    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(48),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('ícone personalizado é exibido', (tester) async {
    await _pump(
      tester,
      const EmptyState(
        icon: Icons.search_off_outlined,
        title: 'Tudo bem por aqui',
        message: 'Nada com esses termos.',
      ),
    );

    expect(find.byIcon(Icons.search_off_outlined), findsOneWidget);
    expect(find.byIcon(Icons.spa_outlined), findsNothing);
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
