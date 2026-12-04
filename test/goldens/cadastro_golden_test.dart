import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/models/legal_documents.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/viewmodels/sign_up_view_model.dart';
import 'package:ninho/views/screens/legal/legal_document_screen.dart';
import 'package:ninho/views/screens/signup/sign_up_screen.dart';

import 'golden_test_helper.dart';

void main() {
  testWidgets('Golden: Cadastro inicial', (tester) async {
    final viewModel = SignUpViewModel(authRepository: _FakeAuthRepository());

    await pumpGoldenApp(
      tester,
      initialRoute: '/signup',
      routes: _routes(viewModel),
    );

    expect(find.text('Vamos começar com o básico.'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(4));
    expect(find.text('Criar conta'), findsWidgets);
    expect(
      find.text(
        'Li e concordo com os termos de uso e a política de privacidade.',
      ),
      findsOneWidget,
    );
    await captureGolden(tester, 'cadastro_inicial.png');
    expect(tester.takeException(), isNull);
  });
}

Map<String, WidgetBuilder> _routes(SignUpViewModel viewModel) {
  return <String, WidgetBuilder>{
    '/signup': (_) => SignUpScreen(viewModel: viewModel),
    '/onboarding': (_) => const Scaffold(body: Text('Onboarding')),
    '/login': (_) => const Scaffold(body: Text('Login')),
    '/termos-de-uso': (_) => LegalDocumentScreen(document: termsOfUse),
    '/politica-de-privacidade': (_) =>
        LegalDocumentScreen(document: privacyPolicy),
  };
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async =>
      AuthOutcome.signedIn;

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
  }) async =>
      SignUpOutcome.created;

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
