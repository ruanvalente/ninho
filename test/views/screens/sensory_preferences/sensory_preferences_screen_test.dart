import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/child_profile_setup_origin.dart';
import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';
import 'package:ninho/views/screens/sensory_preferences/sensory_preferences_screen.dart';

const String _headline = 'Como deixar o Ninho mais confortável para você?';
const String _saveLabel = 'Salvar preferências e continuar';
const String _laterLabel = 'Configurar isso mais tarde';

const String _soundOn =
    'Ativados. Sons orgânicos bem atenuados.';
const String _soundOff =
    'Desativados (Silencioso). Nenhum som emitido pelo aplicativo.';
const String _motionReduced =
    'Reduzidas. Apenas desvanecimento suave. Recomendado.';
const String _contrastHigh =
    'Alto Contraste. Máxima legibilidade e separação de planos.';
const String _textVeryLarge =
    'Muito grande. Maior destaque para todas as letras.';

void main() {
  testWidgets('Exibe os cinco grupos com semântica de escolha única',
      (tester) async {
    await _pumpScreen(tester, _makeViewModel());

    expect(find.text(_headline), findsOneWidget);
    for (final label in <String>[
      _soundOn,
      _soundOff,
      'Normais. Transições fluidas padrão.',
      _motionReduced,
      'Desativadas (Estático). Troca direta de telas, sem deslizar.',
      'Apenas Visual. Mudanças visíveis e calmas, sem áudio.',
      'Visual + Som delicado. Feedback visual com som suave.',
      'Tons Suaves (Padrão Calmo). Fundos suaves e sem clarões.',
      _contrastHigh,
      'Normal. Tamanho padrão de leitura.',
      'Grande. Letras maiores para leitura confortável.',
      _textVeryLarge,
    ]) {
      final properties = _semantics(tester, label).properties;
      expect(properties.button, isTrue, reason: label);
      expect(properties.inMutuallyExclusiveGroup, isTrue, reason: label);
      expect(properties.enabled, isTrue, reason: label);
    }
    expect(_selected(tester, _soundOn), isTrue);
    expect(_selected(tester, _motionReduced), isTrue);
    expect(
      _selected(
        tester,
        'Apenas Visual. Mudanças visíveis e calmas, sem áudio.',
      ),
      isTrue,
    );
    expect(
      _selected(
        tester,
        'Tons Suaves (Padrão Calmo). Fundos suaves e sem clarões.',
      ),
      isTrue,
    );
    expect(_selected(tester, 'Normal. Tamanho padrão de leitura.'), isTrue);
    expect(
      _semantics(tester, _saveLabel).properties.button,
      isTrue,
    );
    expect(
      _semantics(tester, _laterLabel).properties.button,
      isTrue,
    );
    expect(find.textContaining('diagnóstico'), findsNothing);
    expect(find.textContaining('clínico'), findsNothing);
    expect(find.textContaining('aplicada e salva automaticamente'), findsOneWidget);
  });

  testWidgets('Seleção aplica e persiste a preferência imediatamente',
      (tester) async {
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

  testWidgets('Aplicaçãomostra estado de carregamento sem duplicar texto',
      (tester) async {
    final completer = Completer<void>();
    final repository = _FakeSensoryPreferencesRepository(
      completer: completer,
    );
    final viewModel = _makeViewModel(repository: repository);
    await _pumpScreen(tester, viewModel);

    final pending = viewModel.update(contrastMode: ContrastMode.high);
    await tester.pump();

    expect(_liveRegion(tester), findsOneWidget);
    expect(
      tester.widget<Semantics>(_liveRegion(tester)).properties.label,
      'Aplicando preferência...',
    );
    expect(
      _semantics(tester, _contrastHigh).properties.enabled,
      isFalse,
    );
    expect(
      _semantics(tester, _saveLabel).properties.enabled,
      isFalse,
    );
    expect(
      _semantics(tester, _laterLabel).properties.enabled,
      isFalse,
    );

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

  testWidgets('Falha de persistência é humana, aplicada e anunciada',
      (tester) async {
    final repository = _FakeSensoryPreferencesRepository(shouldFail: true);
    final viewModel = _makeViewModel(repository: repository);
    await _pumpScreen(tester, viewModel);

    await viewModel.update(contrastMode: ContrastMode.high);
    await tester.pumpAndSettle();

    const message =
        'A preferência foi aplicada, mas não pôde ser salva. Tente novamente em instantes.';
    expect(viewModel.preferences.contrastMode, ContrastMode.high);
    expect(find.text(message), findsOneWidget);
    expect(
      tester.widget<Semantics>(_liveRegion(tester)).properties.label,
      message,
    );
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets('Origem responsável volta para a Home do responsável',
      (tester) async {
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
      await _pumpScreenAtSize(
        tester,
        _makeViewModel(),
        const Size(360, 640),
      );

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
          find.ancestor(
            of: find.text(_headline),
            matching: find.byType(ConstrainedBox),
          ).first,
        );

        expect(headlineRect.center.dx, closeTo(viewportCenterX, 1));
        expect(contentRect.center.dx, closeTo(viewportCenterX, 1));
        expect(contentRect.width, lessThanOrEqualTo(480));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Permanece rolável quando o conteúdo não cabe', (tester) async {
    await _pumpScreenAtSize(
      tester,
      _makeViewModel(),
      const Size(360, 360),
    );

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
  _FakeSensoryPreferencesRepository({
    this.completer,
    this.shouldFail = false,
  });

  final Completer<void>? completer;
  final bool shouldFail;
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
