import 'dart:async';

import 'package:flutter/rendering.dart';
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

const String _termsLabel =
    'Li e concordo com os termos de uso e a política de privacidade.';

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
    expect(find.text(_termsLabel), findsOneWidget);
    expect(find.text('Campo obrigatório.'), findsOneWidget);
    // Os links são spans com reconhecedor de toque: o parágrafo expõe um
    // nó de semântica por span, sem rótulo mesclado com a frase inteira.
    // A frase completa é a concatenação dos rótulos dos spans, na ordem —
    // e os links aparecem como nós próprios, acionáveis pelo leitor de tela.
    expect(
      _consentSemanticsLabels(tester),
      <String>[
        'Campo obrigatório.',
        'Li e concordo com os ',
        'termos de uso',
        ' e a ',
        'política de privacidade',
        '.',
      ],
    );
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
    expect(tester.widget<Semantics>(submit).properties.enabled, isTrue);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });

  test('Tema mantém foco visível no checkbox e no botão primário', () {
    final theme = AppTheme.light();
    final states = <WidgetState>{WidgetState.focused};

    final checkboxSide =
        (theme.checkboxTheme.side as WidgetStateProperty<BorderSide?>)
            .resolve(states);
    expect(checkboxSide?.color, AppColors.primary);
    expect(checkboxSide?.width, 2);

    final buttonSide = theme.filledButtonTheme.style?.side?.resolve(states);
    expect(buttonSide?.color, AppColors.primary);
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

    await tester.enterText(find.byType(TextField).at(1), 'sem-arroba');
    await tester.enterText(find.byType(TextField).at(2), 'curta');
    await tester.enterText(find.byType(TextField).at(3), 'outra');
    await tester.pump();
    await _tapSubmit(tester);
    await tester.pumpAndSettle();

    expect(repository.calls, 0);
    expect(find.text('Informe seu nome.'), findsOneWidget);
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
      tester.widget<TextField>(find.byType(TextField).at(0)).decoration?.errorText,
      'Informe seu nome.',
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).decoration?.errorText,
      'Informe um e-mail válido.',
    );
    expect(find.text('Onboarding'), findsNothing);
  });

  testWidgets('Consentimento é obrigatório e exibe erro acessível',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpSignUp(tester, viewModel);

    await _fillValidForm(tester);
    await _tapSubmit(tester);
    await tester.pumpAndSettle();

    const message =
        'Confirme que leu e concorda com os termos e a política de privacidade.';
    expect(find.text(message), findsOneWidget);
    final liveRegion = find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.liveRegion == true,
    );
    expect(
      find.descendant(of: liveRegion, matching: find.text(message)),
      findsOneWidget,
    );
    expect(find.textContaining('Exception'), findsNothing);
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
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Link dos termos abre o documento dentro do app',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpSignUp(tester, viewModel);

    await _tapConsentLink(tester, 'termos de uso');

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

    await _tapConsentLink(tester, 'política de privacidade');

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

/// Rótulos dos nós de semântica do consentimento, na ordem em que o
/// leitor de tela os anuncia.
///
/// Os links são spans com reconhecedor de toque dentro de um [Text.rich]:
/// o parágrafo é mesclado no nó do [CheckboxListTile], então
/// [WidgetTester.getSemantics] devolve o nó mesclado — cujos descendentes
/// são o subtítulo 'Campo obrigatório.' e um nó por span, sem rótulo
/// mesclado com a frase inteira.
List<String> _consentSemanticsLabels(WidgetTester tester) {
  final merged = tester.getSemantics(find.text(_termsLabel));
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

/// Toca no link do documento legal dentro da frase de consentimento.
///
/// O link é um [TextSpan] com reconhecedor de toque dentro de um
/// [Text.rich]: o nó de semântica do span não tem elemento próprio, então
/// [Finder.bySemanticsLabel] não o enxerga. Localiza-se o primeiro
/// fragmento de linha do span no parágrafo e toca-se no centro dele — o
/// retângulo único de semântica de um span quebrado em duas linhas tem o
/// centro fora do texto.
Future<void> _tapConsentLink(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(_termsLabel));
  await tester.pumpAndSettle();
  final paragraph =
      tester.renderObject<RenderParagraph>(find.text(_termsLabel));
  final start = _termsLabel.indexOf(label);
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: start, extentOffset: start + label.length),
  );
  expect(boxes, isNotEmpty, reason: 'Link "$label" não encontrado');
  await tester.tapAt(paragraph.localToGlobal(boxes.first.toRect().center));
  await tester.pumpAndSettle();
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

Future<void> _pumpSignUp(WidgetTester tester, SignUpViewModel viewModel) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      initialRoute: '/signup',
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

class _FakeSignUpRepository implements AuthRepository {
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
