import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/sensory_preferences_scope.dart';
import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/entities/memory_pair.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/activity_session_repository.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/viewmodels/activity_session_view_model.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';
import 'package:ninho/views/screens/activities/activity_execution_screen.dart';
import 'package:ninho/views/widgets/memory_card.dart';

void main() {
  testWidgets('Execução mostra progresso e instrução sem linguagem clínica',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpScreen(tester, viewModel);

    expect(find.text('Encontre o Objeto'), findsOneWidget);
    expect(find.text('Etapa 1'), findsOneWidget);
    expect(find.text('Olhe a cena com atenção.'), findsOneWidget);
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
    expect(find.text('Procure o objeto pedido.'), findsOneWidget);

    await _tap(tester, find.text('Entendi, continuar'));
    expect(find.text('Concluir atividade'), findsOneWidget);
    expect(find.bySemanticsLabel('Etapa 3 de 3'), findsOneWidget);

    await _tap(tester, find.text('Concluir atividade'));

    expect(find.text('Você completou a atividade.'), findsOneWidget);
    expect(find.text('Resultado da atividade'), findsOneWidget);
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
    expect(find.text('Olhe a cena com atenção.'), findsOneWidget);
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

    expect(find.text('Olhe a cena com atenção.'), findsOneWidget);
    expect(find.text('Sair da atividade?'), findsNothing);
    expect(tester.takeException(), isNull);
  });


  testWidgets('Ações do diálogo de saída ficam separadas com texto a 200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _pumpScreen(tester, _makeViewModel());
    await _tap(tester, find.byKey(const Key('sair-atividade')));

    final keep = find.widgetWithText(OutlinedButton, 'Continuar atividade');
    final exit = find.widgetWithText(FilledButton, 'Sair');
    final keepRect = tester.getRect(keep);
    final exitRect = tester.getRect(exit);
    expect(exitRect.top - keepRect.bottom, greaterThanOrEqualTo(12));
    expect(keepRect.height, greaterThanOrEqualTo(48));
    expect(exitRect.height, greaterThanOrEqualTo(48));
    expect(keep.hitTestable(), findsOneWidget);
    expect(exit.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tap(tester, keep);
    expect(find.text('Sair da atividade?'), findsNothing);
  });

  testWidgets('Botão voltar do sistema pede confirmação antes de sair',
      (tester) async {
    final viewModel = _makeViewModel();
    await _pumpScreen(tester, viewModel);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Sair da atividade?'), findsOneWidget);
    expect(find.text('Olhe a cena com atenção.'), findsOneWidget);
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
    expect(find.text('Olhe a cena com atenção.'), findsOneWidget);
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
    expect(find.text('Olhe a cena com atenção.'), findsOneWidget);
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

    completer.complete(demoActivities[1]);
    await tester.pumpAndSettle();

    expect(find.text('Olhe a cena com atenção.'), findsOneWidget);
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

    expect(find.text('Olhe a cena com atenção.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Prévia anuncia a fase e começa sem pressionar a criança', (
    tester,
  ) async {
    final viewModel = _makeGameViewModel();
    final semantics = tester.ensureSemantics();
    await _pumpScreen(tester, viewModel);

    final announcement = tester.widget<Semantics>(
      find.bySemanticsLabel('Prévia: observe as cartas no seu ritmo.'),
    );
    expect(announcement.properties.liveRegion, isTrue);
    expect(
      tester.widgetList<MemoryCard>(find.byType(MemoryCard))
          .every((card) => card.state.isFaceUp && card.onTap == null),
      isTrue,
    );
    await tester.pump(const Duration(seconds: 10));
    expect(viewModel.status, ActivitySessionStatus.preview);
    expect(viewModel.elapsed, Duration.zero);

    await _tap(tester, find.text('Começar partida'));
    expect(
      find.bySemanticsLabel('Partida iniciada. Encontre os pares.'),
      findsOneWidget,
    );
    expect(viewModel.deck.every((card) => !card.isFaceUp), isTrue);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Prévia em 320 dp com texto a 200% mantém início alcançável', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final viewModel = _makeGameViewModel();
    await _pumpScreen(tester, viewModel, textScale: 2);

    await _tap(tester, find.text('Começar partida'));
    expect(viewModel.status, ActivitySessionStatus.ready);
    final progress = find.text('0 de 6 pares encontrados');
    expect(progress, findsOneWidget);
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first);
    expect(scroll.position.pixels, 0);
    await tester.ensureVisible(progress);
    await tester.pumpAndSettle();
    expect(tester.getRect(progress).top, lessThan(568));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Início de três segundos só fecha as cartas ao final', (
    tester,
  ) async {
    final viewModel = _makeGameViewModel();
    await _pumpScreen(
      tester,
      viewModel,
      preferences: const SensoryPreferences(animationMode: AnimationMode.disabled),
    );

    final immediate = find.widgetWithText(FilledButton, 'Começar partida');
    final countdown = find.widgetWithText(OutlinedButton, 'Começar em 3 segundos');
    expect(
      tester.getTopLeft(countdown).dy - tester.getBottomLeft(immediate).dy,
      greaterThanOrEqualTo(12),
    );
    await _tap(tester, countdown);
    expect(countdown, findsNothing);
    expect(find.text('A partida começa em 3 segundos.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(viewModel.status, ActivitySessionStatus.preview);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(viewModel.status, ActivitySessionStatus.ready);
    expect(viewModel.deck.every((card) => !card.isFaceUp), isTrue);
    expect(tester.widget<MemoryCard>(find.byType(MemoryCard).first).flipDuration,
        Duration.zero);
  });

  testWidgets('Jogo mostra grade com 12 cartas e progresso de pares',
      (tester) async {
    final viewModel = _makeGameViewModel();
    await _pumpScreen(tester, viewModel);

    expect(find.text('Encontre os Pares'), findsOneWidget);
    expect(find.text('Observe as cartas'), findsOneWidget);
    expect(find.text('Observe as figuras com calma.'), findsOneWidget);
    expect(find.byType(MemoryCard), findsNWidgets(12));
    await _tap(tester, find.text('Começar partida'));
    final progress = tester.widget<Semantics>(
      find.bySemanticsLabel('0 de 6 pares encontrados'),
    );
    expect(progress.properties.role, ui.SemanticsRole.progressBar);
    expect(progress.properties.value, '0');
    expect(progress.properties.maxValue, '6');
    expect(find.text('Entendi, continuar'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Par certo anuncia o acerto em região viva', (tester) async {
    final viewModel = _makeGameViewModel();
    await _pumpScreen(tester, viewModel);
    await _tap(tester, find.text('Começar partida'));
    final indices = _indicesOf(viewModel, viewModel.deck[0].pairId);
    final label = memoryPairs
        .firstWhere((pair) => pair.id == viewModel.deck[0].pairId)
        .label;

    await _tapCard(tester, indices[0]);
    await _tapCard(tester, indices[1]);

    final message = 'Você encontrou um par! É o $label.';
    expect(find.text(message), findsOneWidget);
    final announcement =
        tester.widget<Semantics>(find.bySemanticsLabel(message));
    expect(announcement.properties.liveRegion, isTrue);
    expect(
      find.bySemanticsLabel('1 de 6 pares encontrados'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Par errado mostra mensagem neutra e vira as cartas de volta',
      (tester) async {
    final delayCompleter = Completer<void>();
    final viewModel = _makeGameViewModel(
      delay: (_) => delayCompleter.future,
    );
    await _pumpScreen(tester, viewModel);
    await _tap(tester, find.text('Começar partida'));
    final indices = _mismatchIndices(viewModel);

    await _tapCard(tester, indices[0]);
    await _tapCard(tester, indices[1]);

    const message = 'São diferentes. Tudo bem, vamos tentar de novo.';
    expect(find.text(message), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text(message),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && widget.properties.liveRegion == true,
        ),
      ),
      findsNothing,
    );

    delayCompleter.complete();
    await tester.pumpAndSettle();

    expect(find.text(message), findsNothing);
    expect(
      find.bySemanticsLabel('0 de 6 pares encontrados'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mensagem de duas linhas não é cortada com texto muito grande',
      (tester) async {
    final viewModel = _makeGameViewModel(
      delay: (_) => Completer<void>().future,
    );
    await _pumpScreenLargeText(tester, viewModel);
    await _tap(tester, find.text('Começar partida'));
    final indices = _mismatchIndices(viewModel);

    await _tapCard(tester, indices[0]);
    await _tapCard(tester, indices[1]);

    const message = 'São diferentes. Tudo bem, vamos tentar de novo.';
    expect(find.text(message), findsOneWidget);
    expect(tester.getSize(find.text(message)).height, greaterThan(56));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sair do jogo pede confirmação e não salva sessão',
      (tester) async {
    final sessionRepository = _FakeActivitySessionRepository();
    final viewModel = _makeGameViewModel(
      activitySessionRepository: sessionRepository,
    );
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.byKey(const Key('sair-atividade')));
    expect(find.text('Sair da atividade?'), findsOneWidget);
    await _tap(tester, find.text('Sair'));

    expect(find.text('Detalhe da atividade'), findsOneWidget);
    expect(sessionRepository.saved, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Completar o jogo mostra pares, tentativas e acertos',
      (tester) async {
    final viewModel = _makeGameViewModel();
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.text('Começar partida'));
    for (final pair in memoryPairs) {
      final indices = _indicesOf(viewModel, pair.id);
      await _tapCard(tester, indices[0]);
      await _tapCard(tester, indices[1]);
    }

    expect(find.text('Você completou a atividade.'), findsOneWidget);
    expect(find.text('Pares encontrados'), findsOneWidget);
    expect(find.text('6 de 6'), findsOneWidget);
    expect(find.text('Tentativas'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('Acertos'), findsOneWidget);
    expect(find.text('6 de 6 tentativas'), findsOneWidget);
    expect(find.text('Sua partida'), findsOneWidget);
    expect(find.text('Fazer novamente'), findsOneWidget);
    expect(find.text('Voltar para atividades'), findsOneWidget);
    expect(viewModel.session, isNotNull);
    expect(viewModel.session!.attempts, 6);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Fazer novamente zera contadores e reconstrói o baralho',
      (tester) async {
    final viewModel = _makeGameViewModel();
    await _pumpScreen(tester, viewModel);

    await _tap(tester, find.text('Começar partida'));
    for (final pair in memoryPairs) {
      final indices = _indicesOf(viewModel, pair.id);
      await _tapCard(tester, indices[0]);
      await _tapCard(tester, indices[1]);
    }
    expect(find.text('Você completou a atividade.'), findsOneWidget);

    await _tap(tester, find.text('Fazer novamente'));

    expect(find.byType(MemoryCard), findsNWidgets(12));
    expect(
      find.bySemanticsLabel('Prévia: observe as cartas no seu ritmo.'),
      findsOneWidget,
    );
    expect(viewModel.matchedPairs, 0);
    expect(viewModel.attempts, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Modo de animação da preferência define a pausa do jogo',
      (tester) async {
    final viewModel = _makeGameViewModel();
    await _pumpScreen(
      tester,
      viewModel,
      preferences: const SensoryPreferences(
        animationMode: AnimationMode.normal,
      ),
    );

    expect(viewModel.mismatchPause, const Duration(milliseconds: 900));
    expect(viewModel.flipDuration, const Duration(milliseconds: 300));

    final reducedViewModel = _makeGameViewModel();
    await _pumpScreen(
      tester,
      reducedViewModel,
      preferences: const SensoryPreferences(
        animationMode: AnimationMode.reduced,
      ),
    );

    expect(reducedViewModel.mismatchPause, const Duration(milliseconds: 600));
    expect(reducedViewModel.flipDuration, const Duration(milliseconds: 150));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Teclado vira a carta com Enter', (tester) async {
    final viewModel = _makeGameViewModel();
    await _pumpScreen(tester, viewModel);
    await _tap(tester, find.text('Começar partida'));

    for (var tab = 0; tab < 16; tab++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      if (FocusManager.instance.primaryFocus?.debugLabel == 'carta-0') break;
    }
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      'carta-0',
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(viewModel.deck[0].isFaceUp, isTrue);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpScreen(
  WidgetTester tester,
  ActivitySessionViewModel viewModel, {
  bool settle = true,
  void Function(Future<bool?> result)? onPushed,
  SensoryPreferences? preferences,
  double textScale = 1,
}) async {
  Widget app = MaterialApp(
    theme: AppTheme.light(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    initialRoute: '/detalhe',
    routes: <String, WidgetBuilder>{
      '/execucao': (_) => ActivityExecutionScreen(viewModel: viewModel),
      '/detalhe': (_) => const Scaffold(body: Text('Detalhe da atividade')),
    },
  );
  final sensory = preferences;
  if (sensory != null) {
    app = SensoryPreferencesScope(
      viewModel: SensoryPreferencesViewModel(
        repository: _FakeSensoryPreferencesRepository(),
        initialPreferences: sensory,
      ),
      child: app,
    );
  }
  await tester.pumpWidget(app);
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

/// Tela de 360px com texto "Muito grande" (1,4x), como no finding C-02.
Future<void> _pumpScreenLargeText(
  WidgetTester tester,
  ActivitySessionViewModel viewModel,
) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: const TextScaler.linear(1.4)),
        child: child!,
      ),
      initialRoute: '/detalhe',
      routes: <String, WidgetBuilder>{
        '/execucao': (_) => ActivityExecutionScreen(viewModel: viewModel),
        '/detalhe': (_) => const Scaffold(body: Text('Detalhe da atividade')),
      },
    ),
  );
  addTearDown(viewModel.dispose);
  await tester.pump();
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .pushNamed<bool>('/execucao');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

ActivitySessionViewModel _makeViewModel({
  ActivityRepository? activityRepository,
  ActivitySessionRepository? activitySessionRepository,
  DateTime Function()? now,
  String activityId = 'objeto',
  Random? random,
  Future<void> Function(Duration)? delay,
}) {
  return ActivitySessionViewModel(
    activityRepository: activityRepository ?? const InMemoryActivityRepository(),
    activityId: activityId,
    activitySessionRepository: activitySessionRepository,
    now: now,
    random: random,
    delay: delay,
  );
}

ActivitySessionViewModel _makeGameViewModel({
  ActivitySessionRepository? activitySessionRepository,
  Future<void> Function(Duration)? delay,
}) {
  return _makeViewModel(
    activityId: 'pares',
    activitySessionRepository: activitySessionRepository,
    random: Random(7),
    delay: delay,
  );
}

Future<void> _tapCard(WidgetTester tester, int index) async {
  final card = find.byType(MemoryCard).at(index);
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

List<int> _indicesOf(ActivitySessionViewModel viewModel, String pairId) {
  return viewModel.deck
      .indexed
      .where((entry) => entry.$2.pairId == pairId)
      .map((entry) => entry.$1)
      .toList();
}

List<int> _mismatchIndices(ActivitySessionViewModel viewModel) {
  final second = viewModel.deck.indexWhere(
    (card) => card.pairId != viewModel.deck[0].pairId,
  );
  return <int>[0, second];
}

class _FakeActivitySessionRepository implements ActivitySessionRepository {
  final List<ActivitySession> saved = <ActivitySession>[];

  @override
  Future<List<ActivitySession>> load() async => saved;

  @override
  Future<void> save(ActivitySession session) async => saved.add(session);

  @override
  Future<void> clear() async => saved.clear();
}

class _FakeSensoryPreferencesRepository
    implements SensoryPreferencesRepository {
  @override
  Future<SensoryPreferences?> getPreferences() async => null;

  @override
  Future<void> savePreferences(SensoryPreferences preferences) async {}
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
