import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/core/utils/home_greeting.dart';
import 'package:ninho/app/app.dart';
import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/guardian_home_summary.dart';
import 'package:ninho/models/entities/home_summary.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/guardian_home_repository.dart';
import 'package:ninho/models/repositories/home_repository.dart';
import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';

void main() {
  testWidgets('Edição pelo resumo guarda os campos e volta ao perfil', (tester) async {
    final profiles = _FakeChildProfileRepository();
    final created = DateTime.utc(2026);
    await profiles.saveProfile(ChildProfile(
      id: 'perfil-existente',
      name: 'Luna',
      createdAt: created,
      updatedAt: created,
      avatar: ChildAvatar.bird,
      ageRange: ChildAgeRange.sevenToNine,
      favoriteActivities: const [FavoriteActivity.matchingPairs],
    ));
    await _pumpApp(tester, profiles);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/home-responsavel');
    await tester.pumpAndSettle();
    await _tapProfileText(tester, 'Ver perfil');
    await _tapProfileText(tester, 'Editar perfil');

    expect(tester.widget<TextField>(find.byType(TextField)).controller?.text, 'Luna');
    expect(find.text('Configurar isso mais tarde'), findsNothing);
    final avatar = find.bySemanticsLabel('Passarinho');
    expect(tester.getSemantics(avatar).flagsCollection.isSelected, ui.Tristate.isTrue);
    final saveBeforeScroll = tester.getTopLeft(find.text('Salvar perfil'));
    await tester.drag(find.byType(SingleChildScrollView).hitTestable().first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Salvar perfil')), saveBeforeScroll);
    await tester.enterText(find.byType(TextField), 'Sol');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Estrela'));
    await tester.tap(find.byTooltip('Estrela'));
    await tester.pumpAndSettle();
    await _tapProfileText(tester, '10 a 12 anos');
    await _tapProfileText(tester, 'Encontre os pares');
    await _tapProfileText(tester, 'Encontre o objeto');
    await _tapProfileText(tester, 'Salvar perfil');

    expect(find.text('Sol'), findsOneWidget);
    expect(find.text('10 a 12 anos · Estrela'), findsOneWidget);
    expect(find.text('Encontre o objeto'), findsOneWidget);
    expect(find.text('Encontre os pares'), findsNothing);
    expect(find.text('Preferências sensoriais'), findsNothing);
    final saved = (await profiles.getProfile())!;
    expect(saved.id, 'perfil-existente');
    expect(saved.createdAt, created);

    await _tapProfileText(tester, 'Editar perfil');
    await tester.enterText(find.byType(TextField), 'Nome não salvo');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Sol'), findsOneWidget);
    expect((await profiles.getProfile())?.name, 'Sol');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Editor em tela estreita e texto a 200% mantém ação alcançável',
      (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final profiles = _FakeChildProfileRepository();
    final created = DateTime.utc(2026);
    await profiles.saveProfile(ChildProfile(
      id: 'perfil-existente',
      name: 'Luna',
      createdAt: created,
      updatedAt: created,
      avatar: ChildAvatar.bird,
    ));
    await _pumpApp(tester, profiles, size: const Size(320, 640));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/home-responsavel');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Perfil'));
    await tester.pumpAndSettle();
    await _tapProfileText(tester, 'Perfil da criança');
    await _tapProfileText(tester, 'Editar perfil');

    await tester.enterText(find.byType(TextField), 'Sol');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect((await profiles.getProfile())?.name, 'Sol');

    await _tapProfileText(tester, 'Editar perfil');
    await tester.enterText(find.byType(TextField), 'Luna');
    await tester.pumpAndSettle();
    final save = find.text('Salvar perfil');
    await tester.scrollUntilVisible(
      save,
      280,
      scrollable: find.byWidgetPredicate(
        (widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
    );
    await tester.pumpAndSettle();
    expect(save.hitTestable(), findsOneWidget);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Editar perfil'), findsOneWidget);
    expect(find.text('Luna'), findsOneWidget);
    expect((await profiles.getProfile())?.name, 'Luna');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Voltar após conflito recarrega o perfil para nova edição', (
    tester,
  ) async {
    final profiles = _FakeChildProfileRepository();
    final created = DateTime.utc(2026);
    await profiles.saveProfile(
      ChildProfile(
        id: 'perfil-existente',
        name: 'Luna',
        createdAt: created,
        updatedAt: created,
      ),
    );

    await _pumpApp(tester, profiles);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/home-responsavel');
    await tester.pumpAndSettle();
    await _tapProfileText(tester, 'Ver perfil');
    await _tapProfileText(tester, 'Editar perfil');

    final input = find.byType(TextField);
    await tester.enterText(input, 'Nome antigo');
    await tester.tap(find.widgetWithText(NavigationDestination, 'Perfil'));
    await tester.pumpAndSettle();
    await _tapProfileText(tester, 'Perfil da criança');
    await _tapProfileText(tester, 'Editar perfil');
    await tester.enterText(input, 'Sol');
    await _tapProfileText(tester, 'Salvar perfil');

    await tester.tap(find.widgetWithText(NavigationDestination, 'Início'));
    await tester.pumpAndSettle();
    await _tapProfileText(tester, 'Salvar perfil');
    expect(find.textContaining('O perfil mudou'), findsOneWidget);
    expect((await profiles.getProfile())?.name, 'Sol');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Sol'), findsOneWidget);
    await _tapProfileText(tester, 'Editar perfil');
    expect(tester.widget<TextField>(input).controller?.text, 'Sol');

    await tester.enterText(input, 'Estela');
    await _tapProfileText(tester, 'Salvar perfil');
    expect(find.text('Estela'), findsOneWidget);
    expect((await profiles.getProfile())?.name, 'Estela');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Perfil abre as preferências e volta à mesma aba', (tester) async {
    final preferences = _FakeSensoryPreferencesRepository();
    await _pumpApp(
      tester,
      _FakeChildProfileRepository(),
      preferences: preferences,
    );

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/home-responsavel');
    await tester.pumpAndSettle();

    final tabs = find.byType(NavigationDestination);
    await tester.tap(find.descendant(of: tabs, matching: find.text('Perfil')));
    await tester.pumpAndSettle();
    expect(find.text('Em breve'), findsNWidgets(4));
    await _tapProfileText(tester, 'Ajuda');
    expect(find.text('Perfil e configurações'), findsOneWidget);
    await tester.tap(find.text('Preferências/Acessibilidade'));
    await tester.pumpAndSettle();
    expect(find.text('Preferências sensoriais'), findsOneWidget);
    expect(find.text('Configurar isso mais tarde'), findsNothing);
    await tester.ensureVisible(find.text('Alto contraste'));
    await tester.tap(find.text('Alto contraste'));
    await tester.pumpAndSettle();
    expect(preferences.saved?.contrastMode, ContrastMode.high);
    expect(
      MediaQuery.highContrastOf(
        tester.element(find.text('Preferências sensoriais')),
      ),
      isTrue,
    );

    await tester.ensureVisible(find.text('Concluir'));
    await tester.tap(find.text('Concluir'));
    await tester.pumpAndSettle();
    expect(find.text('Preferências/Acessibilidade'), findsOneWidget);
    expect(find.text('Preferências sensoriais'), findsNothing);
    expect(find.text('Minha rotina de hoje'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Completar perfil pela aba volta para o resumo local', (tester) async {
    final profiles = _FakeChildProfileRepository();
    await _pumpApp(tester, profiles);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/home-responsavel');
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(NavigationDestination, 'Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perfil da criança'));
    await tester.pumpAndSettle();
    expect(
      find.text('O perfil da criança ainda não está configurado.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Completar perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Configurar isso mais tarde'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Luna');
    await tester.ensureVisible(find.text('Salvar perfil'));
    await tester.tap(find.text('Salvar perfil'));
    await tester.pumpAndSettle();

    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('Completar perfil'), findsNothing);
    expect(find.text('Preferências sensoriais'), findsNothing);
    expect((await profiles.getProfile())?.name, 'Luna');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Perfil da criança permite tentar novamente após falha', (
    tester,
  ) async {
    final profiles = _FakeChildProfileRepository();
    await _pumpApp(tester, profiles);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/home-responsavel');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NavigationDestination, 'Perfil'));
    await tester.pumpAndSettle();

    final read = Completer<ChildProfile?>();
    profiles.pendingRead = read;
    await tester.tap(find.text('Perfil da criança'));
    await tester.pumpAndSettle();
    expect(find.text('Carregando perfil…'), findsOneWidget);

    read.completeError(StateError('falha simulada'));
    await tester.pumpAndSettle();
    expect(find.text('Não foi possível carregar o perfil agora.'), findsOneWidget);
    expect(find.textContaining('falha simulada'), findsNothing);

    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(
      find.text('O perfil da criança ainda não está configurado.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Configurar perfil pela Home do responsável volta para ela',
    (tester) async {
      final profiles = _FakeChildProfileRepository();
      await _pumpApp(tester, profiles);

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed('/home-responsavel');
      await tester.pumpAndSettle();

      expect(find.text(homeGreeting(DateTime.now())), findsOneWidget);
      expect(find.text('Configurar perfil'), findsOneWidget);

      await _completeProfileSetup(tester);

      expect(find.text(homeGreeting(DateTime.now())), findsOneWidget);
      expect(find.text('Luna'), findsOneWidget);
      expect(find.text('Configurar perfil'), findsNothing);
      expect(find.textContaining(', Luna!'), findsNothing);
      expect(find.text('Minha rotina de hoje'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final role in ['Criança/adolescente', 'Responsável']) {
    for (final skipProfile in [false, true]) {
      for (final skipPreferences in [false, true]) {
        testWidgets(
          '$role abre a Home correspondente (adiar perfil: $skipProfile; '
          'adiar preferências: $skipPreferences)',
          (tester) async {
            await _pumpApp(tester, _FakeChildProfileRepository());
            final navigator =
                tester.state<NavigatorState>(find.byType(Navigator));
            navigator.pushNamed('/profile-selection');
            await tester.pumpAndSettle();

            await tester.tap(find.text(role));
            await tester.pumpAndSettle();
            await _completeProfileSetup(
              tester,
              fromGuardianHome: false,
              skipProfile: skipProfile,
              skipPreferences: skipPreferences,
            );

            final guardian = role == 'Responsável';
            expect(
              find.byKey(Key(guardian ? 'guardian-bottom-nav' : 'child-bottom-nav')),
              findsOneWidget,
            );
            expect(
              find.byKey(Key(guardian ? 'child-bottom-nav' : 'guardian-bottom-nav')),
              findsNothing,
            );
            expect(find.text('Preferências sensoriais'), findsNothing);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets(
    'Onboarding normal termina na Home da criança',
    (tester) async {
      final profiles = _FakeChildProfileRepository();
      await _pumpApp(tester, profiles);

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed('/child-profile-setup');
      await tester.pumpAndSettle();

      await _completeProfileSetup(tester, fromGuardianHome: false);

      expect(find.textContaining(', Luna!'), findsOneWidget);
      expect(find.text('Minha rotina de hoje'), findsOneWidget);
      expect(find.text(homeGreeting(DateTime.now())), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _tapProfileText(WidgetTester tester, String label) async {
  final text = find.text(label);
  await tester.ensureVisible(text);
  await tester.pumpAndSettle();
  await tester.tap(text);
  await tester.pumpAndSettle();
}

Future<void> _completeProfileSetup(
  WidgetTester tester, {
  bool fromGuardianHome = true,
  bool skipProfile = false,
  bool skipPreferences = false,
}) async {
  if (fromGuardianHome) {
    await tester.ensureVisible(find.text('Configurar perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Configurar perfil'));
    await tester.pumpAndSettle();
  }

  expect(find.text('Vamos conhecer quem vai usar o Ninho'), findsOneWidget);

  if (!skipProfile) await tester.enterText(find.byType(TextField), 'Luna');
  final setupAction = find.text(
    skipProfile ? 'Configurar isso mais tarde' : 'Concluir e entrar no Ninho',
  );
  await tester.ensureVisible(setupAction);
  await tester.pumpAndSettle();
  await tester.tap(setupAction);
  await tester.pumpAndSettle();

  expect(find.text('Preferências sensoriais'), findsOneWidget);

  final preferenceAction = find.text(
    skipPreferences
        ? 'Configurar isso mais tarde'
        : 'Salvar preferências e continuar',
  );
  await tester.ensureVisible(preferenceAction);
  await tester.pumpAndSettle();
  await tester.tap(preferenceAction);
  await tester.pumpAndSettle();
}

Future<void> _pumpApp(
  WidgetTester tester,
  _FakeChildProfileRepository profiles, {
  _FakeSensoryPreferencesRepository? preferences,
  Size size = const Size(800, 1600),
}) async {
  final preferencesViewModel = SensoryPreferencesViewModel(
    repository: preferences ?? _FakeSensoryPreferencesRepository(),
  );
  addTearDown(preferencesViewModel.dispose);
  await preferencesViewModel.load();

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    NinhoApp(
      startupRepository: _PendingStartupRepository(),
      authRepository: LocalAuthRepository(),
      onboardingRepository: _FakeOnboardingRepository(),
      childProfileRepository: profiles,
      sensoryPreferencesViewModel: preferencesViewModel,
      homeRepository: _FakeHomeRepository(
        const HomeSummary(
          routine: HomeRoutineProgress(completed: 1, total: 2),
          categories: <ActivityCategory>[ActivityCategory.memory],
        ),
      ),
      guardianHomeRepository: _FakeGuardianHomeRepository(profiles),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1));
}

class _FakeHomeRepository implements HomeRepository {
  _FakeHomeRepository(this.summary);

  final HomeSummary summary;

  @override
  Future<HomeSummary> getSummary() async => summary;
}

class _FakeGuardianHomeRepository implements GuardianHomeRepository {
  _FakeGuardianHomeRepository(this._profiles);

  final _FakeChildProfileRepository _profiles;

  @override
  Future<GuardianHomeSummary> getSummary() async {
    final profile = await _profiles.getProfile();
    final name = profile?.name;
    return GuardianHomeSummary(
      childName: name == null || name.isEmpty ? null : name,
    );
  }
}

class _FakeChildProfileRepository implements ChildProfileRepository {
  ChildProfile? _profile;
  Completer<ChildProfile?>? pendingRead;

  @override
  Future<ChildProfile?> getProfile() async {
    final read = pendingRead;
    pendingRead = null;
    return read == null ? _profile : await read.future;
  }

  @override
  Future<void> saveProfile(ChildProfile profile) async {
    _profile = profile;
  }

  @override
  Future<void> clearProfile() async {
    _profile = null;
  }
}

class _FakeSensoryPreferencesRepository
    implements SensoryPreferencesRepository {
  @override
  Future<SensoryPreferences?> getPreferences() async =>
      SensoryPreferences.defaults;

  @override
  Future<void> savePreferences(SensoryPreferences preferences) async {
    saved = preferences;
  }

  SensoryPreferences? saved;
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
