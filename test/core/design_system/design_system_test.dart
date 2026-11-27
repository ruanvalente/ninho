import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_colors.dart';
import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/core/design_system/ninho_button.dart';
import 'package:ninho/core/design_system/ninho_card.dart';
import 'package:ninho/core/design_system/ninho_progress.dart';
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

  test('tema aplica foco e estado pressed', () {
    final style = AppTheme.light().filledButtonTheme.style!;

    final focusedSide = style.side!.resolve(const {WidgetState.focused});
    expect(focusedSide, isNotNull);
    expect(focusedSide!.width, 2);
    expect(focusedSide.color, AppColors.primary);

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
      expect(dialog.titleTextStyle?.fontWeight, FontWeight.w700);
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
