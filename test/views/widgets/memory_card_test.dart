import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/memory_card_state.dart';
import 'package:ninho/models/entities/memory_pair.dart';
import 'package:ninho/views/widgets/memory_card.dart';

void main() {
  testWidgets('Carta virada anuncia posição e vira ao toque',
      (tester) async {
    var tapped = false;
    await _pumpCard(
      tester,
      const MemoryCardState(pairId: 'sol', position: 0),
      onTap: () => tapped = true,
    );

    expect(
      find.bySemanticsLabel('Carta virada para baixo, posição 1'),
      findsOneWidget,
    );
    await tester.tap(find.byType(MemoryCard));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Carta virada mostra nome e figura', (tester) async {
    await _pumpCard(
      tester,
      const MemoryCardState(pairId: 'gato', position: 3, isFaceUp: true),
    );

    expect(find.bySemanticsLabel('Gato'), findsOneWidget);
    expect(find.text('Gato'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Par encontrado anuncia e não responde ao toque',
      (tester) async {
    var tapped = false;
    await _pumpCard(
      tester,
      const MemoryCardState(pairId: 'flor', position: 5, isMatched: true),
      onTap: () => tapped = true,
    );

    expect(find.bySemanticsLabel('Par encontrado: Flor'), findsOneWidget);
    expect(find.text('Flor'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await tester.tap(find.byType(MemoryCard));
    await tester.pumpAndSettle();

    expect(tapped, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Foco visível envolve a carta', (tester) async {
    await _pumpCard(
      tester,
      const MemoryCardState(pairId: 'casa', position: 1),
    );

    await tester.tap(find.byType(MemoryCard));
    await tester.pumpAndSettle();

    expect(FocusManager.instance.primaryFocus, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Texto grande não estoura nem encolhe o alvo', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(
            textScaler: TextScaler.linear(1.4),
            size: Size(360, 640),
          ),
          child: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 120,
                height: 140,
                child: MemoryCard(
                  state: MemoryCardState(
                    pairId: 'maca',
                    position: 2,
                    isFaceUp: true,
                  ),
                  pair: MemoryPair(
                    id: 'maca',
                    label: 'Maçã',
                    assetPath: 'assets/images/memory/maca.svg',
                  ),
                  flipDuration: Duration.zero,
                  rotate: false,
                  onTap: null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Maçã'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Figura ausente não quebra a carta', (tester) async {
    await _pumpCard(
      tester,
      const MemoryCardState(pairId: 'sol', position: 0, isFaceUp: true),
      assetPath: 'assets/images/memory/inexistente.svg',
    );

    expect(find.text('Sol'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpCard(
  WidgetTester tester,
  MemoryCardState state, {
  VoidCallback? onTap,
  String? assetPath,
}) async {
  final pair = memoryPairs.firstWhere((pair) => pair.id == state.pairId);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 120,
            height: 140,
            child: MemoryCard(
              state: state,
              pair: assetPath == null
                  ? pair
                  : MemoryPair(
                      id: pair.id,
                      label: pair.label,
                      assetPath: assetPath,
                    ),
              flipDuration: Duration.zero,
              rotate: false,
              onTap: onTap,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
