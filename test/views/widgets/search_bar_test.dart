import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/views/widgets/search_bar.dart';

void main() {
  testWidgets('digitar chama onChanged e mostra o botão de limpar',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final queries = <String>[];

    await _pump(
      tester,
      NinhoSearchBar(
        controller: controller,
        label: 'Buscar atividades',
        hintText: 'Busque por nome ou categoria',
        onChanged: queries.add,
        onClear: () {},
      ),
    );

    expect(find.text('Buscar atividades'), findsOneWidget);
    expect(find.byIcon(Icons.search_outlined), findsOneWidget);
    expect(find.byTooltip('Limpar busca'), findsNothing);

    await tester.enterText(find.byType(TextField), 'memória');
    await tester.pump();
    expect(queries, <String>['memória']);
    expect(find.byTooltip('Limpar busca'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('limpar chama onClear', (tester) async {
    final controller = TextEditingController(text: 'memória');
    addTearDown(controller.dispose);
    var clears = 0;

    await _pump(
      tester,
      NinhoSearchBar(
        controller: controller,
        label: 'Buscar atividades',
        onChanged: (_) {},
        onClear: () {
          clears++;
          controller.clear();
        },
      ),
    );

    expect(find.byTooltip('Limpar busca'), findsOneWidget);
    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pump();
    expect(clears, 1);
    expect(controller.text, isEmpty);
    expect(find.byTooltip('Limpar busca'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('campo desabilitado não aceita texto', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await _pump(
      tester,
      NinhoSearchBar(
        controller: controller,
        label: 'Buscar atividades',
        enabled: false,
        onChanged: (_) {},
        onClear: () {},
      ),
    );

    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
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
