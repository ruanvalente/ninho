import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/viewmodels/activities_view_model.dart';
import 'package:ninho/views/screens/activities/activities_screen.dart';
import 'package:ninho/views/screens/discovery/discovery_layout.dart';

void main() {
  testWidgets('Catálogo exibe busca, filtros, cards e navegação acessível', (
    tester,
  ) async {
    await _pumpScreen(tester, _makeViewModel());
    final semantics = tester.ensureSemantics();

    expect(find.text('Atividades'), findsOneWidget);
    final search = tester.widget<TextField>(find.byType(TextField));
    expect(search.decoration?.fillColor, const Color(0xFFEDF3FF));
    expect(find.text('Explore no seu tempo'), findsOneWidget);
    for (final label in <String>[
      'Atenção',
      'Memória',
      'Emoções',
      'Comunicação',
      'Social',
      'Autonomia',
    ]) {
      expect(
        find.widgetWithText(DiscoveryCategory, label),
        findsOneWidget,
        reason: label,
      );
    }
    for (final title in <String>[
      'Encontre os Pares',
      'Encontre o Objeto',
      'Como ele está se sentindo?',
      'O que vem depois?',
      'Minha rotina da manhã',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    final firstCard = tester.widget<Card>(
      find.ancestor(
        of: find.text('Encontre os Pares'),
        matching: find.byType(Card),
      ),
    );
    expect((firstCard.shape! as RoundedRectangleBorder).side, BorderSide.none);
    expect(find.text('Memória · Fácil'), findsNothing);
    expect(find.text('Escolha uma atividade'), findsOneWidget);

    expect(
      find.bySemanticsLabel(
        'Memória. Encontre os Pares. 5 min. Fácil. Abrir atividade',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('diagnóstico'), findsNothing);
    expect(find.textContaining('clínico'), findsNothing);
    expect(find.textContaining('melhorou'), findsNothing);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('Toque no card abre o detalhe da atividade escolhida', (
    tester,
  ) async {
    await _pumpScreen(tester, _makeViewModel());

    await tester.tap(find.text('Encontre os Pares'));
    await tester.pumpAndSettle();

    expect(find.text('Destino: pares'), findsOneWidget);
  });

  testWidgets('Busca filtra o catálogo e pode ser limpa', (tester) async {
    await _pumpScreen(tester, _makeViewModel());

    await tester.enterText(find.byType(TextField), 'emoções');
    await tester.pumpAndSettle();

    expect(find.text('Como ele está se sentindo?'), findsOneWidget);
    expect(find.text('Encontre os Pares'), findsNothing);

    await tester.tap(find.widgetWithIcon(IconButton, Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('Encontre os Pares'), findsOneWidget);
    expect(find.text('Como ele está se sentindo?'), findsOneWidget);
  });

  testWidgets('Filtro por categoria mostra o estado vazio e permite limpar', (
    tester,
  ) async {
    await _pumpScreen(tester, _makeViewModel());

    final socialChip = find.widgetWithText(DiscoveryCategory, 'Social');
    await tester.ensureVisible(socialChip);
    await tester.tap(socialChip);
    await tester.pumpAndSettle();

    expect(tester.widget<DiscoveryCategory>(socialChip).selected, isTrue);
    expect(find.text('Tudo bem por aqui'), findsOneWidget);
    expect(
      find.text(
        'Não encontramos nenhuma atividade com esses termos. Vamos tentar ver todas?',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Ver todas as atividades'));
    await tester.pumpAndSettle();

    expect(find.text('Tudo bem por aqui'), findsNothing);
    expect(find.text('Encontre os Pares'), findsOneWidget);
  });

  testWidgets('Filtro por memória mantém apenas a atividade correspondente', (
    tester,
  ) async {
    await _pumpScreen(tester, _makeViewModel());

    await tester.tap(find.widgetWithText(DiscoveryCategory, 'Memória'));
    await tester.pumpAndSettle();

    expect(find.text('Encontre os Pares'), findsOneWidget);
    expect(find.text('Encontre o Objeto'), findsNothing);
  });

  for (final (width, fontScale, columns) in [
    (390.0, 1.0, 2),
    (320.0, 1.0, 1),
    (390.0, 1.6, 1),
  ]) {
    testWidgets(
      'Catálogo usa $columns colunas em ${width.toInt()} com texto $fontScale',
      (tester) async {
        await _pumpScreen(
          tester,
          _makeViewModel(),
          size: Size(width, 844),
          textScaler: TextScaler.linear(fontScale),
        );

        final memory = tester.getTopLeft(find.text('Encontre os Pares'));
        final attention = tester.getTopLeft(find.text('Encontre o Objeto'));
        if (columns == 2) {
          expect(attention.dx, greaterThan(memory.dx));
          expect(attention.dy, memory.dy);
        } else {
          expect(attention.dx, memory.dx);
          expect(attention.dy, greaterThan(memory.dy));
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Categorias começam na ordem da referência e filtro é reversível',
    (tester) async {
      await _pumpScreen(tester, _makeViewModel(), size: const Size(390, 844));

      final categories = find.byType(DiscoveryCategory);
      expect(
        tester
            .widgetList<DiscoveryCategory>(categories)
            .take(4)
            .map((item) => item.category),
        [
          ActivityCategory.memory,
          ActivityCategory.attention,
          ActivityCategory.emotions,
          ActivityCategory.autonomy,
        ],
      );
      final autonomy = find.widgetWithText(DiscoveryCategory, 'Autonomia');
      expect(autonomy.hitTestable(), findsOneWidget);
      await tester.tap(autonomy);
      await tester.pumpAndSettle();
      expect(find.text('Minha rotina da manhã'), findsOneWidget);
      expect(find.text('Encontre os Pares'), findsNothing);
      await tester.tap(autonomy);
      await tester.pumpAndSettle();
      expect(find.text('Encontre os Pares'), findsOneWidget);
    },
  );

  testWidgets('Filtro ativo mostra um check e comunica a seleção', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpScreen(tester, _makeViewModel(), size: const Size(390, 844));

    final memory = find.widgetWithText(DiscoveryCategory, 'Memória');
    final attention = find.widgetWithText(DiscoveryCategory, 'Atenção');
    final check = find.byIcon(Icons.check_rounded);
    Tristate selected(String label) => tester
        .getSemantics(find.bySemanticsLabel(label))
        .flagsCollection
        .isSelected;

    expect(check, findsNothing);
    expect(selected('Memória'), Tristate.isFalse);

    await tester.tap(memory);
    await tester.pumpAndSettle();
    expect(check, findsOneWidget);
    expect(find.descendant(of: memory, matching: check), findsOneWidget);
    expect(selected('Memória'), Tristate.isTrue);

    await tester.tap(attention);
    await tester.pumpAndSettle();
    expect(check, findsOneWidget);
    expect(find.descendant(of: attention, matching: check), findsOneWidget);
    expect(selected('Memória'), Tristate.isFalse);
    expect(selected('Atenção'), Tristate.isTrue);

    await tester.tap(attention);
    await tester.pumpAndSettle();
    expect(check, findsNothing);
    expect(selected('Atenção'), Tristate.isFalse);
    expect(find.text('Encontre os Pares'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Catálogo vazio tem mensagem acolhedora', (tester) async {
    await _pumpScreen(
      tester,
      _makeViewModel(
        repository: const InMemoryActivityRepository(activities: <Activity>[]),
      ),
    );

    expect(find.text('Nenhuma atividade por aqui ainda'), findsOneWidget);
    expect(
      find.textContaining('Está tudo bem descansar no seu próprio tempo.'),
      findsOneWidget,
    );
  });

  testWidgets('Falha mostra mensagem humana e permite tentar de novo', (
    tester,
  ) async {
    final repository = _FakeActivityRepository(shouldFail: true);
    await _pumpScreen(tester, _makeViewModel(repository: repository));

    expect(
      find.text(
        'Ops, não conseguimos carregar as atividades. Tente novamente em instantes.',
      ),
      findsOneWidget,
    );
    expect(find.text('Tentar novamente'), findsOneWidget);

    repository.shouldFail = false;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Encontre os Pares'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Exibe carregamento e depois o conteúdo', (tester) async {
    final completer = Completer<List<Activity>>();
    await _pumpScreen(
      tester,
      _makeViewModel(repository: _FakeActivityRepository(completer: completer)),
      settle: false,
    );

    expect(find.bySemanticsLabel('Carregando atividades'), findsOneWidget);
    expect(find.text('Preparando as atividades...'), findsOneWidget);

    completer.complete(demoActivities);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Carregando atividades'), findsNothing);
    expect(find.text('Encontre os Pares'), findsOneWidget);
  });

  for (final size in <Size>[
    const Size(1080, 1920),
    const Size(720, 1280),
    const Size(360, 640),
  ]) {
    testWidgets(
      'Catálogo se adapta a ${size.width.toInt()}x${size.height.toInt()} sem overflow',
      (tester) async {
        await _pumpScreen(tester, _makeViewModel(), size: size);

        expect(find.text('Atividades'), findsOneWidget);
        expect(find.text('Encontre os Pares'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

ActivitiesViewModel _makeViewModel({ActivityRepository? repository}) {
  return ActivitiesViewModel(
    repository: repository ?? const InMemoryActivityRepository(),
  );
}

Future<void> _pumpScreen(
  WidgetTester tester,
  ActivitiesViewModel viewModel, {
  Size? size,
  bool settle = true,
  TextScaler? textScaler,
}) async {
  if (size != null) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: textScaler),
        child: child!,
      ),
      initialRoute: '/atividades',
      routes: <String, WidgetBuilder>{
        '/atividades': (_) => ActivitiesScreen(viewModel: viewModel),
      },
      onGenerateRoute: (settings) {
        if (settings.name != '/atividade') return null;
        return MaterialPageRoute<void>(
          builder: (_) =>
              Scaffold(body: Text('Destino: ${settings.arguments}')),
        );
      },
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

class _FakeActivityRepository implements ActivityRepository {
  _FakeActivityRepository({this.shouldFail = false, this.completer});

  bool shouldFail;
  final Completer<List<Activity>>? completer;

  @override
  Future<List<Activity>> getActivities() async {
    if (shouldFail) throw Exception('.storage');
    if (completer != null) return completer!.future;
    return demoActivities;
  }

  @override
  Future<Activity?> getActivityById(String id) async => null;
}
