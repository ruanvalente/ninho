import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/viewmodels/forgot_password_view_model.dart';
import 'package:ninho/views/screens/login/forgot_password_screen.dart';

void main() {
  testWidgets('Formulário de recuperação é acessível e envia o e-mail',
      (tester) async {
    final repository = _FakeResetRepository();
    final viewModel = ForgotPasswordViewModel(authRepository: repository);
    await _pump(tester, viewModel);

    expect(find.bySemanticsLabel('E-mail'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ana@example.com');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Enviar instruções'));
    await tester.pumpAndSettle();

    expect(repository.email, 'ana@example.com');
    expect(
      find.text(
        'Se houver conta com este e-mail, enviamos as instruções. Confira sua caixa de entrada.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Erro do envio é humano e não expõe detalhes técnicos',
      (tester) async {
    final viewModel = ForgotPasswordViewModel(
      authRepository: _FakeResetRepository(sent: false),
    );
    await _pump(tester, viewModel);

    await tester.enterText(find.byType(TextField), 'ana@example.com');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Enviar instruções'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Agora não foi possível enviar as instruções. Tente novamente em instantes.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets('Recuperação é rolável com texto ampliado em paisagem', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = _FakeResetRepository();
    await _pump(
      tester,
      ForgotPasswordViewModel(authRepository: repository),
      textScale: 2.4,
    );
    final input = find.byType(TextField);
    await tester.ensureVisible(input);
    await tester.enterText(input, 'ana@example.com');
    await tester.pump();
    final send = find.widgetWithText(FilledButton, 'Enviar instruções');
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pumpAndSettle();

    expect(repository.email, 'ana@example.com');
    expect(find.textContaining('Se houver conta com este e-mail'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Botão de voltar retorna ao login', (tester) async {
    final viewModel = ForgotPasswordViewModel(
      authRepository: _FakeResetRepository(),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        initialRoute: '/login',
        routes: {
          '/login': (_) => const Scaffold(body: Text('Login')),
          '/forgot-password': (_) =>
              ForgotPasswordScreen(viewModel: viewModel),
        },
      ),
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/forgot-password');
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Voltar para o login'));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
  });
}

Future<void> _pump(
  WidgetTester tester,
  ForgotPasswordViewModel viewModel, {
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      initialRoute: '/forgot-password',
      routes: {
        '/forgot-password': (_) => ForgotPasswordScreen(viewModel: viewModel),
        '/login': (_) => const Scaffold(body: Text('Login')),
      },
    ),
  );
}

class _FakeResetRepository extends AuthRepository {
  _FakeResetRepository({this.sent = true});

  final bool sent;
  String? email;

  @override
  Future<bool> sendPasswordResetEmail(String email) async {
    this.email = email;
    return sent;
  }

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async => AuthOutcome.signedIn;

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async => SignUpOutcome.created;

  @override
  Future<void> signOut() async {}
}
