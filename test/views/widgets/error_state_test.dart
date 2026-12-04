import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/views/widgets/error_state.dart';

void main() {
  testWidgets('exibe mensagem humana e ação de tentar novamente',
      (tester) async {
    var taps = 0;
    await _pump(
      tester,
      ErrorState(
        title: 'Não foi possível carregar agora',
        message: 'Tente novamente em instantes.',
        actionLabel: 'Tentar novamente',
        actionIcon: Icons.refresh,
        onAction: () => taps++,
      ),
    );

    expect(find.text('Não foi possível carregar agora'), findsOneWidget);
    expect(find.text('Tente novamente em instantes.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off_outlined), findsOneWidget);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.cloud_off_outlined)).color,
      AppTheme.light().colorScheme.error,
    );

    await tester.tap(find.text('Tentar novamente'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('não expõe detalhe técnico na mensagem', (tester) async {
    await _pump(
      tester,
      const ErrorState(
        title: 'Não foi possível carregar agora',
        message: 'Algo não saiu como esperado. Tente novamente em instantes.',
      ),
    );

    expect(find.textContaining('Exception'), findsNothing);
    expect(find.textContaining('StackTrace'), findsNothing);
    expect(find.textContaining('500'), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('título é cabeçalho semântico e ação tem alvo generoso',
      (tester) async {
    await _pump(
      tester,
      ErrorState(
        title: 'Não foi possível preparar a atividade',
        message: 'Tente novamente em instantes.',
        actionLabel: 'Tentar novamente',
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
}

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}
