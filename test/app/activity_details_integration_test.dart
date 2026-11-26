import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/app/app.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/models/repositories/routine_draft_repository.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';

void main() {
  testWidgets('Rota /atividade usa o id dos argumentos e os repositórios injetados',
      (tester) async {
    final routine = await _pumpApp(tester);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/atividade', arguments: 'pares');
    await tester.pumpAndSettle();

    expect(find.text('Detalhes da atividade'), findsOneWidget);
    expect(find.text('Encontre os Pares'), findsOneWidget);
    expect(find.text('Como funciona?'), findsOneWidget);

    final addButton = find.text('Adicionar à rotina');
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(routine.activityIds, <String>['pares']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rota /atividade sem id mostra estado acolhedor', (tester) async {
    await _pumpApp(tester);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/atividade');
    await tester.pumpAndSettle();

    expect(find.text('Não encontramos essa atividade'), findsOneWidget);
    expect(find.text('Ver atividades'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rota /execucao-atividade permanece como placeholder',
      (tester) async {
    await _pumpApp(tester);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/execucao-atividade');
    await tester.pumpAndSettle();

    expect(find.text('Execução da atividade em construção.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<InMemoryRoutineDraftRepository> _pumpApp(WidgetTester tester) async {
  final preferencesViewModel = SensoryPreferencesViewModel(
    repository: _FakeSensoryPreferencesRepository(),
  );
  addTearDown(preferencesViewModel.dispose);
  await preferencesViewModel.load();

  final routine = InMemoryRoutineDraftRepository();
  await tester.pumpWidget(
    NinhoApp(
      startupRepository: _PendingStartupRepository(),
      authRepository: LocalAuthRepository(),
      onboardingRepository: _FakeOnboardingRepository(),
      childProfileRepository: _FakeChildProfileRepository(),
      sensoryPreferencesViewModel: preferencesViewModel,
      activityRepository: const InMemoryActivityRepository(),
      routineDraftRepository: routine,
    ),
  );
  await tester.pump(const Duration(milliseconds: 1));
  await tester.pump(const Duration(seconds: 2));
  return routine;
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
