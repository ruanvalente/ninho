import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/app/theme/app_colors.dart';
import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/legal_documents.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/viewmodels/sign_up_view_model.dart';
import 'package:ninho/views/screens/legal/legal_document_screen.dart';
import 'package:ninho/views/screens/signup/sign_up_screen.dart';

void main() {
  testWidgets('Cadastro expõe campos, consentimento e ação de envio',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpSignUp(tester, viewModel);

    expect(find.byType(TextField), findsNWidgets(4));
    for (final label in <String>[
      'Nome',
      'E-mail',
      'Senha',
      'Confirmar senha',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    expect(find.textContaining('Li e concordo com os '), findsOneWidget);
    expect(find.textContaining(' e a '), findsOneWidget);
    expect(
      find.widgetWithText(TextButton, 'termos de uso'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(TextButton, 'política de privacidade'),
      findsOneWidget,
    );
    expect(find.text('Campo obrigatório.'), findsOneWidget);
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isFalse,
    );
    final submit = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.label == 'Criar conta' &&
          widget.properties.button == true,
    );
    expect(submit, findsOneWidget);
    expect(tester.widget<Semantics>(submit).properties.enabled, isFalse);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  test(
      'Tema mantém foco visível no checkbox, no botão primário e nos links de consentimento',
      () {
    final theme = AppTheme.light();
    final states = <WidgetState>{WidgetState.focused};

    final checkboxSide =
        (theme.checkboxTheme.side as WidgetStateProperty<BorderSide?>)
            .resolve(states);
    expect(checkboxSide?.color, AppColors.primary);
    expect(checkboxSide?.width, 2);

    final buttonSide = theme.filledButtonTheme.style?.side?.resolve(states);
    expect(buttonSide?.color, AppColors.onPrimary);

    final textButtonSide = theme.textButtonTheme.style?.side?.resolve(states);
    expect(textButtonSide?.color, AppColors.primary);
    expect(textButtonSide?.width, 2);
    expect(
      theme.textButtonTheme.style?.overlayColor?.resolve(states),
      AppColors.primary.withValues(alpha: 0.12),
    );
  });

  testWidgets('Tab alcança checkbox, termos e política nessa ordem',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpSignUp(tester, viewModel);

    await tester.tap(find.byType(TextField).at(3));
    await tester.pump();
    final stops = <String>[];
    for (var i = 0; i < 12; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final stop = _focusedStop(tester);
      if (stop != null && (stops.isEmpty || stops.last != stop)) {
        stops.add(stop);
      }
    }
    expect(stops, contains('checkbox'), reason: 'Paradas: $stops');
    expect(stops, contains('termos de uso'), reason: 'Paradas: $stops');
    expect(stops, contains('política de privacidade'),
        reason: 'Paradas: $stops');
    expect(
      stops.indexOf('checkbox'),
      lessThan(stops.indexOf('termos de uso')),
    );
    expect(
      stops.indexOf('termos de uso'),
      lessThan(stops.indexOf('política de privacidade')),
    );
  });

  testWidgets('Enter abre os termos e Espaço abre a política',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpSignUp(tester, viewModel);

    await _tabToLink(tester, 'termos de uso');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.text('Termos de uso'), findsWidgets);
    expect(find.text('1. O que é o Ninho'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _tabToLink(tester, 'política de privacidade');
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();

    expect(find.text('Política de privacidade'), findsWidgets);
    expect(find.text('1. Quais dados coletamos'), findsOneWidget);
  });

  testWidgets('Ativar um link não altera o consentimento', (tester) async {
    final viewModel = _makeViewModel();
    await _pumpSignUp(tester, viewModel);

    for (final link in <(String, String)>[
      ('termos de uso', 'Termos de uso'),
      ('política de privacidade', 'Política de privacidade'),
    ]) {
      for (final checked in <bool>[false, true]) {
        if (checked != viewModel.acceptedTerms) {
          await _tapTerms(tester);
        }
        expect(viewModel.acceptedTerms, checked);

        await tester.ensureVisible(
          find.widgetWithText(TextButton, link.$1),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TextButton, link.$1));
        await tester.pumpAndSettle();
        expect(find.text(link.$2), findsWidgets);
        expect(viewModel.acceptedTerms, checked,
            reason: 'toque em ${link.$1} com checkbox $checked');
        await tester.pageBack();
        await tester.pumpAndSettle();

        final key = link.$1 == 'termos de uso'
            ? LogicalKeyboardKey.enter
            : LogicalKeyboardKey.space;
        await _tabToLink(tester, link.$1);
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(find.text(link.$2), findsWidgets);
        expect(viewModel.acceptedTerms, checked,
            reason: 'teclado em ${link.$1} com checkbox $checked');
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('Links recebem foco com o contorno do tema', (tester) async {
    final viewModel = _makeViewModel();
    await _pumpSignUp(tester, viewModel);
    final theme = AppTheme.light();

    for (final label in <String>['termos de uso', 'política de privacidade']) {
      final button =
          tester.widget<TextButton>(find.widgetWithText(TextButton, label));
      // O estilo efetivo é a mesclagem do tema com o estilo local: o
      // contorno de foco (borda 2 px primária) e o overlay de foco vêm do
      // tema, pois o estilo local não define `side`.
      final effectiveStyle = theme.textButtonTheme.style?.merge(button.style);
      final focusedSide =
          effectiveStyle?.side?.resolve(<WidgetState>{WidgetState.focused});
      expect(focusedSide?.color, AppColors.primary);
      expect(focusedSide?.width, 2);
      final focusedOverlay = effectiveStyle?.overlayColor
          ?.resolve(<WidgetState>{WidgetState.focused});
      expect(focusedOverlay, isNotNull);
      expect(focusedOverlay?.r, AppColors.primary.r);
      expect(focusedOverlay?.g, AppColors.primary.g);
      expect(focusedOverlay?.b, AppColors.primary.b);
      expect(focusedOverlay?.a, greaterThan(0));

      await _tabToLink(tester, label);
      expect(_focusedLinkLabel(tester), label);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Links usam a mesma tipografia dos fragmentos da frase',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpSignUp(tester, viewModel);

    final paragraph = tester.renderObject<RenderParagraph>(
      find.textContaining('Li e concordo com os '),
    );
    final linkParagraph = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.widgetWithText(TextButton, 'termos de uso'),
        matching: find.byType(Text),
      ),
    );
    final fragmentStyle = paragraph.text.style;
    final linkStyle = linkParagraph.text.style;
    expect(fragmentStyle, isNotNull);
    expect(linkStyle?.fontSize, fragmentStyle?.fontSize);
    expect(linkStyle?.height, fragmentStyle?.height);
    expect(linkStyle?.fontWeight, fragmentStyle?.fontWeight);
    expect(linkStyle?.fontFamily, fragmentStyle?.fontFamily);
  });

  testWidgets('Consentimento anuncia frase na ordem com links acionáveis',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpSignUp(tester, viewModel);

    expect(
      _consentSemanticsLabels(tester),
      <String>[
        _consentMergedLabel,
        'termos de uso',
        'política de privacidade',
      ],
    );
    expect(
      _consentSemanticsButtons(tester),
      <String>['termos de uso', 'política de privacidade'],
    );
  });

  testWidgets('Cadastro válido navega para o onboarding', (tester) async {
    // O cadastro com sucesso registra o consentimento via
    // SharedPreferences: sem os valores mockados, o canal não tem
    // resposta no teste e o cadastro nunca sai do loading.
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final repository = _FakeSignUpRepository();
    final viewModel = _makeViewModel(repository: repository);
    await _pumpSignUp(tester, viewModel);

    await _fillValidForm(tester);
    await _tapTerms(tester);
    await tester.pump();

    expect(viewModel.canSubmit, isTrue);
    await _tapSubmit(tester);
    await tester.pumpAndSettle();

    expect(repository.calls, 1);
    expect(find.text('Onboarding'), findsOneWidget);
  });

  testWidgets('Validação associa mensagens humanas aos campos', (tester) async {
    final repository = _FakeSignUpRepository();
    final viewModel = _makeViewModel(repository: repository);
    await _pumpSignUp(tester, viewModel);

    await tester.enterText(find.byType(TextField).at(0), 'Ana');
    await tester.enterText(find.byType(TextField).at(1), 'sem-arroba');
    await tester.enterText(find.byType(TextField).at(2), 'curta');
    await tester.enterText(find.byType(TextField).at(3), 'outra');
    await _tapTerms(tester);
    await _tapSubmit(tester);
    await tester.pumpAndSettle();

    expect(repository.calls, 0);
    expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    expect(
      find.text('Use uma senha com pelo menos 8 caracteres.'),
      findsOneWidget,
    );
    expect(find.text('As senhas não coincidem.'), findsOneWidget);
    expect(find.text('Revise os campos destacados.'), findsOneWidget);
    final liveRegion = find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.liveRegion == true,
    );
    expect(
      find.descendant(
        of: liveRegion,
        matching: find.text('Revise os campos destacados.'),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).decoration?.errorText,
      'Informe um e-mail válido.',
    );
    expect(find.text('Onboarding'), findsNothing);
  });


  testWidgets('Cadastro separa as ações em tela estreita com texto ampliado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pumpSignUp(tester, _makeViewModel(), textScale: 2);

    final signup = find.widgetWithText(FilledButton, 'Criar conta');
    final login = find.widgetWithText(TextButton, 'Já tenho uma conta');
    expect(
      tester.getTopLeft(login).dy - tester.getBottomLeft(signup).dy,
      greaterThanOrEqualTo(12),
    );
    await tester.ensureVisible(login);
    await tester.pumpAndSettle();
    expect(login.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Criar conta só habilita com campos preenchidos e aceite', (
    tester,
  ) async {
    final repository = _FakeSignUpRepository();
    final viewModel = _makeViewModel(repository: repository);
    await _pumpSignUp(tester, viewModel);
    final submit = find.widgetWithText(FilledButton, 'Criar conta');

    await _tapTerms(tester);
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    await _tapTerms(tester);
    await _fillValidForm(tester);
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    expect(find.text('Campo obrigatório.'), findsOneWidget);
    expect(repository.calls, 0);

    await _tapTerms(tester);
    expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);

    await _tapTerms(tester);
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    expect(repository.calls, 0);
    expect(find.text('Onboarding'), findsNothing);
  });

  testWidgets('Erro do repositório é humano e sem detalhes técnicos',
      (tester) async {
    final viewModel = _makeViewModel(
      repository: _FakeSignUpRepository(
        outcome: SignUpOutcome.emailAlreadyInUse,
      ),
    );
    await _pumpSignUp(tester, viewModel);

    await _fillValidForm(tester);
    await _tapTerms(tester);
    await tester.pump();
    await _tapSubmit(tester);
    await tester.pumpAndSettle();

    const message = 'Já existe uma conta com este e-mail.';
    expect(find.text(message), findsNWidgets(2));
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).decoration?.errorText,
      message,
    );
    final liveRegion = find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.liveRegion == true,
    );
    expect(liveRegion, findsOneWidget);
    expect(
      find.descendant(of: liveRegion, matching: find.text(message)),
      findsOneWidget,
    );
    expect(find.textContaining('Exception'), findsNothing);
    expect(find.text('Onboarding'), findsNothing);
  });

  testWidgets('Loading desabilita envio e consentimento', (tester) async {
    // Ver comentário no teste 'Cadastro válido navega para o onboarding'.
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final completer = Completer<SignUpOutcome>();
    final viewModel = _makeViewModel(
      repository: _FakeSignUpRepository(completer: completer),
    );
    await _pumpSignUp(tester, viewModel);

    await _fillValidForm(tester);
    await _tapTerms(tester);
    await _tapSubmit(tester, settle: false);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).onChanged,
      isNull,
    );

    completer.complete(SignUpOutcome.created);
    await tester.pumpAndSettle();
    expect(find.text('Onboarding'), findsOneWidget);
  });

  testWidgets('Alterna visibilidade das duas senhas', (tester) async {
    final viewModel = _makeViewModel();
    await _pumpSignUp(tester, viewModel);

    expect(find.byIcon(Icons.visibility_outlined), findsNWidgets(2));
    await tester.tap(find.byTooltip('Mostrar senha'));
    await tester.tap(find.byTooltip('Mostrar confirmação de senha'));
    await tester.pump();

    expect(find.byIcon(Icons.visibility_off_outlined), findsNWidgets(2));
    expect(viewModel.obscurePassword, isFalse);
    expect(viewModel.obscureConfirmPassword, isFalse);
  });

  testWidgets('Ação de voltar retorna ao login', (tester) async {
    final viewModel = _makeViewModel();
    await _pumpSignUp(tester, viewModel);

    await tester.ensureVisible(
      find.widgetWithText(TextButton, 'Já tenho uma conta'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Já tenho uma conta'));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
  });

  for (final size in <Size>[
    const Size(1080, 1920),
    const Size(720, 1280),
    const Size(360, 640),
  ]) {
    testWidgets(
      'Cadastro centraliza o formulário horizontalmente em ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        final viewModel = _makeViewModel();
        await _pumpSignUpAtSize(tester, viewModel, size);

        final viewportCenterX =
            tester.view.physicalSize.width / tester.view.devicePixelRatio / 2;
        final headlineRect = tester.getRect(
          find.text('Vamos começar com o básico.'),
        );
        final formRect = tester.getRect(
          find.ancestor(
            of: find.text('Vamos começar com o básico.'),
            matching: find.byType(ConstrainedBox),
          ).first,
        );
        expect(headlineRect.center.dx, closeTo(viewportCenterX, 1));
        expect(formRect.center.dx, closeTo(viewportCenterX, 1));
        expect(formRect.width, lessThanOrEqualTo(480));
        expect(
          find.widgetWithText(TextButton, 'termos de uso'),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(TextButton, 'política de privacidade'),
          findsOneWidget,
        );
        await tester.ensureVisible(
          find.widgetWithText(TextButton, 'política de privacidade'),
        );
        await tester.pumpAndSettle();
        final linkRect = tester.getRect(
          find.widgetWithText(TextButton, 'política de privacidade'),
        );
        expect(linkRect.width, greaterThan(0));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Cadastro alcança o aceite e seus links com texto ampliado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final model = _makeViewModel();
    await _pumpSignUp(tester, model, textScale: 2);
    final privacy = find.widgetWithText(TextButton, 'política de privacidade');
    await tester.ensureVisible(privacy);
    await tester.pumpAndSettle();
    await tester.tap(privacy);
    await tester.pumpAndSettle();
    expect(find.text('Política de privacidade'), findsWidgets);
    expect(model.acceptedTerms, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Link dos termos abre o documento dentro do app',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpSignUp(tester, viewModel);

    await tester.ensureVisible(
      find.widgetWithText(TextButton, 'termos de uso'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'termos de uso'));
    await tester.pumpAndSettle();

    expect(find.text('Termos de uso'), findsWidgets);
    expect(find.text('1. O que é o Ninho'), findsOneWidget);
    expect(find.text('Versão 1.0 · Atualizado em 4 de dezembro de 2026'),
        findsOneWidget);
    expect(find.textContaining('Minuta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Link da política abre o documento dentro do app',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpSignUp(tester, viewModel);

    await tester.ensureVisible(
      find.widgetWithText(TextButton, 'política de privacidade'),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(TextButton, 'política de privacidade'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Política de privacidade'), findsWidgets);
    expect(find.text('1. Quais dados coletamos'), findsOneWidget);
    expect(find.textContaining('Minuta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cadastro permanece rolável quando o conteúdo não cabe',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpSignUpAtSize(tester, viewModel, const Size(360, 360));

    final scrollable = find.ancestor(
      of: find.text('Vamos começar com o básico.'),
      matching: find.byType(SingleChildScrollView),
    );
    expect(scrollable, findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Criar conta'));
    await tester.pumpAndSettle();

    expect(find.text('Criar conta'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}

Future<void> _fillValidForm(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).at(0), 'Ana');
  await tester.enterText(find.byType(TextField).at(1), 'ana@example.com');
  await tester.enterText(find.byType(TextField).at(2), 'senhaSegura123');
  await tester.enterText(find.byType(TextField).at(3), 'senhaSegura123');
  await tester.pump();
}

Future<void> _tapTerms(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(Checkbox));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(Checkbox));
  await tester.pump();
}

Future<void> _tapSubmit(WidgetTester tester, {bool settle = true}) async {
  await tester.ensureVisible(find.widgetWithText(FilledButton, 'Criar conta'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Criar conta'));
  await tester.pump();
  if (settle) await tester.pumpAndSettle();
}

/// Rótulo do nó mesclado do consentimento, na ordem em que o leitor de
/// tela o anuncia: os fragmentos de texto puro e o subtítulo são
/// concatenados com quebras de linha, e os dois links são nós próprios
/// acionáveis, na ordem da frase.
const String _consentMergedLabel =
    'Li e concordo com os \n e a \n.\nCampo obrigatório.';

/// Rótulos dos nós de semântica do consentimento, na ordem em que o
/// leitor de tela os anuncia: o nó mesclado do [CheckboxListTile] e, como
/// filhos, os dois links como botões.
List<String> _consentSemanticsLabels(WidgetTester tester) {
  final merged = tester.getSemantics(
    find.bySemanticsLabel(_consentMergedLabel),
  );
  final labels = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(merged);
  return labels;
}

/// Rótulos dos links de consentimento que o leitor de tela anuncia como
/// botões acionáveis, na ordem da frase.
List<String> _consentSemanticsButtons(WidgetTester tester) {
  final merged = tester.getSemantics(
    find.bySemanticsLabel(_consentMergedLabel),
  );
  final buttons = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty && node.flagsCollection.isButton) {
      buttons.add(node.label);
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(merged);
  return buttons;
}

/// Leva o foco por Tab até o link de consentimento com o [label] dado.
Future<void> _tabToLink(WidgetTester tester, String label) async {
  await tester.tap(find.byType(TextField).at(3));
  await tester.pump();
  for (var i = 0; i < 15; i++) {
    if (_focusedLinkLabel(tester) == label) return;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
  }
  fail('foco não chegou ao link "$label" via Tab');
}

/// Rótulo do link de consentimento focado, ou nulo se o foco estiver
/// noutro controle.
String? _focusedLinkLabel(WidgetTester tester) {
  final focused = FocusManager.instance.primaryFocus;
  if (focused == null) return null;
  final button = focused.context?.findAncestorWidgetOfExactType<TextButton>();
  if (button == null) return null;
  final child = button.child;
  return child is Text ? child.data : null;
}

/// Identificação do controle focado, para assertar a ordem de tabulação.
String? _focusedStop(WidgetTester tester) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  final button = context.findAncestorWidgetOfExactType<TextButton>();
  if (button != null) {
    final child = button.child;
    return child is Text ? child.data : 'TextButton';
  }
  if (context.findAncestorWidgetOfExactType<Checkbox>() != null) {
    return 'checkbox';
  }
  if (context.findAncestorWidgetOfExactType<CheckboxListTile>() != null) {
    // O foco do tile é o controle do checkbox: o ListTile envolve o
    // checkbox e o título num único InkWell focalizável.
    return 'checkbox';
  }
  final textField = context.findAncestorWidgetOfExactType<TextField>();
  if (textField != null) return textField.decoration?.labelText;
  final filledButton = context.findAncestorWidgetOfExactType<FilledButton>();
  if (filledButton != null) {
    final child = filledButton.child;
    return child is Text ? child.data : 'FilledButton';
  }
  final iconButton = context.findAncestorWidgetOfExactType<IconButton>();
  if (iconButton != null) return iconButton.tooltip;
  return null;
}

SignUpViewModel _makeViewModel({AuthRepository? repository}) {
  return SignUpViewModel(
    authRepository: repository ?? _FakeSignUpRepository(),
  );
}

Future<void> _pumpSignUpAtSize(
  WidgetTester tester,
  SignUpViewModel viewModel,
  Size size,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await _pumpSignUp(tester, viewModel);
}

Future<void> _pumpSignUp(WidgetTester tester, SignUpViewModel viewModel, {double textScale = 1}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      initialRoute: '/signup',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      routes: {
        '/signup': (_) => SignUpScreen(viewModel: viewModel),
        '/onboarding': (_) => const Scaffold(body: Text('Onboarding')),
        '/login': (_) => const Scaffold(body: Text('Login')),
        '/termos-de-uso': (_) =>
            LegalDocumentScreen(document: termsOfUse),
        '/politica-de-privacidade': (_) =>
            LegalDocumentScreen(document: privacyPolicy),
      },
    ),
  );
}

class _FakeSignUpRepository extends AuthRepository {
  _FakeSignUpRepository({
    this.outcome = SignUpOutcome.created,
    this.completer,
  });

  final SignUpOutcome outcome;
  final Completer<SignUpOutcome>? completer;
  int calls = 0;

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async {
    return AuthOutcome.signedIn;
  }

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    calls += 1;
    return completer?.future ?? outcome;
  }

  @override
  bool get isSignedIn => false;

  @override
  Future<AuthOutcome> signInWithGoogle() async => AuthOutcome.unavailable;

  @override
  Future<bool> sendPasswordResetEmail(String email) async => false;

  @override
  Future<DeleteAccountOutcome> deleteAccount() async =>
      DeleteAccountOutcome.unavailable;

  @override
  Future<void> signOut() async {}
}
