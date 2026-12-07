import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/repositories/startup_repository.dart';
import 'package:ninho/viewmodels/splash_view_model.dart';
import 'package:ninho/views/screens/splash/splash_screen.dart';

void main() {
  testWidgets('exibe marca, frase e indicador de carregamento ao iniciar',
      (tester) async {
    final viewModel = SplashViewModel(
      startupRepository: _PendingStartupRepository(),
    );
    addTearDown(viewModel.dispose);

    await _pumpSplash(tester, viewModel);
    await tester.pump(const Duration(milliseconds: 1));

    expect(find.text('Ninho'), findsOneWidget);
    expect(
      find.text('Aprender, explorar e crescer no seu ritmo.'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Logo do Ninho'), findsOneWidget);
    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final entry in <(StartupDestination, String)>[
    (StartupDestination.onboarding, 'Onboarding'),
    (StartupDestination.login, 'Login'),
    (StartupDestination.home, 'Home'),
    (StartupDestination.accountCleanup, 'Limpeza pendente'),
  ]) {
    testWidgets('navega para ${entry.$2} quando a inicialização conclui',
        (tester) async {
      final viewModel = SplashViewModel(
        startupRepository: _FakeStartupRepository(entry.$1),
      );
      addTearDown(viewModel.dispose);

      await _pumpSplash(tester, viewModel);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();

      expect(find.text(entry.$2), findsOneWidget);
      expect(find.text('Ninho'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('falha ao iniciar permite tentar novamente sem abrir o login',
      (tester) async {
    final viewModel = SplashViewModel(
      startupRepository: _FailsOnceStartupRepository(),
    );
    addTearDown(viewModel.dispose);
    await _pumpSplash(tester, viewModel);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsNothing);
    await tester.tap(find.text('Tentar novamente'));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('navega assim que o repositório retorna, sem tempo mínimo', (
    tester,
  ) async {
    final repo = _PendingStartupRepository();
    final viewModel = SplashViewModel(startupRepository: repo);
    addTearDown(viewModel.dispose);

    await _pumpSplash(tester, viewModel);
    expect(find.text('Ninho'), findsOneWidget);
    final started = tester.binding.clock.now();
    repo.result.complete(StartupDestination.onboarding);

    await tester.pump();
    await tester.pumpAndSettle(const Duration(milliseconds: 16));
    expect(tester.binding.clock.now().difference(started).inMilliseconds, lessThan(1000));

    expect(find.text('Onboarding'), findsOneWidget);
    expect(find.text('Ninho'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('movimento reduzido mantém um indicador estático', (tester) async {
    final viewModel = SplashViewModel(
      startupRepository: _PendingStartupRepository(),
    );
    addTearDown(viewModel.dispose);

    await _pumpSplash(tester, viewModel, reduceMotion: true);

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.hourglass_empty), findsOneWidget);
    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
  });

  testWidgets('não navega enquanto a inicialização não conclui',
      (tester) async {
    final viewModel = SplashViewModel(
      startupRepository: _PendingStartupRepository(),
    );
    addTearDown(viewModel.dispose);

    await _pumpSplash(tester, viewModel);
    // Sem pumpAndSettle: o CircularProgressIndicator indeterminado anima
    // para sempre e o settle nunca acontece. A inicialização nunca conclui
    // (repositório pendente), então avançar o relógio não navega.
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Ninho'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpSplash(
  WidgetTester tester,
  SplashViewModel viewModel, {
  bool reduceMotion = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: SplashScreen(viewModel: viewModel),
      ),
      routes: <String, WidgetBuilder>{
        '/onboarding': (_) => const _DestinationScreen(label: 'Onboarding'),
        '/login': (_) => const _DestinationScreen(label: 'Login'),
        '/home': (_) => const _DestinationScreen(label: 'Home'),
        '/limpeza-pendente': (_) =>
            const _DestinationScreen(label: 'Limpeza pendente'),
      },
    ),
  );
}

class _DestinationScreen extends StatelessWidget {
  const _DestinationScreen({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(label)));
  }
}

class _FakeStartupRepository implements StartupRepository {
  const _FakeStartupRepository(this.destination);

  final StartupDestination destination;

  @override
  Future<StartupDestination> getInitialDestination() async => destination;
}

class _PendingStartupRepository implements StartupRepository {
  final result = Completer<StartupDestination>();

  @override
  Future<StartupDestination> getInitialDestination() => result.future;
}

class _FailsOnceStartupRepository implements StartupRepository {
  bool _hasFailed = false;

  @override
  Future<StartupDestination> getInitialDestination() async {
    if (!_hasFailed) {
      _hasFailed = true;
      throw StateError('Simulated storage failure');
    }
    return StartupDestination.login;
  }
}
