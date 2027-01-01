import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/app.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';

void main() {
  testWidgets(
    'Perfil → CONTA → Sair sai da conta e volta ao fluxo /login sem back',
    (tester) async {
      final authRepository = _RecordingAuthRepository(signedIn: true);
      final onboardingRepository = _FakeOnboardingRepository();
      final preferencesViewModel = SensoryPreferencesViewModel(
        repository: _FakeSensoryPreferencesRepository(),
      );
      addTearDown(preferencesViewModel.dispose);
      await preferencesViewModel.load();

      await tester.pumpWidget(
        NinhoApp(
          startupRepository: _PendingStartupRepository(),
          authRepository: authRepository,
          onboardingRepository: onboardingRepository,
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

      expect(find.text('Conta'), findsOneWidget);
      expect(find.text('Sair'), findsOneWidget);
      expect(find.text('Sair da atividade'), findsNothing);

      await tester.ensureVisible(find.text('Sair'));
      await tester.tap(find.text('Sair'));
      await tester.pumpAndSettle();

      expect(find.text('Sair da conta?'), findsOneWidget);
      expect(find.text('Sua sessão será encerrada.'), findsOneWidget);
      expect(find.text('Ficar'), findsOneWidget);
      expect(find.text('Sair da conta'), findsOneWidget);
      expect(authRepository.signOutCalls, 0);

      await tester.tap(find.text('Sair da conta'));
      await tester.pumpAndSettle();

      expect(authRepository.signOutCalls, 1);
      expect(authRepository.isSignedIn, isFalse);
      expect(find.text('Que bom ter você de volta.'), findsOneWidget);
      expect(find.text('Sair da conta?'), findsNothing);
      expect(find.text('Sair'), findsNothing);
      expect(find.text('Conta'), findsNothing);
      expect(navigator.canPop(), isFalse);

      expect(onboardingRepository.markCompletedCalls, 0);
      expect(onboardingRepository.isCompletedCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Logout não reseta preferências sensoriais nem perfil',
      (tester) async {
    final authRepository = _RecordingAuthRepository(signedIn: true);
    final preferencesViewModel = SensoryPreferencesViewModel(
      repository: _FakeSensoryPreferencesRepository(),
    );
    addTearDown(preferencesViewModel.dispose);
    await preferencesViewModel.load();
    final preferencesBefore = preferencesViewModel.preferences;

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
    navigator.pushNamed('/perfil');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sair'));
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair da conta'));
    await tester.pumpAndSettle();

    expect(find.text('Que bom ter você de volta.'), findsOneWidget);
    expect(preferencesViewModel.preferences, preferencesBefore);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Falha no signOut mantém usuário em Perfil sem navegar',
      (tester) async {
    final authRepository = _RecordingAuthRepository(
      signedIn: true,
      throwAsync: true,
    );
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
    navigator.pushNamed('/perfil');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sair'));
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair da conta'));
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível sair agora. Tente novamente.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
    expect(find.text('Voltar'), findsOneWidget);
    expect(find.text('Que bom ter você de volta.'), findsNothing);
    expect(authRepository.isSignedIn, isTrue);
    expect(navigator.canPop(), isTrue);
    expect(tester.takeException(), isNull);
  });
}

class _RecordingAuthRepository extends AuthRepository {
  _RecordingAuthRepository({this._signedIn = false, this.throwAsync = false});

  bool _signedIn;
  bool throwAsync;
  int signOutCalls = 0;

  @override
  bool get isSignedIn => _signedIn;

  @override
  Future<AuthOutcome> signIn({required String email, required String password}) =>
      Future<AuthOutcome>.value(AuthOutcome.signedIn);

  @override
  Future<SignUpOutcome> signUp({required String email, required String password,
    String? displayName,
  }) =>
      Future<SignUpOutcome>.value(SignUpOutcome.created);

  @override
  Future<AuthOutcome> signInWithGoogle() =>
      Future<AuthOutcome>.value(AuthOutcome.signedIn);

  @override
  Future<bool> sendPasswordResetEmail(String email) => Future<bool>.value(true);

  @override
  Future<DeleteAccountOutcome> deleteAccount() async =>
      DeleteAccountOutcome.unavailable;

  @override
  Future<void> signOut() {
    signOutCalls++;
    if (throwAsync) {
      return Future<void>.error(StateError('detalhe técnico sensível'));
    }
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
  int markCompletedCalls = 0;
  int isCompletedCalls = 0;

  @override
  Future<bool> isCompleted() async {
    isCompletedCalls++;
    return false;
  }

  @override
  Future<void> markCompleted() async {
    markCompletedCalls++;
  }
}

class _FakeChildProfileRepository implements ChildProfileRepository {
  @override
  Future<ChildProfile?> getProfile() async => null;

  @override
  Future<void> saveProfile(ChildProfile profile) async {}

  @override
  Future<void> clearProfile() async {}
}
