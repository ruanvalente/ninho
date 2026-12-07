import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/core/utils/home_greeting.dart';
import 'package:ninho/app/app.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/guardian_home_summary.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/guardian_home_repository.dart';
import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';

void main() {
  testWidgets('Repositório do responsável é injetado na Home do responsável',
      (tester) async {
    final repository = _FakeGuardianHomeRepository(
      const GuardianHomeSummary(
        childName: 'Luna',
        quickAccess: <GuardianQuickAccess>[
          GuardianQuickAccess(
            kind: GuardianQuickAccessKind.history,
            label: 'Histórico',
          ),
        ],
      ),
    );
    final preferencesViewModel = SensoryPreferencesViewModel(
      repository: _FakeSensoryPreferencesRepository(),
    );
    addTearDown(preferencesViewModel.dispose);
    await preferencesViewModel.load();

    await tester.pumpWidget(
      NinhoApp(
        startupRepository: _PendingStartupRepository(),
        authRepository: LocalAuthRepository(),
        onboardingRepository: _FakeOnboardingRepository(),
        childProfileRepository: _FakeChildProfileRepository(),
        sensoryPreferencesViewModel: preferencesViewModel,
        guardianHomeRepository: repository,
      ),
    );
    await tester.pump(const Duration(milliseconds: 1));

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/home-responsavel');
    await tester.pumpAndSettle();

    expect(repository.calls, 1);
    expect(find.text(homeGreeting(DateTime.now())), findsOneWidget);
    expect(find.text('Acesso rápido'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Ver perfil abre o cadastro existente e retorna à Home adulta',
      (tester) async {
    final preferencesViewModel = SensoryPreferencesViewModel(
      repository: _FakeSensoryPreferencesRepository(),
    );
    addTearDown(preferencesViewModel.dispose);
    await preferencesViewModel.load();

    await tester.pumpWidget(
      NinhoApp(
        startupRepository: _PendingStartupRepository(),
        authRepository: LocalAuthRepository(),
        onboardingRepository: _FakeOnboardingRepository(),
        childProfileRepository: _FakeChildProfileRepository(ChildProfile(
          id: 'luna',
          name: 'Luna',
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        )),
        sensoryPreferencesViewModel: preferencesViewModel,
        guardianHomeRepository: _FakeGuardianHomeRepository(
          const GuardianHomeSummary(
            childName: 'Luna',
            quickAccess: <GuardianQuickAccess>[
              GuardianQuickAccess(
                kind: GuardianQuickAccessKind.history,
                label: 'Histórico',
              ),
              GuardianQuickAccess(
                kind: GuardianQuickAccessKind.routine,
                label: 'Rotina',
              ),
              GuardianQuickAccess(
                kind: GuardianQuickAccessKind.activities,
                label: 'Atividades',
              ),
              GuardianQuickAccess(
                kind: GuardianQuickAccessKind.preferences,
                label: 'Preferências',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1));

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/home-responsavel');
    await tester.pumpAndSettle();

    final profileAction = find.text('Ver perfil da criança');
    await tester.ensureVisible(profileAction);
    await tester.tap(profileAction);
    await tester.pumpAndSettle();

    expect(find.text('Perfil da criança'), findsOneWidget);
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('Completar perfil'), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Ver perfil da criança'), findsOneWidget);
    expect(find.text(homeGreeting(DateTime.now())), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 2));
  });
}

class _FakeGuardianHomeRepository implements GuardianHomeRepository {
  _FakeGuardianHomeRepository(this.summary);

  final GuardianHomeSummary summary;
  int calls = 0;

  @override
  Future<GuardianHomeSummary> getSummary() async {
    calls += 1;
    return summary;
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
  _FakeChildProfileRepository([this.profile]);

  final ChildProfile? profile;

  @override
  Future<ChildProfile?> getProfile() async => profile;

  @override
  Future<void> saveProfile(ChildProfile profile) async {}

  @override
  Future<void> clearProfile() async {}
}
