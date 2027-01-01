import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/child_profile_setup_origin.dart';
import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';
import 'package:ninho/views/screens/sensory_preferences/sensory_preferences_screen.dart';

const String _headline = 'Do seu jeito';
const String _saveLabel = 'Salvar preferências e continuar';
const String _laterLabel = 'Configurar isso mais tarde';

const String _soundOn = 'Sons: Ativados';
const String _soundOff = 'Sons: Silencioso';
const String _motionReduced = 'Movimento: Reduzido';
const String _contrastHigh = 'Contraste: Alto contraste';
const String _textVeryLarge = 'Tamanho do texto: Muito grande';

void main() {
  testWidgets('Exibe os cinco grupos com semântica de escolha única', (
    tester,
  ) async {
    await _pumpScreen(tester, _makeViewModel());

    expect(find.text(_headline), findsOneWidget);
    for (final label in <String>[
      _soundOn,
      _soundOff,
      'Movimento: Normal',
      _motionReduced,
      'Movimento: Desativado',
      'Feedback: Só visual',
      'Feedback: Visual e som',
      'Contraste: Suave',
      _contrastHigh,
      'Tamanho do texto: Normal',
      'Tamanho do texto: Grande',
      _textVeryLarge,
    ]) {
      final properties = _semantics(tester, label).properties;
      expect(properties.button, isTrue, reason: label);
      expect(properties.inMutuallyExclusiveGroup, isTrue, reason: label);
      expect(properties.enabled, isTrue, reason: label);
    }
    expect(_selected(tester, _soundOn), isTrue);
    expect(_selected(tester, _motionReduced), isTrue);
    expect(_selected(tester, 'Feedback: Só visual'), isTrue);
    expect(_selected(tester, 'Contraste: Suave'), isTrue);
    expect(_selected(tester, 'Tamanho do texto: Normal'), isTrue);
    expect(_semantics(tester, _saveLabel).properties.button, isTrue);
    expect(_semantics(tester, _laterLabel).properties.button, isTrue);
    expect(find.textContaining('diagnóstico'), findsNothing);
    expect(find.textContaining('clínico'), findsNothing);
    expect(
      find.textContaining('aplicadas e salvas a cada escolha'),
      findsOneWidget,
    );
  });

  testWidgets('Seleção aplica e persiste a preferência imediatamente', (
    tester,
  ) async {
    final repository = _FakeSensoryPreferencesRepository();
    final viewModel = _makeViewModel(repository: repository);
    await _pumpScreen(tester, viewModel);

    await _tapSemantic(tester, _soundOff);
    await _tapSemantic(tester, _textVeryLarge);

    expect(viewModel.preferences.soundMode, SoundMode.silent);
    expect(viewModel.preferences.textSize, TextSize.veryLarge);
    expect(repository.preferences?.soundMode, SoundMode.silent);
    expect(repository.preferences?.textSize, TextSize.veryLarge);
    expect(_selected(tester, _soundOff), isTrue);
    expect(_selected(tester, _soundOn), isFalse);
    expect(_selected(tester, _textVeryLarge), isTrue);
  });

  testWidgets('Aplicação mostra estado de carregamento sem duplicar texto', (
    tester,
  ) async {
    final completer = Completer<void>();
    final repository = _FakeSensoryPreferencesRepository(completer: completer);
    final viewModel = _makeViewModel(repository: repository);
    await _pumpScreen(tester, viewModel);

    final pending = viewModel.update(contrastMode: ContrastMode.high);
    await tester.pump();

    expect(_liveRegion(tester), findsOneWidget);
    expect(
      tester.widget<Semantics>(_liveRegion(tester)).properties.label,
      'Aplicando preferência...',
    );
    expect(_semantics(tester, _contrastHigh).properties.enabled, isFalse);
    expect(_semantics(tester, _saveLabel).properties.enabled, isFalse);
    expect(_semantics(tester, _laterLabel).properties.enabled, isFalse);

    completer.complete();
    await pending;
    await tester.pumpAndSettle();

    expect(_liveRegion(tester), findsOneWidget);
    expect(
      tester.widget<Semantics>(_liveRegion(tester)).properties.label,
      isEmpty,
    );
    expect(_semantics(tester, _saveLabel).properties.enabled, isTrue);
  });

  testWidgets('Falha de persistência é humana, aplicada e anunciada', (
    tester,
  ) async {
    final repository = _FakeSensoryPreferencesRepository(shouldFail: true);
    final viewModel = _makeViewModel(repository: repository);
    await _pumpScreen(tester, viewModel);

    await viewModel.update(contrastMode: ContrastMode.high);
    await tester.pumpAndSettle();

    const message =
        'A preferência foi aplicada, mas não pôde ser salva. Tente novamente em instantes.';
    expect(viewModel.preferences.contrastMode, ContrastMode.high);
    expect(find.text('Ajuste aplicado, mas não salvo'), findsOneWidget);
    expect(_semantics(tester, _saveLabel).properties.enabled, isFalse);
    expect(_semantics(tester, _laterLabel).properties.enabled, isTrue);
    expect(
      tester.widget<Semantics>(_liveRegion(tester)).properties.label,
      message,
    );
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets(
    'Tentativa de salvar novamente preserva a escolha e libera a ação',
    (tester) async {
      final repository = _FakeSensoryPreferencesRepository(shouldFail: true);
      final viewModel = _makeViewModel(repository: repository);
      await _pumpScreen(tester, viewModel);

      await _tapSemantic(tester, _soundOff);
      expect(viewModel.preferences.soundMode, SoundMode.silent);
      expect(_selected(tester, _soundOff), isTrue);
      expect(repository.preferences, isNull);
      expect(_semantics(tester, _saveLabel).properties.enabled, isFalse);

      repository.shouldFail = false;
      await _tapSemantic(tester, 'Tentar salvar de novo');

      expect(repository.preferences?.soundMode, SoundMode.silent);
      expect(find.text('Ajuste aplicado, mas não salvo'), findsNothing);
      expect(_semantics(tester, _saveLabel).properties.enabled, isTrue);
    },
  );

  testWidgets('Falha não impede adiar no onboarding', (tester) async {
    final repository = _FakeSensoryPreferencesRepository(shouldFail: true);
    await _pumpScreen(tester, _makeViewModel(repository: repository));

    await _tapSemantic(tester, _soundOff);
    await _tapSemantic(tester, _laterLabel);

    expect(find.text('Início'), findsOneWidget);
    expect(repository.preferences, isNull);
  });

  testWidgets('Edição do Perfil mantém Concluir acessível e volta à origem', (
    tester,
  ) async {
    final viewModel = _makeViewModel();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: Text('Origem do perfil')),
        routes: {
          '/preferencias-sensoriais': (_) =>
              SensoryPreferencesScreen(viewModel: viewModel),
        },
      ),
    );
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed(
          '/preferencias-sensoriais',
          arguments: ChildProfileSetupOrigin.profile,
        );
    await tester.pumpAndSettle();

    final finish = find.text('Concluir');
    final y = tester.getCenter(finish).dy;
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(tester.getCenter(finish).dy, y);
    expect(find.bySemanticsLabel(_laterLabel), findsNothing);
    await _tapSemantic(tester, 'Concluir');

    expect(find.text('Origem do perfil'), findsOneWidget);
  });

  testWidgets('Origem responsável volta para a Home do responsável', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        initialRoute: '/home-responsavel',
        routes: {
          '/home-responsavel': (_) =>
              const Scaffold(body: Text('Home do responsável')),
          '/preferencias-sensoriais': (_) =>
              SensoryPreferencesScreen(viewModel: _makeViewModel()),
          '/home': (_) => const Scaffold(body: Text('Início')),
        },
      ),
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed(
      '/preferencias-sensoriais',
      arguments: ChildProfileSetupOrigin.guardianHome,
    );
    await tester.pumpAndSettle();

    expect(find.text(_headline), findsOneWidget);

    final finder = find.bySemanticsLabel(_saveLabel);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();

    expect(find.text('Home do responsável'), findsOneWidget);
    expect(find.text('Início'), findsNothing);
    expect(find.text(_headline), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final label in <String>[_saveLabel, _laterLabel]) {
    testWidgets('CTA "$label" continua para a home', (tester) async {
      final viewModel = _makeViewModel();
      await _pumpScreen(tester, viewModel);

      final finder = find.bySemanticsLabel(label);
      expect(finder, findsOneWidget);
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();

      expect(find.text('Início'), findsOneWidget);
      expect(find.text(_headline), findsNothing);
    });
  }

  for (final scale in <double>[2, 2.8]) {
    testWidgets('Mantém rótulos legíveis com texto ${scale}x', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pumpScreenAtSize(tester, _makeViewModel(), const Size(360, 640));

      await tester.ensureVisible(find.text('Muito grande'));
      await tester.pumpAndSettle();

      expect(find.text('Muito grande'), findsOneWidget);
      await tester.ensureVisible(find.text(_saveLabel));
      await tester.pumpAndSettle();
      expect(find.text(_saveLabel), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final size in <Size>[
    const Size(1080, 1920),
    const Size(720, 1280),
    const Size(360, 640),
  ]) {
    testWidgets(
      'Centraliza o conteúdo em ${size.width.toInt()}x${size.height.toInt()}',
      (tester) async {
        await _pumpScreenAtSize(tester, _makeViewModel(), size);

        final viewportCenterX =
            tester.view.physicalSize.width / tester.view.devicePixelRatio / 2;
        final headlineRect = tester.getRect(find.text(_headline));
        final contentRect = tester.getRect(
          find
              .ancestor(
                of: find.text(_headline),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is ConstrainedBox &&
                      widget.constraints.maxWidth == 480,
                ),
              )
              .first,
        );

        expect(headlineRect.left, greaterThan(contentRect.left));
        expect(contentRect.center.dx, closeTo(viewportCenterX, 1));
        expect(contentRect.width, lessThanOrEqualTo(480));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Permanece rolável quando o conteúdo não cabe', (tester) async {
    await _pumpScreenAtSize(tester, _makeViewModel(), const Size(360, 360));

    await tester.ensureVisible(find.text(_laterLabel));
    await tester.pumpAndSettle();

    expect(find.text(_laterLabel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _tapSemantic(WidgetTester tester, String label) async {
  final finder = find.bySemanticsLabel(label);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Semantics _semantics(WidgetTester tester, String label) {
  final finder = find.bySemanticsLabel(label);
  expect(finder, findsOneWidget, reason: label);
  return tester.widget<Semantics>(finder);
}

Finder _liveRegion(WidgetTester tester) {
  return find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.liveRegion == true,
  );
}

bool _selected(WidgetTester tester, String label) {
  return _semantics(tester, label).properties.selected ?? false;
}

SensoryPreferencesViewModel _makeViewModel({
  SensoryPreferencesRepository? repository,
}) {
  final viewModel = SensoryPreferencesViewModel(
    repository: repository ?? _FakeSensoryPreferencesRepository(),
  );
  addTearDown(viewModel.dispose);
  return viewModel;
}

Future<void> _pumpScreenAtSize(
  WidgetTester tester,
  SensoryPreferencesViewModel viewModel,
  Size size,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await _pumpScreen(tester, viewModel);
}

Future<void> _pumpScreen(
  WidgetTester tester,
  SensoryPreferencesViewModel viewModel,
) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      initialRoute: '/preferencias-sensoriais',
      routes: {
        '/preferencias-sensoriais': (_) =>
            SensoryPreferencesScreen(viewModel: viewModel),
        '/home': (_) => const Scaffold(body: Text('Início')),
      },
    ),
  );
}

class _FakeSensoryPreferencesRepository
    implements SensoryPreferencesRepository {
  _FakeSensoryPreferencesRepository({this.completer, this.shouldFail = false});

  final Completer<void>? completer;
  bool shouldFail;
  SensoryPreferences? preferences;

  @override
  Future<SensoryPreferences?> getPreferences() async => preferences;

  @override
  Future<void> savePreferences(SensoryPreferences preferences) async {
    if (shouldFail) throw Exception('.storage');
    if (completer != null) await completer!.future;
    this.preferences = preferences;
  }
}
