import 'dart:async';
import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/app/app.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/consent_record.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/consent_repository.dart';
import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';

void main() {
  testWidgets(
    'Cadastro: link abre os termos, aceite registra consentimento com versão e data',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final authRepository = _RecordingAuthRepository(signedIn: false);
      final preferencesViewModel = SensoryPreferencesViewModel(
        repository: _FakeSensoryPreferencesRepository(),
      );
      addTearDown(preferencesViewModel.dispose);
      await preferencesViewModel.load();

      await tester.pumpWidget(
        NinhoApp(
          startupRepository: _PendingStartupRepository(),
          authRepository: authRepository,
          onboardingRepository: _FakeOnboardingRepository(),
          childProfileRepository: _FakeChildProfileRepository(),
          sensoryPreferencesViewModel: preferencesViewModel,
        ),
      );
      await tester.pump(const Duration(milliseconds: 1));

      final navigator =
          tester.state<NavigatorState>(find.byType(Navigator).first);
      navigator.pushNamed('/signup');
      await tester.pumpAndSettle();

      await _tapConsentLink(tester, 'termos de uso');

      expect(find.text('1. O que é o Ninho'), findsOneWidget);
      expect(find.textContaining('Minuta'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Vamos começar com o básico.'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'Ana');
      await tester.enterText(find.byType(TextField).at(1), 'ana@example.com');
      await tester.enterText(find.byType(TextField).at(2), 'senhaSegura123');
      await tester.enterText(find.byType(TextField).at(3), 'senhaSegura123');
      await tester.pump();
      await tester.ensureVisible(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Criar conta'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Criar conta'));
      await tester.pumpAndSettle();

      expect(authRepository.signUpCalls, 1);
      expect(find.text('Vamos começar com o básico.'), findsNothing);

      final consent =
          await const DefaultConsentRepository().getConsent();
      expect(consent, isNotNull);
      expect(consent!.termsVersion, '1.0');
      expect(consent.privacyVersion, '1.0');
      expect(consent.acceptedAt, isNotNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Perfil: documentos legíveis, exclusão de dados e exclusão de conta',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'child_profile': jsonEncode(
          ChildProfile(
            id: 'perfil-1',
            name: 'Luna',
            createdAt: DateTime.utc(2026, 11, 25),
            updatedAt: DateTime.utc(2026, 11, 25),
          ).toJson(),
        ),
        'routine': '{"routine":null}',
        'consent_record': jsonEncode(
          ConsentRecord(
            termsVersion: '1.0',
            privacyVersion: '1.0',
            acceptedAt: DateTime.utc(2026, 12, 4),
          ).toJson(),
        ),
        'onboarding_completed': true,
        'sensory_preferences': '{"sounds":true}',
      });
      final authRepository = _RecordingAuthRepository(signedIn: true);
      final preferencesViewModel = SensoryPreferencesViewModel(
        repository: _FakeSensoryPreferencesRepository(),
      );
      addTearDown(preferencesViewModel.dispose);
      await preferencesViewModel.load();

      await tester.pumpWidget(
        NinhoApp(
          startupRepository: _PendingStartupRepository(),
          authRepository: authRepository,
          onboardingRepository: _FakeOnboardingRepository(),
          childProfileRepository: _FakeChildProfileRepository(),
          sensoryPreferencesViewModel: preferencesViewModel,
        ),
      );
      await tester.pump(const Duration(milliseconds: 1));

      final navigator =
          tester.state<NavigatorState>(find.byType(Navigator).first);
      navigator.pushNamed('/home');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(NavigationDestination, 'Perfil'));
      await tester.pumpAndSettle();

      expect(find.text('PRIVACIDADE E DADOS'), findsOneWidget);

      await tester.tap(find.text('Política de privacidade'));
      await tester.pumpAndSettle();
      expect(find.text('1. Quais dados coletamos'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('PRIVACIDADE E DADOS'), findsOneWidget);

      await tester.tap(find.text('Excluir dados da criança'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Excluir dados'));
      await tester.pumpAndSettle();

      expect(find.text('Dados da criança excluídos.'), findsOneWidget);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString('child_profile'), isNull);
      expect(preferences.getString('routine'), isNull);
      // Excluir só os dados da criança não remove consentimento nem conta.
      expect(preferences.getString('consent_record'), isNotNull);
      expect(preferences.getBool('onboarding_completed'), isTrue);
      expect(authRepository.isSignedIn, isTrue);

      await tester.tap(find.text('Voltar'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Excluir conta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Excluir conta').last);
      await tester.pumpAndSettle();

      expect(authRepository.deleteAccountCalls, 1);
      expect(find.text('Conta excluída.'), findsNothing);
      expect(find.text('Que bom ter você de volta.'), findsOneWidget);
      expect(authRepository.isSignedIn, isFalse);
      expect(preferences.getString('consent_record'), isNull);
      expect(preferences.getBool('onboarding_completed'), isNull);
      expect(preferences.getString('sensory_preferences'), isNotNull);
      expect(navigator.canPop(), isFalse);
      expect(tester.takeException(), isNull);
    },
  );
}

const String _consentLabel =
    'Li e concordo com os termos de uso e a política de privacidade.';

/// Toca no link do documento legal dentro da frase de consentimento.
///
/// O link é um [TextSpan] com reconhecedor de toque dentro de um
/// [Text.rich]: o nó de semântica do span não tem elemento próprio, então
/// [Finder.bySemanticsLabel] não o enxerga. Localiza-se o primeiro
/// fragmento de linha do span no parágrafo e toca-se no centro dele — o
/// retângulo único de semântica de um span quebrado em duas linhas tem o
/// centro fora do texto.
Future<void> _tapConsentLink(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(_consentLabel));
  await tester.pumpAndSettle();
  final paragraph =
      tester.renderObject<RenderParagraph>(find.text(_consentLabel));
  final start = _consentLabel.indexOf(label);
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: start, extentOffset: start + label.length),
  );
  expect(boxes, isNotEmpty, reason: 'Link "$label" não encontrado');
  await tester.tapAt(paragraph.localToGlobal(boxes.first.toRect().center));
  await tester.pumpAndSettle();
}

