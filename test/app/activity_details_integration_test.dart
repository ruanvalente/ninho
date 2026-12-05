import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/app.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/activity_session_repository.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/models/repositories/routine_repository.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';
import 'package:ninho/views/screens/activities/activity_execution_screen.dart';
import 'package:ninho/views/screens/activities/activities_screen.dart';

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

  testWidgets('Adicionar à rotina reflete na rotina e na Home', (tester) async {
    final routine = await _pumpApp(tester);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    navigator.pushNamed('/atividade', arguments: 'pares');
    await tester.pumpAndSettle();
    await _tapText(tester, 'Adicionar à rotina');

    navigator.pushNamed('/rotina');
    await tester.pumpAndSettle();

    expect(find.text('Minha rotina · no seu ritmo'), findsOneWidget);
    expect(find.text('Encontre os Pares'), findsOneWidget);
    expect(
      find.text('0 de 1 etapas concluídas no seu ritmo'),
      findsOneWidget,
    );

    await _tapText(
      tester,
      'Encontre os Pares. Não concluída. Toque para concluir.',
      semantics: true,
    );

    expect(
      find.text('1 de 1 etapas concluídas no seu ritmo'),
      findsOneWidget,
    );

    navigator.pushNamed('/home');
    await tester.pumpAndSettle();

    expect(find.text('Minha rotina de hoje'), findsOneWidget);
    expect(find.text('1 de 1 etapas concluídas'), findsOneWidget);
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

  testWidgets('Rota /execucao-atividade inicia a execução com o id recebido',
      (tester) async {
    await _pumpApp(tester);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/execucao-atividade', arguments: 'pares');
    await tester.pumpAndSettle();

    expect(find.text('Execução da atividade em construção.'), findsNothing);
    expect(find.text('Observe as figuras com calma.'), findsOneWidget);
    expect(find.text('Entendi, continuar'), findsOneWidget);
    expect(find.bySemanticsLabel('Etapa 1 de 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rota /execucao-atividade sem id mostra estado acolhedor',
      (tester) async {
    await _pumpApp(tester);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/execucao-atividade');
    await tester.pumpAndSettle();

    expect(find.text('Não encontramos essa atividade'), findsOneWidget);
    expect(find.text('Voltar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reconstrução da rota mantém o ViewModel do catálogo',
      (tester) async {
    late SensoryPreferencesViewModel preferences;
    await _pumpApp(tester, onReady: (value) => preferences = value);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/atividades');
    await tester.pumpAndSettle();

    final finder = find.byType(ActivitiesScreen);
    final before = tester.widget<ActivitiesScreen>(finder).viewModel;
    final beforePrimary = Theme.of(tester.element(finder)).colorScheme.primary;

    await preferences.update(contrastMode: ContrastMode.high);
    await tester.pumpAndSettle();

    final after = tester.widget<ActivitiesScreen>(finder).viewModel;
    final afterPrimary = Theme.of(tester.element(finder)).colorScheme.primary;

    expect(afterPrimary, isNot(beforePrimary));
    expect(after, same(before));
    expect(find.text('Preparando as atividades...'), findsNothing);
    expect(find.text('Encontre os Pares'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reconstrução da rota mantém a sessão da execução',
      (tester) async {
    late SensoryPreferencesViewModel preferences;
    await _pumpApp(tester, onReady: (value) => preferences = value);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/execucao-atividade', arguments: 'pares');
    await tester.pumpAndSettle();

    final finder = find.byType(ActivityExecutionScreen);
    final before = tester.widget<ActivityExecutionScreen>(finder).viewModel;
    final beforePrimary = Theme.of(tester.element(finder)).colorScheme.primary;

    await preferences.update(contrastMode: ContrastMode.high);
    await tester.pumpAndSettle();

    final after = tester.widget<ActivityExecutionScreen>(finder).viewModel;
    final afterPrimary = Theme.of(tester.element(finder)).colorScheme.primary;

    expect(afterPrimary, isNot(beforePrimary));
    expect(after, same(before));
    expect(find.text('Preparando a atividade...'), findsNothing);
    expect(find.text('Observe as figuras com calma.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<InMemoryRoutineRepository> _pumpApp(
  WidgetTester tester, {
  void Function(SensoryPreferencesViewModel)? onReady,
}) async {
  final preferencesViewModel = SensoryPreferencesViewModel(
    repository: _FakeSensoryPreferencesRepository(),
  );
  addTearDown(preferencesViewModel.dispose);
  await preferencesViewModel.load();
  onReady?.call(preferencesViewModel);

  final routine = InMemoryRoutineRepository();
  await tester.pumpWidget(
    NinhoApp(
      startupRepository: _PendingStartupRepository(),
      authRepository: LocalAuthRepository(),
      onboardingRepository: _FakeOnboardingRepository(),
      childProfileRepository: _FakeChildProfileRepository(),
      sensoryPreferencesViewModel: preferencesViewModel,
      activityRepository: const InMemoryActivityRepository(),
      activitySessionRepository: InMemoryActivitySessionRepository(),
      routineRepository: routine,
    ),
  );
  await tester.pump(const Duration(milliseconds: 1));
  await tester.pump(const Duration(seconds: 2));
  return routine;
}

Future<void> _tapText(
  WidgetTester tester,
  String label, {
  bool semantics = false,
}) async {
  final finder = semantics ? find.bySemanticsLabel(label) : find.text(label);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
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
