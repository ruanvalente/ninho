import 'dart:math' as math;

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

  testWidgets(
      'Carta combinada usa onSecondaryContainer no rótulo em alto contraste',
      (tester) async {
    await _pumpCard(
      tester,
      const MemoryCardState(pairId: 'flor', position: 5, isMatched: true),
      highContrast: true,
    );

    final colors = AppTheme.highContrast().colorScheme;
    final label = tester.widget<Text>(find.text('Flor'));
    expect(label.style?.color, colors.onSecondaryContainer);
    expect(
      _contrastRatio(
        colors.onSecondaryContainer,
        colors.secondaryContainer,
      ),
      greaterThanOrEqualTo(4.5),
    );
    final check = tester.widget<Icon>(find.byIcon(Icons.check_rounded));
    expect(check.color, colors.onSecondaryContainer);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Carta combinada sem figura usa onSecondaryContainer no rótulo reserva em alto contraste',
      (tester) async {
    await _pumpCard(
      tester,
      const MemoryCardState(pairId: 'sol', position: 0, isMatched: true),
      highContrast: true,
      assetPath: 'assets/images/memory/inexistente.svg',
    );

    final colors = AppTheme.highContrast().colorScheme;
    final labels = tester.widgetList<Text>(find.text('Sol'));
    expect(labels, hasLength(2));
    for (final label in labels) {
      expect(label.style?.color, colors.onSecondaryContainer);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Carta virada mantém onSurface no rótulo em alto contraste',
      (tester) async {
    await _pumpCard(
      tester,
      const MemoryCardState(pairId: 'gato', position: 3, isFaceUp: true),
      highContrast: true,
    );

    final colors = AppTheme.highContrast().colorScheme;
    final label = tester.widget<Text>(find.text('Gato'));
    expect(label.style?.color, colors.onSurface);
    expect(tester.takeException(), isNull);
  });
}

/// Contraste WCAG entre a cor do texto e o fundo da carta.
double _contrastRatio(Color foreground, Color background) {
  double luminance(Color color) {
    double channel(double component) {
      return component <= 0.03928
          ? component / 12.92
          : math.pow((component + 0.055) / 1.055, 2.4).toDouble();
    }

    return 0.2126 * channel(color.r) +
        0.7152 * channel(color.g) +
        0.0722 * channel(color.b);
  }

  final lighter = math.max(luminance(foreground), luminance(background));
  final darker = math.min(luminance(foreground), luminance(background));
  return (lighter + 0.05) / (darker + 0.05);
}

Future<void> _pumpCard(
  WidgetTester tester,
  MemoryCardState state, {
  VoidCallback? onTap,
  String? assetPath,
  bool highContrast = false,
}) async {
  final pair = memoryPairs.firstWhere((pair) => pair.id == state.pairId);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.forContrast(enabled: highContrast),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(highContrast: highContrast),
        child: child!,
      ),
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
