import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_colors.dart';
import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/core/design_system/ninho_button.dart';
import 'package:ninho/core/design_system/ninho_card.dart';
import 'package:ninho/core/design_system/ninho_focus_ring.dart';
import 'package:ninho/core/design_system/ninho_progress.dart';
import 'package:ninho/core/design_system/ninho_selection_card.dart';
import 'package:ninho/core/design_system/ninho_text_field.dart';
import 'package:ninho/core/design_system/ninho_toggle.dart';
import 'package:ninho/core/design_system/tokens.dart';

void main() {
  testWidgets('NinhoButton executa a ação e mantém altura mínima', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      NinhoButton(label: 'Continuar', onPressed: () => taps++),
    );

    expect(find.text('Continuar'), findsOneWidget);
    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(52),
    );
    expect(
      tester
          .widget<Semantics>(find.bySemanticsLabel('Continuar'))
          .properties
          .onTap,
      isNotNull,
    );

    await tester.tap(find.text('Continuar'));
    expect(taps, 1);
  });

  for (final highContrast in [false, true]) {
    testWidgets('Botão primário tem foco de teclado visível (alto contraste: $highContrast)', (tester) async {
      final theme = AppTheme.forContrast(enabled: highContrast);
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: NinhoButton(
              label: 'Continuar',
              focusNode: focus,
              onPressed: () {},
            ),
          ),
        ),
      );

      final style = theme.filledButtonTheme.style!;
      expect(style.side!.resolve({}), BorderSide.none);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue);

      const states = {WidgetState.focused};
      final side = style.side!.resolve(states)!;
      final fill = style.backgroundColor!.resolve(states)!;
      final overlay = style.overlayColor!.resolve(states)!;
      final focusedSurface = Color.alphaBlend(overlay, fill);
      final luminance = [side.color.computeLuminance(), focusedSurface.computeLuminance()]..sort();
      expect(side.width, greaterThanOrEqualTo(2));
      expect((luminance.last + 0.05) / (luminance.first + 0.05), greaterThanOrEqualTo(3));
    });
  }

  testWidgets('NinhoButton desabilitado não executa a ação', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      NinhoButton(label: 'Continuar', onPressed: () => taps++),
    );

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNotNull);

    await _pump(tester, const NinhoButton(label: 'Continuar', onPressed: null));
    final disabled = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(disabled.onPressed, isNull);
    expect(
      tester
          .widget<Semantics>(find.bySemanticsLabel('Continuar'))
          .properties
          .onTap,
      isNull,
    );

    await tester.tap(find.text('Continuar'));
    expect(taps, 0);
  });

  testWidgets('NinhoButton em carregamento expõe rótulo semântico', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      NinhoButton(label: 'Continuar', onPressed: () => taps++, isLoading: true),
    );

    expect(find.text('Continuar'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('Carregando Continuar'), findsOneWidget);
    expect(
      tester
          .widget<Semantics>(find.bySemanticsLabel('Carregando Continuar'))
          .properties
          .onTap,
      isNull,
    );

    await tester.tap(find.text('Continuar'));
    expect(taps, 0);
  });

  testWidgets('NinhoButton secondary e ghost mantêm altura mínima', (
    tester,
  ) async {
    await _pump(
      tester,
      const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NinhoButton(
            label: 'Voltar',
            variant: NinhoButtonVariant.secondary,
            onPressed: null,
          ),
          NinhoButton(
            label: 'Pular',
            variant: NinhoButtonVariant.ghost,
            onPressed: null,
          ),
        ],
      ),
    );

    expect(find.byType(OutlinedButton), findsOneWidget);
    expect(find.byType(TextButton), findsOneWidget);
    expect(
      tester.getSize(find.byType(OutlinedButton)).height,
      greaterThanOrEqualTo(52),
    );
    expect(
      tester.getSize(find.byType(TextButton)).height,
      greaterThanOrEqualTo(52),
    );
  });

  testWidgets('NinhoTextField mostra rótulo e erro com ícone', (tester) async {
    await _pump(
      tester,
      const NinhoTextField(label: 'E-mail', errorText: 'Informe seu e-mail.'),
    );

    expect(find.text('E-mail'), findsOneWidget);
    expect(find.text('Informe seu e-mail.'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });

  testWidgets('NinhoTextField ignora erro em branco', (tester) async {
    await _pump(
      tester,
      const NinhoTextField(
        label: 'E-mail',
        helperText: 'Usaremos para entrar.',
        errorText: '   ',
      ),
    );

    expect(find.text('Usaremos para entrar.'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsNothing);
  });

  testWidgets('NinhoCard mantém o conteúdo e responde ao toque', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      NinhoCard(onTap: () => taps++, child: const Text('Atividade')),
    );

    await tester.tap(find.text('Atividade'));
    expect(taps, 1);
  });

  testWidgets('NinhoToggle alterna o valor e mantém alvo de toque', (
    tester,
  ) async {
    await _pump(tester, const _ToggleHost());

    expect(find.text('Sons'), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget);
    expect(
      tester.getSize(find.byType(SwitchListTile)).height,
      greaterThanOrEqualTo(48),
    );

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Ligado'), findsOneWidget);
  });

  testWidgets('NinhoCheckbox alterna o valor e mantém alvo de toque', (
    tester,
  ) async {
    await _pump(tester, const _CheckboxHost());

    expect(find.text('Aceito os termos'), findsOneWidget);
    expect(
      tester.getSize(find.byType(CheckboxListTile)).height,
      greaterThanOrEqualTo(48),
    );

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('Aceito'), findsOneWidget);
  });

  testWidgets('NinhoProgress expõe rótulo semântico', (tester) async {
    await _pump(
      tester,
      const NinhoProgress(semanticLabel: 'Progresso da rotina', value: 0.5),
    );

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('Progresso da rotina'), findsOneWidget);
  });

  testWidgets('NinhoButton com ícone exibe o ícone ao lado do rótulo',
      (tester) async {
    await _pump(
      tester,
      const NinhoButton(
        label: 'Continuar',
        icon: Icons.arrow_forward,
        onPressed: null,
      ),
    );

    expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('NinhoProgress anuncia a porcentagem quando há valor',
      (tester) async {
    await _pump(
      tester,
      const NinhoProgress(semanticLabel: 'Progresso da rotina', value: 0.5),
    );

    final semantics = tester.ensureSemantics();
    final node = tester.getSemantics(find.byType(LinearProgressIndicator));
    expect(node.getSemanticsData().value, '50%');

    await _pump(
      tester,
      const NinhoProgress(semanticLabel: 'Progresso da rotina'),
    );
    final indeterminate = tester.getSemantics(
      find.byType(LinearProgressIndicator),
    );
    // SemanticsData.value nunca é null: sem valor, ele é '' (a ausência de
    // porcentagem do progresso indeterminado).
    expect(indeterminate.getSemanticsData().value, isEmpty);
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator),
          )
          .value,
      isNull,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('NinhoSelectionCard exibe subtítulo e marca a seleção',
      (tester) async {
    await _pump(
      tester,
      NinhoSelectionCard(
        label: 'Sons suaves',
        subtitle: 'Sem sons altos.',
        icon: Icons.music_note_outlined,
        selected: true,
        enabled: true,
        onTap: () {},
      ),
    );

    expect(find.text('Sons suaves'), findsOneWidget);
    expect(find.text('Sem sons altos.'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(
      tester
          .widget<Semantics>(
            find.bySemanticsLabel('Sons suaves. Sem sons altos.'),
          )
          .properties
          .selected,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('NinhoSelectionCard sem seleção responde ao toque',
      (tester) async {
    var taps = 0;
    await _pump(
      tester,
      NinhoSelectionCard(
        label: 'Sons suaves',
        icon: Icons.music_note_outlined,
        selected: false,
        enabled: true,
        onTap: () => taps++,
      ),
    );

    expect(find.byIcon(Icons.check_circle), findsNothing);

    await tester.tap(find.text('Sons suaves'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('NinhoSelectionCard desabilitado não responde ao toque',
      (tester) async {
    var taps = 0;
    await _pump(
      tester,
      NinhoSelectionCard(
        label: 'Sons suaves',
        icon: Icons.music_note_outlined,
        selected: false,
        enabled: false,
        onTap: () => taps++,
      ),
    );

    await tester.tap(find.text('Sons suaves'));
    expect(taps, 0);

    final semantics = tester.widget<Semantics>(
      find.bySemanticsLabel('Sons suaves'),
    );
    expect(semantics.properties.enabled, isFalse);
    expect(semantics.properties.onTap, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('NinhoSelectionCard exclusivo anuncia escolha única',
      (tester) async {
    await _pump(
      tester,
      NinhoSelectionCard(
        label: 'Sons suaves',
        icon: Icons.music_note_outlined,
        selected: false,
        enabled: true,
        exclusive: true,
        onTap: () {},
      ),
    );

    expect(
      tester
          .widget<Semantics>(find.bySemanticsLabel('Sons suaves'))
          .properties
          .inMutuallyExclusiveGroup,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('NinhoFocusRing mostra o contorno apenas com foco',
      (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);

    await _pump(
      tester,
      Focus(
        focusNode: focusNode,
        child: NinhoFocusRing(
          focusNode: focusNode,
          child: const Text('Campo'),
        ),
      ),
    );

    expect(_ringBorderColor(tester), Colors.transparent);

    focusNode.requestFocus();
    await tester.pump();
    expect(_ringBorderColor(tester), AppTheme.light().colorScheme.primary);

    focusNode.unfocus();
    // A mudança de foco é aplicada pelo FocusManager em microtask e a
    // notificação pode atrasar até um frame; pumpAndSettle garante que o
    // anel seja lido após a reconstrução.
    await tester.pumpAndSettle();
    expect(_ringBorderColor(tester), Colors.transparent);
    expect(tester.takeException(), isNull);
  });

  test('tema aplica foco e estado pressed', () {
    final style = AppTheme.light().filledButtonTheme.style!;

    final focusedSide = style.side!.resolve(const {WidgetState.focused});
    expect(focusedSide, isNotNull);
    expect(focusedSide!.width, 2);
    expect(focusedSide.color, AppColors.onPrimary);

    final pressedOverlay = style.overlayColor!.resolve(const {
      WidgetState.pressed,
    });
    expect(pressedOverlay, isNotNull);
  });

  test('tema de diálogo usa superfícies e raio Serene Nest', () {
    for (final theme in <ThemeData>[AppTheme.light(), AppTheme.highContrast()]) {
      final dialog = theme.dialogTheme;

      expect(dialog.backgroundColor, theme.colorScheme.surfaceContainerLowest);
      expect(dialog.elevation, 0);
      final shape = dialog.shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(AppRadius.lg));
      expect(dialog.titleTextStyle?.fontWeight, FontWeight.w600);
    }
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

Color _ringBorderColor(WidgetTester tester) {
  final container = tester.widget<Container>(
    find.byWidgetPredicate(
      (widget) =>
          widget is Container && widget.foregroundDecoration is BoxDecoration,
    ),
  );
  final decoration = container.foregroundDecoration! as BoxDecoration;
  return decoration.border!.top.color;
}

class _ToggleHost extends StatefulWidget {
  const _ToggleHost();

  @override
  State<_ToggleHost> createState() => _ToggleHostState();
}

class _ToggleHostState extends State<_ToggleHost> {
  bool _value = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NinhoToggle(
          label: 'Sons',
          value: _value,
          onChanged: (value) => setState(() => _value = value),
        ),
        Text(_value ? 'Ligado' : 'Desligado'),
      ],
    );
  }
}

class _CheckboxHost extends StatefulWidget {
  const _CheckboxHost();

  @override
  State<_CheckboxHost> createState() => _CheckboxHostState();
}

class _CheckboxHostState extends State<_CheckboxHost> {
  bool _value = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NinhoCheckbox(
          label: 'Aceito os termos',
          value: _value,
          onChanged: (value) => setState(() => _value = value ?? false),
        ),
        Text(_value ? 'Aceito' : 'Não aceito'),
      ],
    );
  }
}
