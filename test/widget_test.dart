import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/app.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/splash_view_model.dart';
import 'package:ninho/views/screens/splash/splash_screen.dart';

void main() {
  testWidgets('Splash exibe marca e navega para onboarding', (tester) async {
    await tester.pumpWidget(
      const NinhoApp(
        startupRepository: _FakeStartupRepository(),
        authRepository: LocalAuthRepository(),
      ),
    );

    expect(find.text('Ninho'), findsOneWidget);
    expect(
      find.text('Aprender, explorar e crescer no seu ritmo.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('Onboarding em construção.'), findsOneWidget);
  });

  testWidgets('Splash direciona o primeiro acesso para login', (tester) async {
    await tester.pumpWidget(
      const NinhoApp(
        startupRepository: DefaultStartupRepository(),
        authRepository: LocalAuthRepository(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('Que bom ter você de volta.'), findsOneWidget);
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

class _PendingStartupRepository implements StartupRepository {
  @override
  Future<StartupDestination> getInitialDestination() =>
      Completer<StartupDestination>().future;
}
