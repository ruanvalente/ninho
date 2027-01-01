import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/activity_session_repository.dart';
import 'package:ninho/viewmodels/progress_view_model.dart';
import 'package:ninho/views/screens/progress/progress_screen.dart';
import 'package:ninho/views/widgets/ninho_app_shell.dart';

ActivitySession _session({
  String activityId = 'pares',
  DateTime? finishedAt,
}) {
  final activity = demoActivities.firstWhere(
    (item) => item.id == activityId,
  );
  final end = finishedAt ?? DateTime(2026, 11, 27, 10);
  return ActivitySession(
    activity: activity,
    startedAt: end.subtract(const Duration(minutes: 5)),
    finishedAt: end,
    totalSteps: 3,
    completedSteps: 3,
  );
}

Future<InMemoryActivitySessionRepository> _seededRepository() async {
  final repository = InMemoryActivitySessionRepository();
  await repository.save(_session(finishedAt: DateTime(2026, 11, 27, 10)));
  await repository.save(
    _session(finishedAt: DateTime(2026, 11, 27, 18), activityId: 'objeto'),
  );
  await repository.save(_session(finishedAt: DateTime(2026, 11, 24, 10)));
  await repository.save(_session(finishedAt: DateTime(2026, 11, 20, 10)));
  return repository;
}

