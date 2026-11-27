import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/app.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/routine.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/models/repositories/routine_repository.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';
import 'package:ninho/views/screens/routine/routine_screen.dart';

void main() {
  testWidgets('Editor salva no repositório injetado e a rotina lê o mesmo dado',
      (tester) async {
    final repository = InMemoryRoutineRepository(
      now: () => DateTime(2026, 11, 27, 9),
    );
    await _pumpApp(tester, repository);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/home');
    await tester.pumpAndSettle();

    navigator.pushNamed('/criar-rotina');
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Rotina da manhã');
    await _tapText(tester, 'Adicionar etapa');
    await tester.enterText(find.byType(TextField).at(2), 'Escovar os dentes');
    await _tapText(tester, 'Salvar rotina');

    final saved = (await repository.load()).routine!;
    expect(saved.name, 'Rotina da manhã');
    expect(saved.steps.single.title, 'Escovar os dentes');

    navigator.pushNamed('/rotina');
    await tester.pumpAndSettle();

    expect(
      find.text('Rotina da manhã · no seu ritmo'),
      findsOneWidget,
    );
    expect(find.text('Escovar os dentes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reconstrução da rota mantém o ViewModel da rotina',
      (tester) async {
    late SensoryPreferencesViewModel preferences;
    final repository = InMemoryRoutineRepository(
      now: () => DateTime(2026, 11, 27, 9),
    );
    await repository.save(
      Routine(
        name: 'Manhã tranquila',
        description: '',
        steps: const <RoutineStep>[
          RoutineStep(id: 'acordar', title: 'Acordar'),
        ],
      ),
    );
    await _pumpApp(
      tester,
      repository,
      onReady: (value) => preferences = value,
    );

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/rotina');
    await tester.pumpAndSettle();

    final finder = find.byType(RoutineScreen);
    final before = tester.widget<RoutineScreen>(finder).viewModel;
    final beforePrimary = Theme.of(tester.element(finder)).colorScheme.primary;

    await preferences.update(contrastMode: ContrastMode.high);
    await tester.pumpAndSettle();

    final after = tester.widget<RoutineScreen>(finder).viewModel;
    final afterPrimary = Theme.of(tester.element(finder)).colorScheme.primary;

    expect(afterPrimary, isNot(beforePrimary));
    expect(after, same(before));
    expect(find.text('Preparando sua rotina...'), findsNothing);
    expect(find.text('Acordar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Editar a rotina recarrega a tela ao voltar', (tester) async {
    final repository = InMemoryRoutineRepository(
      now: () => DateTime(2026, 11, 27, 9),
    );
    await repository.save(
      Routine(
        name: 'Manhã tranquila',
        description: '',
        steps: const <RoutineStep>[
          RoutineStep(id: 'acordar', title: 'Acordar'),
        ],
      ),
    );
    await _pumpApp(tester, repository);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/home');
    await tester.pumpAndSettle();

    navigator.pushNamed('/rotina');
    await tester.pumpAndSettle();
    expect(find.text('Manhã tranquila · no seu ritmo'), findsOneWidget);

    await _tapText(tester, 'Editar rotina');
    await tester.enterText(find.byType(TextField).at(0), 'Rotina editada');
    await _tapText(tester, 'Salvar rotina');

    expect(
      find.text('Rotina editada · no seu ritmo'),
      findsOneWidget,
    );
    expect(find.text('Acordar'), findsOneWidget);
    expect((await repository.load()).routine!.name, 'Rotina editada');
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpApp(
  WidgetTester tester,
  RoutineRepository repository, {
  void Function(SensoryPreferencesViewModel)? onReady,
}) async {
  final preferences = SensoryPreferencesViewModel(
    repository: _FakeSensoryPreferencesRepository(),
  );
  addTearDown(preferences.dispose);
  await preferences.load();
  onReady?.call(preferences);

  await tester.pumpWidget(
    NinhoApp(
      startupRepository: _PendingStartupRepository(),
      authRepository: LocalAuthRepository(),
      onboardingRepository: _FakeOnboardingRepository(),
      childProfileRepository: _FakeChildProfileRepository(),
      sensoryPreferencesViewModel: preferences,
      routineRepository: repository,
    ),
  );
  await tester.pump(const Duration(milliseconds: 1));
  await tester.pump(const Duration(seconds: 2));
}

Future<void> _tapText(WidgetTester tester, String label) async {
  final finder = find.text(label);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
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
