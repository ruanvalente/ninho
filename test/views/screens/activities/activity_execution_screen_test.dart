import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/viewmodels/activity_session_view_model.dart';
import 'package:ninho/views/screens/activities/activity_execution_screen.dart';

void main() {
  testWidgets('Execução mostra progresso e instrução sem linguagem clínica',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpScreen(tester, viewModel);

    expect(find.text('Encontre os Pares'), findsOneWidget);
    expect(find.text('Etapa 1'), findsOneWidget);
    expect(find.text('Observe as figuras com calma.'), findsOneWidget);
    final progress =
        tester.widget<Semantics>(find.bySemanticsLabel('Etapa 1 de 3'));
    expect(progress.properties.role, ui.SemanticsRole.progressBar);
    expect(progress.properties.value, '1');
    expect(progress.properties.maxValue, '3');
    expect(find.text('Entendi, continuar'), findsOneWidget);
    expect(find.textContaining('clínico'), findsNothing);
    expect(find.textContaining('diagnóstico'), findsNothing);
    expect(find.textContaining('pontuação'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Avançar etapas conclui a atividade com feedback sereno',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.text('Entendi, continuar'));
    expect(find.text('Etapa 2'), findsOneWidget);
    expect(find.text('Vire duas cartas e compare o que aparece.'), findsOneWidget);

    await _tap(tester, find.text('Entendi, continuar'));
    expect(find.text('Concluir atividade'), findsOneWidget);
    expect(find.bySemanticsLabel('Etapa 3 de 3'), findsOneWidget);

    await _tap(tester, find.text('Concluir atividade'));

    expect(find.text('Você completou a atividade.'), findsOneWidget);
    expect(find.text('Brincadeira concluída com serenidade'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Brincadeira concluída com serenidade'),
      findsOneWidget,
    );
    final announcement = tester.widget<Semantics>(
      find.bySemanticsLabel(
        'Você completou a atividade. Cada passo no seu ritmo já é uma conquista.',
      ),
    );
    expect(announcement.properties.liveRegion, isTrue);
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'resultado-atividade',
    );
    expect(find.text('Memórias da brincadeira'), findsOneWidget);
    expect(find.text('Tempo no seu ritmo'), findsOneWidget);
    expect(find.text('Etapas percorridas'), findsOneWidget);
    expect(find.text('3 de 3'), findsOneWidget);
    expect(find.text('Sem contagem de erros'), findsOneWidget);
    expect(find.text('Fazer novamente'), findsOneWidget);
    expect(find.text('Voltar para atividades'), findsOneWidget);
    expect(find.textContaining('clínico'), findsNothing);
    expect(find.textContaining('diagnóstico'), findsNothing);
    expect(find.textContaining('pontuação'), findsNothing);
    expect(find.textContaining('acertos'), findsNothing);
    expect(find.textContaining('tentativas'), findsNothing);
    expect(viewModel.session, isNotNull);
    expect(viewModel.session!.completedSteps, 3);

    await _tap(tester, find.byKey(const Key('sair-atividade')));

    expect(find.text('Detalhe da atividade'), findsOneWidget);
    expect(find.text('Sair da atividade?'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Celebração mostra o tempo real da sessão', (tester) async {
    final startedAt = DateTime.utc(2026, 11, 27, 10);
    var now = startedAt;
    final viewModel = _makeViewModel(now: () => now);
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.text('Entendi, continuar'));
    await _tap(tester, find.text('Entendi, continuar'));
    now = startedAt.add(const Duration(minutes: 3));
    await _tap(tester, find.text('Concluir atividade'));

    expect(find.text('3 min'), findsOneWidget);
    expect(find.bySemanticsLabel('Tempo no seu ritmo: 3 min'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Menos de um minuto é apresentado sem arredondar para cima',
      (tester) async {
    final startedAt = DateTime.utc(2026, 11, 27, 10);
    var now = startedAt;
    final viewModel = _makeViewModel(now: () => now);
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.text('Entendi, continuar'));
    await _tap(tester, find.text('Entendi, continuar'));
    now = startedAt.add(const Duration(seconds: 59));
    await _tap(tester, find.text('Concluir atividade'));

    expect(find.text('menos de 1 min'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Um minuto completo é apresentado como 1 min', (tester) async {
    final startedAt = DateTime.utc(2026, 11, 27, 10);
    var now = startedAt;
    final viewModel = _makeViewModel(now: () => now);
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.text('Entendi, continuar'));
    await _tap(tester, find.text('Entendi, continuar'));
    now = startedAt.add(const Duration(minutes: 1));
    await _tap(tester, find.text('Concluir atividade'));

    expect(find.text('1 min'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Fazer novamente reinicia a sessão sem trocar de tela',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.text('Entendi, continuar'));
    await _tap(tester, find.text('Entendi, continuar'));
    await _tap(tester, find.text('Concluir atividade'));
    await _tap(tester, find.text('Fazer novamente'));

    expect(find.text('Etapa 1'), findsOneWidget);
    expect(find.text('Observe as figuras com calma.'), findsOneWidget);
    expect(find.text('Você completou a atividade.'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Voltar para atividades devolve o resultado ao detalhe',
      (tester) async {
    final viewModel = _makeViewModel();
    late Future<bool?> executionResult;
    await _pumpScreen(
      tester,
      viewModel,
      onPushed: (result) => executionResult = result,
    );

    await _tap(tester, find.text('Entendi, continuar'));
    await _tap(tester, find.text('Entendi, continuar'));
    await _tap(tester, find.text('Concluir atividade'));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    await _tap(tester, find.text('Voltar para atividades'));

    expect(await executionResult, isTrue);
    expect(find.text('Detalhe da atividade'), findsOneWidget);
    expect(find.text('Você completou a atividade.'), findsNothing);
    expect(navigator.canPop(), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sair pede confirmação e permite continuar a atividade',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.byKey(const Key('sair-atividade')));

    expect(find.text('Sair da atividade?'), findsOneWidget);
    expect(
      find.text('Seu progresso desta atividade poderá ser perdido.'),
      findsOneWidget,
    );
    expect(find.text('Continuar atividade'), findsOneWidget);
    expect(find.text('Sair'), findsOneWidget);

    await _tap(tester, find.text('Continuar atividade'));

    expect(find.text('Observe as figuras com calma.'), findsOneWidget);
    expect(find.text('Sair da atividade?'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Botão voltar do sistema pede confirmação antes de sair',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.byType(BackButton));

    expect(find.text('Sair da atividade?'), findsOneWidget);
    expect(find.text('Observe as figuras com calma.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Confirmar saída volta para a tela anterior', (tester) async {
    final viewModel = _makeViewModel();
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.byKey(const Key('sair-atividade')));
    await _tap(tester, find.text('Sair'));

    expect(find.text('Detalhe da atividade'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Modal é anunciado como alerta e não fecha ao tocar fora',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.byKey(const Key('sair-atividade')));

    final dialog = tester.widget<Dialog>(find.byType(Dialog));
    expect(dialog.semanticsRole, ui.SemanticsRole.alertDialog);
    expect(
      tester.widget<AlertDialog>(find.byType(AlertDialog)).semanticLabel,
      'Sair da atividade?',
    );
    expect(
      find.ancestor(
        of: find.text('Seu progresso desta atividade poderá ser perdido.'),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.role == ui.SemanticsRole.alertDialog,
        ),
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).dismissible,
      isFalse,
    );

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('Sair da atividade?'), findsOneWidget);
    expect(find.text('Observe as figuras com calma.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Foco inicial e Tab mantêm a ação segura como primeira escolha',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.byKey(const Key('sair-atividade')));

    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'continuar-atividade',
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'confirmar-saida-atividade',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Enter na ação segura fecha o modal sem sair da atividade',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.byKey(const Key('sair-atividade')));

    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'continuar-atividade',
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.text('Sair da atividade?'), findsNothing);
    expect(find.text('Observe as figuras com calma.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cancelar a confirmação devolve o foco ao botão de sair',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.byKey(const Key('sair-atividade')));
    await _tap(tester, find.text('Continuar atividade'));

    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'sair-atividade',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Exibe carregamento sereno antes de iniciar a atividade',
      (tester) async {
    final completer = Completer<Activity?>();
    final viewModel = _makeViewModel(
      activityRepository: _FakeActivityRepository(completer: completer),
    );
    await _pumpScreen(tester, viewModel, settle: false);

    expect(find.bySemanticsLabel('Carregando atividade'), findsOneWidget);
    expect(find.text('Preparando a atividade...'), findsOneWidget);

    completer.complete(demoActivities.first);
    await tester.pumpAndSettle();

    expect(find.text('Observe as figuras com calma.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Falha no carregamento oferece tentativa humanizada',
      (tester) async {
    final repository = _FakeActivityRepository(shouldFail: true);
    final viewModel = _makeViewModel(activityRepository: repository);
    await _pumpScreen(tester, viewModel);

    expect(find.text('Não foi possível preparar a atividade'), findsOneWidget);
    expect(
      find.text(
        'Ops, não conseguimos preparar a atividade. Tente novamente em instantes.',
      ),
      findsOneWidget,
    );
    expect(find.text('Tentar novamente'), findsOneWidget);

    repository.shouldFail = false;
    await _tap(tester, find.text('Tentar novamente'));

    expect(find.text('Observe as figuras com calma.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpScreen(
  WidgetTester tester,
  ActivitySessionViewModel viewModel, {
  bool settle = true,
  void Function(Future<bool?> result)? onPushed,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      initialRoute: '/detalhe',
      routes: <String, WidgetBuilder>{
        '/execucao': (_) => ActivityExecutionScreen(viewModel: viewModel),
        '/detalhe': (_) => const Scaffold(body: Text('Detalhe da atividade')),
      },
    ),
  );
  addTearDown(viewModel.dispose);
  await tester.pump();
  final result = tester
      .state<NavigatorState>(find.byType(Navigator))
      .pushNamed<bool>('/execucao');
  onPushed?.call(result);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  if (settle) await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

ActivitySessionViewModel _makeViewModel({
  ActivityRepository? activityRepository,
  DateTime Function()? now,
}) {
  return ActivitySessionViewModel(
    activityRepository: activityRepository ?? const InMemoryActivityRepository(),
    activityId: 'pares',
    now: now,
  );
}

class _FakeActivityRepository implements ActivityRepository {
  _FakeActivityRepository({this.shouldFail = false, this.completer});

  bool shouldFail;
  final Completer<Activity?>? completer;

  @override
  Future<List<Activity>> getActivities() async => demoActivities;

  @override
  Future<Activity?> getActivityById(String id) async {
    if (shouldFail) throw StateError('falha de leitura');
    if (completer != null) return completer!.future;
    return demoActivities.firstWhere((activity) => activity.id == id);
  }
}
