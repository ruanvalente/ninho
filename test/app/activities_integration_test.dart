import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/app/app.dart';
import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';

void main() {
  testWidgets('Rota /atividades usa o repositório injetado', (tester) async {
    final preferencesViewModel = SensoryPreferencesViewModel(
      repository: _FakeSensoryPreferencesRepository(),
    );
    addTearDown(preferencesViewModel.dispose);
    await preferencesViewModel.load();

    final repository = _FakeActivityRepository(<Activity>[
      Activity(
        id: 'integrada',
        title: 'Atividade integrada',
        description: 'Uma atividade tranquila.',
        category: ActivityCategory.social,
        difficulty: ActivityDifficulty.comfortable,
        estimatedMinutes: 3,
        objective: 'Objetivo',
        instructions: const <String>[],
      ),
    ]);

    await tester.pumpWidget(
      NinhoApp(
        startupRepository: _PendingStartupRepository(),
        authRepository: LocalAuthRepository(),
        onboardingRepository: _FakeOnboardingRepository(),
        childProfileRepository: _FakeChildProfileRepository(),
        sensoryPreferencesViewModel: preferencesViewModel,
        activityRepository: repository,
      ),
    );
    await tester.pump(const Duration(milliseconds: 1));
    // Consume the splash delay so no timer remains pending after disposal.
    await tester.pump(const Duration(seconds: 2));

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/atividades');
    await tester.pumpAndSettle();

    expect(repository.calls, 1);
    expect(find.text('Atividade integrada'), findsOneWidget);
    expect(find.text('Atividades'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeActivityRepository implements ActivityRepository {
  _FakeActivityRepository(this.activities);

  final List<Activity> activities;
  int calls = 0;

  @override
  Future<List<Activity>> getActivities() async {
    calls += 1;
    return activities;
  }

  @override
  Future<Activity?> getActivityById(String id) async {
    for (final activity in activities) {
      if (activity.id == id) return activity;
    }
    return null;
  }
}

class _FakeSensoryPreferencesRepository implements SensoryPreferencesRepository {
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
