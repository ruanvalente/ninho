import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/repositories/onboarding_repository.dart';
import 'package:ninho/viewmodels/onboarding_view_model.dart';
import 'package:ninho/views/screens/onboarding/onboarding_screen.dart';
import 'package:ninho/views/widgets/entry_illustration_panel.dart';

void main() {
  testWidgets('Onboarding apresenta as três etapas com progresso acessível',
      (tester) async {
    await _pumpOnboarding(tester, FakeOnboardingRepository());

    expect(find.text('Um espaço para aprender no seu ritmo'), findsOneWidget);
    expect(find.bySemanticsLabel('Etapa 1 de 3'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Continuar'), findsOneWidget);
    expect(find.text('Já tenho uma conta'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Continuar'));
    await tester.pumpAndSettle();

    expect(find.text('Organize seu dia de forma visual'), findsOneWidget);
    expect(find.bySemanticsLabel('Etapa 2 de 3'), findsOneWidget);
    expect(find.text('Um espaço para aprender no seu ritmo'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Continuar'));
    await tester.pumpAndSettle();

    expect(find.text('Cada pequena conquista importa'), findsOneWidget);
    expect(find.bySemanticsLabel('Etapa 3 de 3'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Começar'), findsOneWidget);
    expect(
      find.widgetWithText(TextButton, 'Já tenho uma conta'),
      findsOneWidget,
    );
  });

  testWidgets('Começar persiste a conclusão e abre seleção de perfil',
      (tester) async {
    final repository = FakeOnboardingRepository();
    await _pumpOnboarding(tester, repository);
    await _advanceToLastStep(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Começar'));
    await tester.pumpAndSettle();

    expect(repository.markCalls, 1);
    expect(find.text('Seleção de perfil'), findsOneWidget);
    expect(find.text('Cada pequena conquista importa'), findsNothing);
  });

  testWidgets('Já tenho uma conta abre login sem voltar ao onboarding',
      (tester) async {
    final repository = FakeOnboardingRepository();
    await _pumpOnboarding(tester, repository);
    final login = find.widgetWithText(TextButton, 'Já tenho uma conta');
    await tester.ensureVisible(login);
    await tester.tap(login);
    await tester.pumpAndSettle();

    expect(repository.markCalls, 1);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Cada pequena conquista importa'), findsNothing);
  });

  testWidgets('Conclusão anterior leva direto para seleção de perfil',
      (tester) async {
    final repository = FakeOnboardingRepository(completed: true);
    await _pumpOnboarding(tester, repository);
    await tester.pumpAndSettle();

    expect(repository.markCalls, 0);
    expect(find.text('Seleção de perfil'), findsOneWidget);
    expect(find.text('Um espaço para aprender no seu ritmo'), findsNothing);
  });

  testWidgets('Falha ao carregar mostra mensagem humana e permite tentar',
      (tester) async {
    final repository = FakeOnboardingRepository(failOnRead: true);
    await _pumpOnboarding(tester, repository);
    await tester.pumpAndSettle();

    const message = 'Não foi possível abrir o onboarding. Tente novamente.';
    expect(find.text(message), findsOneWidget);
    expect(
      find.widgetWithText(OutlinedButton, 'Tentar novamente'),
      findsOneWidget,
    );

    repository.failOnRead = false;
    final retry = find.widgetWithText(OutlinedButton, 'Tentar novamente');
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();

    expect(find.text(message), findsNothing);
    expect(find.text('Um espaço para aprender no seu ritmo'), findsOneWidget);
  });

  testWidgets('Tentar novamente conclui após falha ao salvar', (tester) async {
    final repository = FakeOnboardingRepository(failOnWrite: true);
    await _pumpOnboarding(tester, repository);
    await _advanceToLastStep(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Começar'));
    await tester.pumpAndSettle();

    expect(repository.markCalls, 1);
    expect(
      find.text('Não foi possível salvar seu progresso. Tente novamente.'),
      findsOneWidget,
    );
    expect(find.text('Seleção de perfil'), findsNothing);

    repository.failOnWrite = false;
    await tester.ensureVisible(
      find.widgetWithText(OutlinedButton, 'Tentar novamente'),
    );
    await tester.pumpAndSettle();
    final retry = find.widgetWithText(OutlinedButton, 'Tentar novamente');
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();

    expect(repository.markCalls, 2);
    expect(find.text('Seleção de perfil'), findsOneWidget);
  });

  testWidgets('Boas-vindas exibe painel acima do título e ação no rodapé', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpOnboarding(tester, FakeOnboardingRepository());

    final headlineRect = tester.getRect(
      find.text('Um espaço para aprender no seu ritmo'),
    );
    final safeAreaRect = tester.getRect(
      find.ancestor(
        of: find.text('Um espaço para aprender no seu ritmo'),
        matching: find.byType(SafeArea),
      ),
    );
    final panel = tester.getRect(find.byType(EntryIllustrationPanel));
    final button = tester.getRect(find.widgetWithText(FilledButton, 'Continuar'));

    expect(panel.center.dx, closeTo(headlineRect.center.dx, 1));
    expect(button.center.dx, closeTo(headlineRect.center.dx, 1));
    expect(panel.bottom, lessThan(headlineRect.top));
    expect(button.top, greaterThan(safeAreaRect.center.dy));
    expect(button.bottom, lessThan(safeAreaRect.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Marca e navegação cabem em paisagem com fonte ampliada', (tester) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpOnboarding(
      tester,
      FakeOnboardingRepository(),
      textScale: 3.2,
    );

    final panel = find.byType(EntryIllustrationPanel);
    final wordmark = find.text('ninho');
    final art = find.descendant(of: panel, matching: find.byType(Image));
    expect(tester.getRect(wordmark).bottom, lessThan(tester.getRect(art).top));
    expect(tester.getSize(art).height, greaterThan(0));
    expect(tester.takeException(), isNull);

    final next = find.widgetWithText(FilledButton, 'Continuar');
    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('Organize seu dia de forma visual'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Redução de movimento não gera exceção nas transições',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await _pumpOnboarding(tester, FakeOnboardingRepository());
    await tester.tap(find.widgetWithText(FilledButton, 'Continuar'));
    await tester.pumpAndSettle();

    expect(find.text('Organize seu dia de forma visual'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpOnboarding(
  WidgetTester tester,
  FakeOnboardingRepository repository, {
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: OnboardingScreen(
        viewModel: OnboardingViewModel(repository: repository),
      ),
      routes: {
        '/profile-selection': (_) =>
            const Scaffold(body: Text('Seleção de perfil')),
        '/login': (_) => const Scaffold(body: Text('Login')),
      },
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _advanceToLastStep(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Continuar'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Continuar'));
  await tester.pumpAndSettle();
}

class FakeOnboardingRepository implements OnboardingRepository {
  FakeOnboardingRepository({
    this.completed = false,
    this.failOnRead = false,
    this.failOnWrite = false,
  });

  bool completed;
  bool failOnRead;
  bool failOnWrite;
  int markCalls = 0;

  @override
  Future<bool> isCompleted() async {
    if (failOnRead) throw StateError('unavailable');
    return completed;
  }

  @override
  Future<void> markCompleted() async {
    markCalls += 1;
    if (failOnWrite) throw StateError('unavailable');
    completed = true;
  }
}
