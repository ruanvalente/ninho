import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/app/app.dart';
import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/consent_record.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/account_cleanup_store.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/activity_session_repository.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/consent_repository.dart';
import 'package:ninho/models/repositories/data_deletion_repository.dart';
import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/profile_view_model.dart';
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

      await tester.ensureVisible(
        find.widgetWithText(TextButton, 'termos de uso'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'termos de uso'));
      await tester.pumpAndSettle();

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
      await _seedActivitySession();
      final authRepository = _RecordingAuthRepository(signedIn: true);
      final preferencesViewModel = SensoryPreferencesViewModel(
        repository: _FakeSensoryPreferencesRepository(),
      );
      addTearDown(preferencesViewModel.dispose);
      await preferencesViewModel.load();

      NinhoApp buildApp(StartupRepository startupRepository) => NinhoApp(
        startupRepository: startupRepository,
        authRepository: authRepository,
        onboardingRepository: _FakeOnboardingRepository(),
        childProfileRepository: _FakeChildProfileRepository(),
        sensoryPreferencesViewModel: preferencesViewModel,
      );

      await tester.pumpWidget(buildApp(_PendingStartupRepository()));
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
      expect(preferences.getString('activity_sessions'), '[]');
      // Excluir só os dados da criança não remove consentimento nem conta.
      expect(preferences.getString('consent_record'), isNotNull);
      expect(preferences.getBool('onboarding_completed'), isTrue);
      expect(authRepository.isSignedIn, isTrue);
      expect(preferences.getString('sensory_preferences'), isNotNull);

      await tester.tap(find.text('Voltar'));
      await tester.pumpAndSettle();

      // Restore the signed-in session in a new app and verify both consumers
      // of the local activity history, not just the stored value.
      await tester.pumpWidget(const SizedBox.shrink());
      await preferences.reload();
      await tester.pumpWidget(
        buildApp(DefaultStartupRepository(authRepository: authRepository)),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      final reopenedNavigator =
          tester.state<NavigatorState>(find.byType(Navigator).first);

      reopenedNavigator.pushNamed('/historico');
      await tester.pumpAndSettle();
      expect(
        find.text('Você ainda não realizou nenhuma atividade.'),
        findsOneWidget,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(NavigationDestination, 'Progresso'));
      await tester.pumpAndSettle();
      expect(
        find.text('Quando terminar uma atividade, seu progresso aparece aqui.'),
        findsOneWidget,
      );

      // Seed again to verify the account path deletes its own session too.
      await _seedActivitySession();
      await tester.tap(find.widgetWithText(NavigationDestination, 'Perfil'));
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
      expect(preferences.getString('activity_sessions'), '[]');
      expect(reopenedNavigator.canPop(), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Falha parcial fica visível e a limpeza pode ser retomada após reabrir',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'consent_record': '{}',
        'onboarding_completed': true,
        'sensory_preferences': '{"sounds":true}',
      });
      await _seedActivitySession();
      final preferences = await SharedPreferences.getInstance();
      final seededHistory = preferences.getString('activity_sessions');
      expect(seededHistory, isNotNull);
      final authRepository = _RecordingAuthRepository(signedIn: true);
      final deletionRepository = _ToggleableDataDeletionRepository();
      const cleanupStore = SharedPreferencesAccountCleanupStore();
      final preferencesViewModel = SensoryPreferencesViewModel(
        repository: _FakeSensoryPreferencesRepository(),
      );
      addTearDown(preferencesViewModel.dispose);
      await preferencesViewModel.load();

      NinhoApp buildApp(StartupRepository startupRepository) => NinhoApp(
        startupRepository: startupRepository,
        authRepository: authRepository,
        onboardingRepository: _FakeOnboardingRepository(),
        childProfileRepository: _FakeChildProfileRepository(),
        sensoryPreferencesViewModel: preferencesViewModel,
        dataDeletionRepository: deletionRepository,
        accountCleanupStore: cleanupStore,
      );

      await tester.pumpWidget(buildApp(_PendingStartupRepository()));
      final navigator =
          tester.state<NavigatorState>(find.byType(Navigator).first);
      navigator.pushNamed('/home');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(NavigationDestination, 'Perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Excluir conta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Excluir conta').last);
      await tester.pumpAndSettle();

      expect(find.text(ProfileViewModel.cleanupPendingMessage), findsOneWidget);
      expect(find.text('Conta excluída.'), findsNothing);
      expect(find.text('Concluir limpeza'), findsOneWidget);
      expect(find.text('Voltar'), findsNothing);
      expect(authRepository.deleteAccountCalls, 1);
      expect(authRepository.isSignedIn, isFalse);
      expect(deletionRepository.calls, 1);
      expect(await cleanupStore.isPending(), isTrue);
      expect(preferences.getString('activity_sessions'), seededHistory);

      // Recreate all routes and ViewModels; use the stored marker, not the
      // state of the previous dialog.
      await tester.pumpWidget(const SizedBox.shrink());
      await preferences.reload();
      await tester.pumpWidget(
        buildApp(DefaultStartupRepository(
          authRepository: authRepository,
          accountCleanupStore: cleanupStore,
        )),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(find.text('Limpeza pendente'), findsOneWidget);
      expect(find.text('Que bom ter você de volta.'), findsNothing);

      deletionRepository.fail = false;
      await tester.tap(find.text('Concluir limpeza'));
      await tester.pumpAndSettle();

      expect(authRepository.deleteAccountCalls, 1);
      expect(deletionRepository.calls, 2);
      expect(await cleanupStore.isPending(), isFalse);
      expect(preferences.getString('activity_sessions'), '[]');
      expect(preferences.getString('consent_record'), isNull);
      expect(preferences.getBool('onboarding_completed'), isNull);
      expect(preferences.getString('sensory_preferences'), isNotNull);
      expect(find.text('Que bom ter você de volta.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}


Future<void> _seedActivitySession() async {
  final activity = demoActivities.firstWhere((activity) => activity.id == 'pares');
  final finishedAt = DateTime.now();
  await const DefaultActivitySessionRepository().save(
    ActivitySession(
      activity: activity,
      startedAt: finishedAt.subtract(const Duration(minutes: 2)),
      finishedAt: finishedAt,
      completedSteps: 1,
      totalSteps: 1,
    ),
  );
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

class _ToggleableDataDeletionRepository implements DataDeletionRepository {
  bool fail = true;
  int calls = 0;

  @override
  Future<void> deleteChildData() =>
      const DefaultDataDeletionRepository().deleteChildData();

  @override
  Future<void> deleteAccountData() async {
    calls++;
    if (fail) throw StateError('Simulated storage failure');
    await const DefaultDataDeletionRepository().deleteAccountData();
  }
}
