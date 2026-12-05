import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/app.dart';
import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/home_summary.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/home_repository.dart';
import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';

void main() {
  testWidgets('Preferências levam à Home com perfil e repositório injetados',
      (tester) async {
    final now = DateTime(2026, 11, 24);
    final homeRepository = _FakeHomeRepository(
      const HomeSummary(
        routine: HomeRoutineProgress(completed: 1, total: 2),
        categories: <ActivityCategory>[ActivityCategory.memory],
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
        childProfileRepository: _FakeChildProfileRepository(
          ChildProfile(
            id: 'child-1',
            name: 'Luna',
            createdAt: now,
            updatedAt: now,
          ),
        ),
        sensoryPreferencesViewModel: preferencesViewModel,
        homeRepository: homeRepository,
      ),
    );
    await tester.pump(const Duration(milliseconds: 1));

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/preferencias-sensoriais');
    await tester.pumpAndSettle();

    expect(find.text('Preferências sensoriais'), findsOneWidget);

    await tester.ensureVisible(find.text('Salvar preferências e continuar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar preferências e continuar'));
    await tester.pumpAndSettle();

    expect(homeRepository.calls, 1);
    expect(find.textContaining(', Luna 👋'), findsOneWidget);
    expect(find.text('Minha rotina de hoje'), findsOneWidget);
    expect(find.text('1 de 2 etapas concluídas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeHomeRepository implements HomeRepository {
  _FakeHomeRepository(this.summary);

  final HomeSummary summary;
  int calls = 0;

  @override
  Future<HomeSummary> getSummary() async {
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
  _FakeChildProfileRepository(this.profile);

  final ChildProfile profile;

  @override
  Future<ChildProfile?> getProfile() async => profile;

  @override
  Future<void> saveProfile(ChildProfile profile) async {}

  @override
  Future<void> clearProfile() async {}
}
