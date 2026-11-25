import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/app.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/splash_view_model.dart';
import 'package:ninho/views/screens/splash/splash_screen.dart';

void main() {
  testWidgets('Splash exibe marca e navega para onboarding', (tester) async {
    await tester.pumpWidget(
      NinhoApp(
        startupRepository: _FakeStartupRepository(),
        authRepository: LocalAuthRepository(),
        onboardingRepository: _FakeOnboardingRepository(),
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
      ),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('Que bom ter você de volta.'), findsOneWidget);
  });

  testWidgets('Onboarding concluído abre seleção de perfil sem repetir etapas',
      (tester) async {
    await tester.pumpWidget(
      NinhoApp(
        startupRepository: _FakeStartupRepository(),
        authRepository: LocalAuthRepository(),
        onboardingRepository: _FakeOnboardingRepository(completed: true),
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
    final authRepository = LocalAuthRepository();
    await tester.pumpWidget(
      NinhoApp(
        startupRepository: DefaultStartupRepository(),
        authRepository: authRepository,
        onboardingRepository: _FakeOnboardingRepository(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Criar conta'));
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

  testWidgets('Seleção de perfil habilitada abre o início', (tester) async {
    await tester.pumpWidget(
      NinhoApp(
        startupRepository: _FakeStartupRepository(),
        authRepository: LocalAuthRepository(),
        onboardingRepository: _FakeOnboardingRepository(completed: true),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Criança/adolescente'));
    await tester.pumpAndSettle();

    expect(find.text('Início em construção.'), findsOneWidget);
    expect(find.text('Como você vai usar o Ninho?'), findsNothing);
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
