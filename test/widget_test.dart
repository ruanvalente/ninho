import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/app/app.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';
import 'package:ninho/viewmodels/splash_view_model.dart';
import 'package:ninho/views/screens/splash/splash_screen.dart';

void main() {
  testWidgets('Splash exibe marca e navega para onboarding', (tester) async {
    await tester.pumpWidget(
      NinhoApp(
        startupRepository: _FakeStartupRepository(),
        authRepository: LocalAuthRepository(),
        onboardingRepository: _FakeOnboardingRepository(),
        childProfileRepository: _FakeChildProfileRepository(),
        sensoryPreferencesViewModel: _makeSensoryPreferencesViewModel(),
      ),
    );

    expect(find.text('Ninho'), findsOneWidget);
    expect(
      find.text('Aprender, explorar e crescer no seu ritmo.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('Um espaço para aprender no seu ritmo'), findsOneWidget);
  });

  testWidgets('Splash direciona o primeiro acesso para login', (tester) async {
    await tester.pumpWidget(
      NinhoApp(
        startupRepository: DefaultStartupRepository(),
        authRepository: LocalAuthRepository(),
        onboardingRepository: _FakeOnboardingRepository(),
        childProfileRepository: _FakeChildProfileRepository(),
        sensoryPreferencesViewModel: _makeSensoryPreferencesViewModel(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('Que bom ter você de volta.'), findsOneWidget);
  });

  testWidgets('Rota de recuperação usa o repositório injetado', (tester) async {
    await tester.pumpWidget(
      NinhoApp(
        startupRepository: _FakeStartupRepository(),
        authRepository: LocalAuthRepository(),
        onboardingRepository: _FakeOnboardingRepository(),
        childProfileRepository: _FakeChildProfileRepository(),
        sensoryPreferencesViewModel: _makeSensoryPreferencesViewModel(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/forgot-password');
    await tester.pumpAndSettle();

    expect(find.text('Esqueci minha senha'), findsOneWidget);
    expect(find.text('Enviar instruções'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Onboarding concluído abre seleção de perfil sem repetir etapas',
      (tester) async {
    await tester.pumpWidget(
      NinhoApp(
        startupRepository: _FakeStartupRepository(),
        authRepository: LocalAuthRepository(),
        onboardingRepository: _FakeOnboardingRepository(completed: true),
        childProfileRepository: _FakeChildProfileRepository(),
        sensoryPreferencesViewModel: _makeSensoryPreferencesViewModel(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('Como você vai usar o Ninho?'), findsOneWidget);
    expect(
      find.text('Um espaço para aprender no seu ritmo'),
      findsNothing,
    );
  });

  testWidgets('Login conclui o onboarding e abre seleção de perfil',
      (tester) async {
    final onboardingRepository = _FakeOnboardingRepository();
    await tester.pumpWidget(
      NinhoApp(
        startupRepository: DefaultStartupRepository(),
        authRepository: LocalAuthRepository(),
        onboardingRepository: onboardingRepository,
        childProfileRepository: _FakeChildProfileRepository(),
        sensoryPreferencesViewModel: _makeSensoryPreferencesViewModel(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'responsavel@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'senha123');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    for (var step = 0; step < 3; step++) {
      final label = step == 2 ? 'Começar' : 'Continuar';
      await tester.tap(find.widgetWithText(FilledButton, label));
      await tester.pumpAndSettle();
    }

    expect(onboardingRepository.completed, isTrue);
    expect(find.text('Como você vai usar o Ninho?'), findsOneWidget);
    expect(find.text('Que bom ter você de volta.'), findsNothing);
  });

  testWidgets('Cadastro cria conta em memória e abre o onboarding', (tester) async {
    // O cadastro com sucesso registra o consentimento via
    // SharedPreferences: sem os valores mockados, o canal não tem
    // resposta no teste e o cadastro nunca sai do loading.
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final authRepository = LocalAuthRepository();
    await tester.pumpWidget(
      NinhoApp(
        startupRepository: DefaultStartupRepository(),
        authRepository: authRepository,
        onboardingRepository: _FakeOnboardingRepository(),
        childProfileRepository: _FakeChildProfileRepository(),
        sensoryPreferencesViewModel: _makeSensoryPreferencesViewModel(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    final signup = find.widgetWithText(TextButton, 'Criar conta');
    await tester.ensureVisible(signup);
    await tester.tap(signup);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Ana');
    await tester.enterText(find.byType(TextField).at(1), 'ana@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'senhaSegura123');
    await tester.enterText(find.byType(TextField).at(3), 'senhaSegura123');
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Criar conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Criar conta'));
    await tester.pumpAndSettle();

    expect(find.text('Um espaço para aprender no seu ritmo'), findsOneWidget);
    expect(find.text('Vamos começar com o básico.'), findsNothing);

    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/login');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'ana@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'senhaSegura123');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Um espaço para aprender no seu ritmo'), findsOneWidget);
    expect(find.text('Que bom ter você de volta.'), findsNothing);
  });

  testWidgets('Seleção de perfil abre o setup da criança', (tester) async {
    await tester.pumpWidget(
      NinhoApp(
        startupRepository: _FakeStartupRepository(),
        authRepository: LocalAuthRepository(),
        onboardingRepository: _FakeOnboardingRepository(completed: true),
        childProfileRepository: _FakeChildProfileRepository(),
        sensoryPreferencesViewModel: _makeSensoryPreferencesViewModel(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Criança/adolescente'));
    await tester.pumpAndSettle();

    expect(
      find.text('Vamos conhecer quem vai usar o Ninho'),
      findsOneWidget,
    );
    expect(find.text('Como você vai usar o Ninho?'), findsNothing);
  });

  testWidgets('Configurar depois leva às preferências e persiste perfil vazio',
      (tester) async {
    final childProfileRepository = _FakeChildProfileRepository();
    await tester.pumpWidget(
      NinhoApp(
        startupRepository: _FakeStartupRepository(),
        authRepository: LocalAuthRepository(),
        onboardingRepository: _FakeOnboardingRepository(completed: true),
        childProfileRepository: childProfileRepository,
        sensoryPreferencesViewModel: _makeSensoryPreferencesViewModel(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Criança/adolescente'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.widgetWithText(TextButton, 'Configurar isso mais tarde'),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(TextButton, 'Configurar isso mais tarde'),
    );
    await tester.pumpAndSettle();

    expect(childProfileRepository.savedProfile?.name, isEmpty);
    expect(childProfileRepository.savedProfile?.isConfigured, isFalse);
    expect(find.text('Preferências sensoriais'), findsOneWidget);
  });

  for (final size in <Size>[
    const Size(1080, 1920),
    const Size(720, 1280),
    const Size(360, 640),
  ]) {
    testWidgets(
      'Splash centraliza a marca em ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        await _pumpSplash(tester, size);

        final viewportCenterX =
            tester.view.physicalSize.width / tester.view.devicePixelRatio / 2;
        final logoRect = tester.getRect(find.bySemanticsLabel('Logo do Ninho'));
        final taglineRect = tester.getRect(
          find.text('Aprender, explorar e crescer no seu ritmo.'),
        );
        final loadingRect = tester.getRect(find.bySemanticsLabel('Carregando'));
        final contentRect = tester.getRect(
          find.ancestor(
            of: find.bySemanticsLabel('Carregando'),
            matching: find.byType(Column),
          ),
        );

        expect(logoRect.center.dx, closeTo(viewportCenterX, 1));
        expect(taglineRect.center.dx, closeTo(viewportCenterX, 1));
        expect(
          (logoRect.top + taglineRect.bottom) / 2,
          closeTo((contentRect.top + loadingRect.top) / 2, 1),
        );
        expect(loadingRect.top, greaterThan(taglineRect.bottom));
        expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

SensoryPreferencesViewModel _makeSensoryPreferencesViewModel() {
  final viewModel = SensoryPreferencesViewModel(
    repository: _FakeSensoryPreferencesRepository(),
  );
  addTearDown(viewModel.dispose);
  return viewModel;
}

Future<void> _pumpSplash(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final viewModel = SplashViewModel(
    startupRepository: _PendingStartupRepository(),
  );
  addTearDown(viewModel.dispose);

  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: SplashScreen(viewModel: viewModel),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 1));
}

class _FakeStartupRepository implements StartupRepository {
  const _FakeStartupRepository();

  @override
  Future<StartupDestination> getInitialDestination() async {
    return StartupDestination.onboarding;
  }
}

class _FakeOnboardingRepository implements OnboardingRepository {
  _FakeOnboardingRepository({this.completed = false});

  bool completed;

  @override
  Future<bool> isCompleted() async => completed;

  @override
  Future<void> markCompleted() async => completed = true;
}

class _PendingStartupRepository implements StartupRepository {
  @override
  Future<StartupDestination> getInitialDestination() =>
      Completer<StartupDestination>().future;
}

class _FakeSensoryPreferencesRepository
    implements SensoryPreferencesRepository {
  SensoryPreferences preferences = SensoryPreferences.defaults;

  @override
  Future<SensoryPreferences?> getPreferences() async => preferences;

  @override
  Future<void> savePreferences(SensoryPreferences preferences) async {
    this.preferences = preferences;
  }
}

class _FakeChildProfileRepository implements ChildProfileRepository {
  ChildProfile? _profile;

  ChildProfile? get savedProfile => _profile;

  @override
  Future<ChildProfile?> getProfile() async => _profile;

  @override
  Future<void> saveProfile(ChildProfile profile) async {
    _profile = profile;
  }

  @override
  Future<void> clearProfile() async {
    _profile = null;
  }
}