void main() {
  testWidgets('Filtro e métricas funcionam em 320 dp com texto a 200%', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpScreen(tester, await _seededRepository(), ShellProfile.child);

    await _tap(tester, find.text('Tudo'));
    expect(find.text('3 dias com atividades no total'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('Atividades recentes'), findsNothing);
    await _tap(tester, find.text('Esta semana'));
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Filtro selecionado tem fundo e rótulo legíveis em alto contraste', (tester) async {
    final vm = ProgressViewModel(
      repository: await _seededRepository(),
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(vm.dispose);
    final theme = AppTheme.highContrast();
    await tester.pumpWidget(MaterialApp(
      theme: theme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(highContrast: true),
        child: child!,
      ),
      home: ProgressScreen(viewModel: vm, profile: ShellProfile.child),
    ));
    await tester.pumpAndSettle();

    final filter = find.widgetWithText(FilterChip, 'Esta semana');
    final widget = tester.widget<FilterChip>(filter);
    expect(widget.selected, isTrue);
    expect(widget.selectedColor, theme.colorScheme.primary);
    final chipTheme = ChipTheme.of(tester.element(filter));
    final label = tester.widget<Text>(find.text('Esta semana'));
    expect(label.style?.color, theme.colorScheme.onPrimary);
    final otherLabel = tester.widget<Text>(find.text('Tudo'));
    expect(otherLabel.style?.color, theme.colorScheme.onSurface);
    expect(chipTheme.checkmarkColor, theme.colorScheme.onPrimary);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Progresso da criança mostra métricas reais da semana',
      (tester) async {
    await _pumpScreen(tester, await _seededRepository(), ShellProfile.child);

    expect(find.text('Seu progresso'), findsOneWidget);
    expect(find.text('Esta semana'), findsOneWidget);
    expect(find.text('Tudo'), findsOneWidget);
    expect(find.text('Atividades realizadas'), findsOneWidget);
    expect(find.text('Tempo junto'), findsOneWidget);
    expect(find.text('Dias ativos'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('15 min'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('2 de 7 dias com atividades esta semana'),
        findsOneWidget);
    expect(find.text('Você praticou memória 2 vezes esta semana.'),
        findsOneWidget);
    expect(find.text('Por categoria'), findsNothing);
    expect(find.text('Atividades recentes'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Filtro Tudo inclui sessões de semanas anteriores',
      (tester) async {
    await _pumpScreen(tester, await _seededRepository(), ShellProfile.child);

    await _tap(tester, find.text('Tudo'));

    expect(find.text('4'), findsOneWidget);
    expect(find.text('3 dias com atividades no total'), findsOneWidget);
    expect(find.text('Você praticou memória 3 vezes no total.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'card de Progresso nunca expõe "%" em texto ou semântica, com ou sem barra',
      (tester) async {
    await _pumpScreen(tester, await _seededRepository(), ShellProfile.child);

    // "Esta semana": the bar is shown (denominator 7 declared in the label).
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    _expectNoPercent(tester);

    await _tap(tester, find.text('Tudo'));

    // "Tudo": no bar (no declared denominator) and still no "%".
    expect(find.byType(LinearProgressIndicator), findsNothing);
    _expectNoPercent(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Progresso do responsável mostra categoria e recentes',
      (tester) async {
    await _pumpScreen(
      tester,
      await _seededRepository(),
      ShellProfile.guardian,
      historyRoute: true,
    );

    expect(find.text('Progresso da criança'), findsOneWidget);
    expect(find.text('Por categoria'), findsOneWidget);
    expect(find.text('Memória'), findsWidgets);
    expect(find.text('2 vezes'), findsOneWidget);
    expect(find.text('Atividades recentes'), findsOneWidget);
    expect(find.text('Encontre os Pares'), findsWidgets);
    expect(find.text('Ver histórico'), findsOneWidget);

    await _tap(tester, find.text('Ver histórico'));

    expect(find.text('Destino: Histórico'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sem sessões mostra vazio com filtro e sem tom de culpa',
      (tester) async {
    await _pumpScreen(
      tester,
      InMemoryActivitySessionRepository(),
      ShellProfile.child,
    );

    expect(find.text('Nada por aqui ainda.'), findsOneWidget);
    expect(
      find.text('Quando terminar uma atividade, seu progresso aparece aqui.'),
      findsOneWidget,
    );
    expect(find.text('Esta semana'), findsOneWidget);
    for (final label in <String>[
      'diagnóstico',
      'clínico',
      'melhorou',
      'ranking',
    ]) {
      expect(find.textContaining(label), findsNothing, reason: label);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('recarrega ao voltar do catálogo após concluir uma atividade',
      (tester) async {
    final repository = InMemoryActivitySessionRepository();
    await _pumpScreen(
      tester,
      repository,
      ShellProfile.child,
      activitiesRoute: true,
    );

    expect(find.text('Nada por aqui ainda.'), findsOneWidget);

    await _tap(tester, find.text('Explorar atividades'));
    expect(find.text('Destino: Atividades'), findsOneWidget);

    await _tap(tester, find.text('Concluir atividade'));

    expect(find.text('Seu progresso'), findsOneWidget);
    expect(find.text('5 min'), findsOneWidget);
    expect(find.text('1 de 7 dias com atividades esta semana'),
        findsOneWidget);
    expect(find.text('Esta semana'), findsOneWidget);
    expect(find.text('Nada por aqui ainda.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('voltar do catálogo sem concluir mantém o estado vazio',
      (tester) async {
    await _pumpScreen(
      tester,
      InMemoryActivitySessionRepository(),
      ShellProfile.child,
      activitiesRoute: true,
    );

    await _tap(tester, find.text('Explorar atividades'));
    await _tap(tester, find.text('Voltar'));

    expect(find.text('Nada por aqui ainda.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Falha de carregamento mostra erro e permite tentar de novo',
      (tester) async {
    final repository = _FailingRepository();
    await _pumpScreen(tester, repository, ShellProfile.child);

    expect(find.text('Não foi possível carregar agora'), findsOneWidget);
    expect(
      find.text(
        'Ops, não conseguimos carregar seu progresso. Tente novamente em instantes.',
      ),
      findsOneWidget,
    );

    repository.shouldFail = false;
    await _tap(tester, find.text('Tentar novamente'));

    expect(find.text('Nada por aqui ainda.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Carregamento é discreto e respeita redução de movimento',
      (tester) async {
    final completer = Completer<List<ActivitySession>>();
    await _pumpScreen(
      tester,
      _SlowRepository(completer),
      ShellProfile.child,
      mediaQuery: const MediaQueryData(disableAnimations: true),
      settle: false,
    );

    expect(find.bySemanticsLabel('Carregando progresso'), findsOneWidget);
    expect(find.text('Preparando seu progresso...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.hourglass_top_outlined), findsOneWidget);
  });

  testWidgets('recarrega ao ativar a aba depois de concluir uma atividade',
      (tester) async {
    final repository = InMemoryActivitySessionRepository();
    await repository.save(_session(finishedAt: DateTime(2026, 11, 27, 10)));
    final viewModel = ProgressViewModel(
      repository: repository,
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(viewModel.dispose);

    await _pumpWithVisibility(tester, viewModel, active: false);
    expect(find.text('2'), findsNothing);
    expect(find.text('5 min'), findsOneWidget);

    await repository.save(
      _session(finishedAt: DateTime(2026, 11, 27, 18), activityId: 'objeto'),
    );
    await _pumpWithVisibility(tester, viewModel, active: true);

    expect(find.text('2'), findsOneWidget);
    expect(find.text('10 min'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('refresh na ativação preserva o filtro selecionado',
      (tester) async {
    final repository = await _seededRepository();
    final viewModel = ProgressViewModel(
      repository: repository,
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(viewModel.dispose);

    await _pumpWithVisibility(tester, viewModel, active: false);
    await _tap(tester, find.text('Tudo'));
    expect(find.text('4'), findsOneWidget);

    await repository.save(_session(finishedAt: DateTime(2026, 11, 27, 20)));
    await _pumpWithVisibility(tester, viewModel, active: true);

    expect(find.text('5'), findsOneWidget);
    expect(find.text('Tudo'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('falha no refresh com conteúdo mantém os números exibidos',
      (tester) async {
    final repository = _FailingAfterFirstLoadRepository(
      await _seededRepository(),
    );
    final viewModel = ProgressViewModel(
      repository: repository,
      now: () => DateTime(2026, 11, 27, 12),
    );
    addTearDown(viewModel.dispose);

    await _pumpWithVisibility(tester, viewModel, active: false);
    expect(find.text('3'), findsOneWidget);

    await _pumpWithVisibility(tester, viewModel, active: true);

    expect(find.text('3'), findsOneWidget);
    expect(find.text('Não foi possível carregar agora'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpWithVisibility(
  WidgetTester tester,
  ProgressViewModel viewModel, {
  required bool active,
}) async {
  await tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(),
      child: MaterialApp(
        theme: AppTheme.light(),
        home: ShellTabVisibility(
          active: active,
          child: ProgressScreen(
            viewModel: viewModel,
            profile: ShellProfile.child,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpScreen(
  WidgetTester tester,
  ActivitySessionRepository repository,
  ShellProfile profile, {
  MediaQueryData? mediaQuery,
  bool historyRoute = false,
  bool activitiesRoute = false,
  bool settle = true,
}) async {
  final viewModel = ProgressViewModel(
    repository: repository,
    now: () => DateTime(2026, 11, 27, 12),
  );
  addTearDown(viewModel.dispose);

  await tester.pumpWidget(
    MediaQuery(
      data: mediaQuery ?? const MediaQueryData(),
      child: MaterialApp(
        theme: AppTheme.light(),
        initialRoute: '/progresso',
        routes: <String, WidgetBuilder>{
          '/progresso': (_) =>
              ProgressScreen(viewModel: viewModel, profile: profile),
          if (historyRoute)
            '/historico': (_) => const Scaffold(
                  body: Text('Destino: Histórico'),
                ),
          if (activitiesRoute)
            '/atividades': (context) => Scaffold(
                  body: Column(
                    children: [
                      const Text('Destino: Atividades'),
                      TextButton(
                        onPressed: () async {
                          await repository.save(_session());
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: const Text('Concluir atividade'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Voltar'),
                      ),
                    ],
                  ),
                ),
        },
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Fails if any visible text or any semantics label/value on the screen
/// contains "%" (F-02). [NinhoProgress] always emits a "%" semanticsValue,
/// so the Progress card must keep it neutralized (ExcludeSemantics) in
/// every variant — this test locks that guarantee.
void _expectNoPercent(WidgetTester tester) {
  expect(find.textContaining('%'), findsNothing);
  final semantics = tester.ensureSemantics();
  final texts = <String>[];
  bool visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.label.isNotEmpty) texts.add(data.label);
    if (data.value.isNotEmpty) texts.add(data.value);
    node.visitChildren(visit);
    return true;
  }

  final root = RendererBinding.instance.rootPipelineOwner.semanticsOwner
      ?.rootSemanticsNode;
  if (root != null) visit(root);
  expect(
    texts.where((text) => text.contains('%')),
    isEmpty,
    reason: 'semântica com "%": $texts',
  );
  semantics.dispose();
}

class _FailingRepository implements ActivitySessionRepository {
  bool shouldFail = true;

  @override
  Future<List<ActivitySession>> load() async {
    if (shouldFail) throw StateError('falha de leitura');
    return <ActivitySession>[];
  }

  @override
  Future<void> save(ActivitySession session) async {}

  @override
  Future<void> clear() async {}
}

class _SlowRepository implements ActivitySessionRepository {
  _SlowRepository(this.completer);

  final Completer<List<ActivitySession>> completer;

  @override
  Future<List<ActivitySession>> load() => completer.future;

  @override
  Future<void> save(ActivitySession session) async {}

  @override
  Future<void> clear() async {}
}

class _FailingAfterFirstLoadRepository implements ActivitySessionRepository {
  _FailingAfterFirstLoadRepository(this._inner);

  final ActivitySessionRepository _inner;
  var _loaded = false;

  @override
  Future<List<ActivitySession>> load() async {
    if (_loaded) throw StateError('falha de leitura');
    _loaded = true;
    return _inner.load();
  }

  @override
  Future<void> save(ActivitySession session) => _inner.save(session);

  @override
  Future<void> clear() => _inner.clear();
}
