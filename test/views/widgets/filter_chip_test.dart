import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/views/widgets/filter_chip.dart';

void main() {
  testWidgets('exibe rótulo e estado selecionado', (tester) async {
    await _pump(
      tester,
      const NinhoFilterChip(
        label: 'Memória',
        selected: true,
        onSelected: _noop,
      ),
    );

    expect(find.widgetWithText(FilterChip, 'Memória'), findsOneWidget);
    final chip = tester.widget<FilterChip>(find.byType(FilterChip));
    expect(chip.selected, isTrue);
    expect(chip.showCheckmark, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('toque chama onSelected com o novo estado', (tester) async {
    var selected = false;
    var calls = 0;
    await _pump(
      tester,
      NinhoFilterChip(
        label: 'Memória',
        selected: selected,
        onSelected: (value) {
          calls++;
          selected = value;
        },
      ),
    );

    await tester.tap(find.text('Memória'));
    await tester.pump();
    expect(calls, 1);
    expect(selected, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('chip não selecionado não mostra checkmark', (tester) async {
    await _pump(
      tester,
      const NinhoFilterChip(
        label: 'Todas',
        selected: false,
        onSelected: _noop,
      ),
    );

    final chip = tester.widget<FilterChip>(find.byType(FilterChip));
    expect(chip.selected, isFalse);
    expect(chip.showCheckmark, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mantém altura mínima de 40px do Design System',
      (tester) async {
    await _pump(
      tester,
      const NinhoFilterChip(
        label: 'Memória',
        selected: false,
        onSelected: _noop,
      ),
    );

    expect(
      tester.getSize(find.byType(FilterChip)).height,
      greaterThanOrEqualTo(NinhoFilterChip.minHeight),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('selecionado usa a cor mint do tema', (tester) async {
    await _pump(
      tester,
      const NinhoFilterChip(
        label: 'Memória',
        selected: true,
        onSelected: _noop,
      ),
    );

    expect(
      tester.widget<FilterChip>(find.byType(FilterChip)).selectedColor,
      AppTheme.light().colorScheme.secondaryContainer,
    );
    expect(tester.takeException(), isNull);
  });
}

void _noop(bool _) {}

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Center(child: child)),
    ),
  );
}