class _RecordingAuthRepository implements AuthRepository {
  _RecordingAuthRepository({this._signedIn = false});

  bool _signedIn;
  int signUpCalls = 0;
  int signOutCalls = 0;
  int deleteAccountCalls = 0;

  @override
  bool get isSignedIn => _signedIn;

  @override
  Future<AuthOutcome> signIn({required String email, required String password}) =>
      Future<AuthOutcome>.value(AuthOutcome.signedIn);

  @override
  Future<SignUpOutcome> signUp({required String email, required String password}) {
    signUpCalls++;
    _signedIn = true;
    return Future<SignUpOutcome>.value(SignUpOutcome.created);
  }

  @override
  Future<AuthOutcome> signInWithGoogle() =>
      Future<AuthOutcome>.value(AuthOutcome.signedIn);

  @override
  Future<bool> sendPasswordResetEmail(String email) => Future<bool>.value(true);

  @override
  Future<DeleteAccountOutcome> deleteAccount() {
    deleteAccountCalls++;
    _signedIn = false;
    return Future<DeleteAccountOutcome>.value(DeleteAccountOutcome.deleted);
  }

  @override
  Future<void> signOut() {
    signOutCalls++;
    _signedIn = false;
    return Future<void>.value();
  }
}

class _FakeSensoryPreferencesRepository
    implements SensoryPreferencesRepository {
  @override
  Future<SensoryPreferences?> getPreferences() async =>
      SensoryPreferences.defaults;

  @override
  Future<void> savePreferences(SensoryPreferences preferences) async {}
}

class _PendingStartupRepository implements StartupRepository {
  @override
  Future<StartupDestination> getInitialDestination() =>
      Completer<StartupDestination>().future;
}

class _FakeOnboardingRepository implements OnboardingRepository {
  @override
  Future<bool> isCompleted() async => false;

  @override
  Future<void> markCompleted() async {}
}

class _FakeChildProfileRepository implements ChildProfileRepository {
  @override
  Future<ChildProfile?> getProfile() async => null;

  @override
  Future<void> saveProfile(ChildProfile profile) async {}

  @override
  Future<void> clearProfile() async {}
}
