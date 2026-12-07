import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/viewmodels/login_view_model.dart';
import 'package:ninho/views/screens/login/login_screen.dart';
import 'package:ninho/views/widgets/entry_illustration_panel.dart';

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets(
      'Centraliza só o título Entrar e preserva Voltar em ${platform.name}',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light().copyWith(platform: platform),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(2),
              ),
              child: child!,
            ),
            routes: {
              '/': (_) => const Scaffold(body: Text('Tela anterior')),
              '/login': (_) => LoginScreen(
                viewModel: LoginViewModel(authRepository: FakeAuthRepository()),
              ),
            },
          ),
        );
        tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/login');
        await tester.pumpAndSettle();

        final appBar = find.byType(AppBar);
        final title = find.descendant(of: appBar, matching: find.text('Entrar'));
        final back = find.descendant(of: appBar, matching: find.byType(BackButton));
        final submit = find.widgetWithText(FilledButton, 'Entrar');
        final submitLabel =
            find.descendant(of: submit, matching: find.text('Entrar'));

        void expectAlignedLabels() {
          expect(
            tester.getCenter(title).dx,
            closeTo(tester.getCenter(appBar).dx, 1),
          );
          expect(
            tester.getCenter(submitLabel).dx,
            closeTo(tester.getCenter(submit).dx, 1),
          );
          expect(tester.takeException(), isNull);
        }

        expectAlignedLabels();
        expect(tester.getRect(title).overlaps(tester.getRect(back)), isFalse);

        tester.view.physicalSize = const Size(414, 896);
        await tester.pumpAndSettle();
        expectAlignedLabels();

        await tester.tap(back);
        await tester.pumpAndSettle();
        expect(find.text('Tela anterior'), findsOneWidget);

        tester.view.physicalSize = const Size(320, 640);
        tester
            .state<NavigatorState>(find.byType(Navigator))
            .pushReplacementNamed('/login');
        await tester.pumpAndSettle();

        expect(back, findsNothing);
        expectAlignedLabels();
      },
    );
  }

  testWidgets('Login expõe campos acessíveis e ação desabilitada', (tester) async {
    final viewModel = LoginViewModel(authRepository: FakeAuthRepository());
    await _pumpLogin(tester, viewModel);

    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.bySemanticsLabel('E-mail'), findsOneWidget);
    expect(find.bySemanticsLabel('Senha'), findsOneWidget);
    final submitSemantics = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          widget.properties.label == 'Entrar' &&
          widget.properties.button == true,
    );
    expect(submitSemantics, findsOneWidget);
    expect(
      tester.widget<Semantics>(submitSemantics).properties.enabled,
      isFalse,
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('Login navega para o onboarding após entrar', (tester) async {
    final repository = FakeAuthRepository();
    final viewModel = LoginViewModel(authRepository: repository);
    await _pumpLogin(tester, viewModel);

    await tester.enterText(find.byType(TextField).at(0), 'responsavel@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'senha123');
    await tester.pump();

    expect(viewModel.canSubmit, isTrue);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(repository.calls, 1);
    expect(find.text('Onboarding'), findsOneWidget);
  });

  testWidgets('Login mostra erro humano sem detalhes técnicos', (tester) async {
    final viewModel = LoginViewModel(
      authRepository: FakeAuthRepository(outcome: AuthOutcome.invalidCredentials),
    );
    await _pumpLogin(tester, viewModel);

    await tester.enterText(find.byType(TextField).at(0), 'responsavel@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'senha123');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    const message = 'Não foi possível entrar. Confira seus dados e tente novamente.';
    expect(find.text(message), findsOneWidget);
    final liveRegion = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics && widget.properties.liveRegion == true,
    );
    expect(liveRegion, findsOneWidget);
    expect(
      find.descendant(of: liveRegion, matching: find.text(message)),
      findsOneWidget,
    );
    expect(find.textContaining('Exception'), findsNothing);
    expect(find.text('Onboarding'), findsNothing);
  });

  testWidgets('Login associa erro de validação ao campo', (tester) async {
    final viewModel = LoginViewModel(authRepository: FakeAuthRepository());
    await _pumpLogin(tester, viewModel);

    await tester.enterText(find.byType(TextField).at(0), 'sem-arroba');
    await tester.enterText(find.byType(TextField).at(1), 'senha123');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byType(TextField).at(0))
          .decoration
          ?.errorText,
      'Informe um e-mail válido.',
    );
  });

  testWidgets('Login exibe loading e desabilita a ação', (tester) async {
    final completer = Completer<AuthOutcome>();
    final viewModel = LoginViewModel(
      authRepository: PendingAuthRepository(completer),
    );
    await _pumpLogin(tester, viewModel);

    await tester.enterText(find.byType(TextField).at(0), 'responsavel@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'senha123');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(
      tester
          .widget<TextButton>(
            find.widgetWithText(TextButton, 'Esqueci minha senha'),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Criar conta'))
          .onPressed,
      isNull,
    );

    completer.complete(AuthOutcome.signedIn);
    await tester.pumpAndSettle();
    expect(find.text('Onboarding'), findsOneWidget);
  });

  testWidgets('Login permite mostrar e ocultar a senha', (tester) async {
    final viewModel = LoginViewModel(authRepository: FakeAuthRepository());
    await _pumpLogin(tester, viewModel);

    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();

    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });

  testWidgets('Ações de teclado avançam para a senha e enviam', (tester) async {
    final repository = FakeAuthRepository();
    final viewModel = LoginViewModel(authRepository: repository);
    await _pumpLogin(tester, viewModel);

    final emailField = find.byType(TextField).at(0);
    await tester.tap(emailField);
    await tester.enterText(emailField, 'responsavel@example.com');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).focusNode?.hasFocus,
      isTrue,
    );

    await tester.enterText(find.byType(TextField).at(1), 'senha123');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(repository.calls, 1);
  });

  for (final highContrast in [false, true]) {
    testWidgets(
      'Google mantém fundo branco e G colorido (alto contraste: $highContrast)',
      (tester) async {
        await _pumpLogin(
          tester,
          LoginViewModel(authRepository: FakeAuthRepository()),
          theme: AppTheme.forContrast(enabled: highContrast),
        );

        final button = find.widgetWithText(OutlinedButton, 'Entrar com Google');
        final style = tester.widget<OutlinedButton>(button).themeStyleOf(
          tester.element(button),
        )!;
        expect(style.backgroundColor!.resolve({}), Colors.white);
        final logo = tester.widget<Image>(
          find.descendant(of: button, matching: find.byType(Image)),
        );
        expect((logo.image as AssetImage).assetName, endsWith('/google-g.png'));
        expect(logo.excludeFromSemantics, isTrue);
        expect(find.bySemanticsLabel('Entrar com Google'), findsOneWidget);
      },
    );
  }

  testWidgets('Entrar com Google mostra mensagem acolhedora ao cancelar',
      (tester) async {
    final viewModel = LoginViewModel(
      authRepository: FakeAuthRepository(
        googleOutcome: AuthOutcome.cancelled,
      ),
    );
    await _pumpLogin(tester, viewModel);

    final googleButton = find.widgetWithText(OutlinedButton, 'Entrar com Google');
    expect(googleButton, findsOneWidget);
    await tester.tap(googleButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Entrada com Google cancelada. Você pode tentar novamente.'),
      findsOneWidget,
    );
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets('Links de recuperação e cadastro navegam', (tester) async {
    final viewModel = LoginViewModel(authRepository: FakeAuthRepository());
    await _pumpLogin(tester, viewModel);

    await tester.tap(find.widgetWithText(TextButton, 'Esqueci minha senha'));
    await tester.pumpAndSettle();
    expect(find.text('Recuperação'), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    final signup = find.widgetWithText(TextButton, 'Criar conta');
    await tester.ensureVisible(signup);
    await tester.tap(signup);
    await tester.pumpAndSettle();
    expect(find.text('Cadastro'), findsOneWidget);
  });

  for (final size in <Size>[
    const Size(1080, 1920),
    const Size(720, 1280),
    const Size(360, 640),
  ]) {
    testWidgets(
      'Login centraliza o formulário em ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        final viewModel = LoginViewModel(authRepository: FakeAuthRepository());
        await _pumpLoginAtSize(tester, viewModel, size);

        final viewportCenterX =
            tester.view.physicalSize.width / tester.view.devicePixelRatio / 2;
        final headlineRect = tester.getRect(
          find.text('Que bom ter você de volta.'),
        );
        final lastActionRect = tester.getRect(
          find.widgetWithText(TextButton, 'Criar conta'),
        );
        final hero = tester.getRect(find.byType(EntryIllustrationPanel));

        expect(headlineRect.center.dx, closeTo(viewportCenterX, 1));
        expect(lastActionRect.center.dx, closeTo(viewportCenterX, 1));
        expect(headlineRect.top, greaterThan(hero.bottom));
        expect(headlineRect.width, lessThanOrEqualTo(480));
        expect(tester.takeException(), isNull);
      },
    );
  }


  testWidgets('Login separa as ações em tela estreita com texto ampliado', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpLoginAtSize(
      tester,
      LoginViewModel(authRepository: FakeAuthRepository()),
      const Size(320, 640),
    );

    final actions = [
      find.widgetWithText(TextButton, 'Esqueci minha senha'),
      find.widgetWithText(FilledButton, 'Entrar'),
      find.widgetWithText(OutlinedButton, 'Entrar com Google'),
      find.widgetWithText(TextButton, 'Criar conta'),
    ];
    for (var i = 1; i < actions.length; i++) {
      expect(
        tester.getTopLeft(actions[i]).dy - tester.getBottomLeft(actions[i - 1]).dy,
        greaterThanOrEqualTo(12),
      );
    }
    await tester.ensureVisible(actions.last);
    await tester.pumpAndSettle();
    expect(actions.last.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login permanece rolável quando o conteúdo não cabe', (tester) async {
    final viewModel = LoginViewModel(authRepository: FakeAuthRepository());
    await _pumpLoginAtSize(tester, viewModel, const Size(360, 360));

    final scrollableFinder = find.ancestor(
      of: find.text('Que bom ter você de volta.'),
      matching: find.byType(Scrollable),
    );
    final scrollable = tester.widget<Scrollable>(scrollableFinder);
    expect(scrollable.controller!.position.maxScrollExtent, greaterThan(0));

    await tester.scrollUntilVisible(
      find.widgetWithText(TextButton, 'Criar conta'),
      100,
      scrollable: scrollableFinder,
    );

    expect(find.widgetWithText(TextButton, 'Criar conta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpLoginAtSize(
  WidgetTester tester,
  LoginViewModel viewModel,
  Size size,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await _pumpLogin(tester, viewModel);
}

Future<void> _pumpLogin(
  WidgetTester tester,
  LoginViewModel viewModel, {
  ThemeData? theme,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.light(),
      initialRoute: '/login',
      routes: {
        '/login': (_) => LoginScreen(viewModel: viewModel),
        '/onboarding': (_) => const Scaffold(body: Text('Onboarding')),
        '/forgot-password': (_) => const Scaffold(body: Text('Recuperação')),
        '/signup': (_) => const Scaffold(body: Text('Cadastro')),
      },
    ),
  );
}

class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({
    this.outcome = AuthOutcome.signedIn,
    this.googleOutcome = AuthOutcome.signedIn,
  });

  final AuthOutcome outcome;
  final AuthOutcome googleOutcome;
  int calls = 0;

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async {
    calls++;
    return outcome;
  }

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    return SignUpOutcome.created;
  }

  @override
  bool get isSignedIn => false;

  @override
  Future<AuthOutcome> signInWithGoogle() async => googleOutcome;

  @override
  Future<bool> sendPasswordResetEmail(String email) async => false;

  @override
  Future<DeleteAccountOutcome> deleteAccount() async =>
      DeleteAccountOutcome.unavailable;

  @override
  Future<void> signOut() async {}
}

class PendingAuthRepository extends AuthRepository {
  const PendingAuthRepository(this.completer);

  final Completer<AuthOutcome> completer;

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) => completer.future;

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    return SignUpOutcome.created;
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
