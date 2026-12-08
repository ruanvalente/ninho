import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/viewmodels/child_profile_setup_view_model.dart';
import 'package:ninho/views/screens/child_profile_setup/child_profile_setup_screen.dart';

const String _headline = 'Vamos conhecer quem vai usar o Ninho';
const String _primaryLabel = 'Concluir e entrar no Ninho';
const String _laterLabel = 'Configurar isso mais tarde';

void main() {
  testWidgets('Exibe campos, opções e ações com semântica acessível', (
    tester,
  ) async {
    await _pumpScreen(tester, _makeViewModel());

    expect(find.text(_headline), findsOneWidget);
    final field = find.byType(TextField);
    expect(field, findsOneWidget);
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(field).label,
      contains('Nome ou apelido da criança'),
    );
    for (final label in <String>[
      'Leãozinho Calmo',
      'Menino',
      'Fones',
      'Passarinho',
      'Estrela',
      '4 a 6 anos',
      '7 a 9 anos',
      '10 a 12 anos',
      '13+ anos',
    ]) {
      final properties = _semantics(tester, label).properties;
      expect(properties.button, isTrue, reason: label);
      expect(properties.selected, isFalse, reason: label);
      expect(properties.inMutuallyExclusiveGroup, isTrue, reason: label);
    }
    for (final label in <String>[
      'Encontre os pares',
      'Encontre o objeto',
      'Como ele está se sentindo?',
      'O que vem depois?',
      'Minha rotina da manhã',
    ]) {
      final properties = _semantics(tester, label).properties;
      expect(properties.button, isTrue, reason: label);
      expect(properties.selected, isFalse, reason: label);
      expect(properties.inMutuallyExclusiveGroup, isFalse, reason: label);
    }
    expect(_semantics(tester, _primaryLabel).properties.button, isTrue);
    expect(_semantics(tester, _laterLabel).properties.button, isTrue);
    expect(find.widgetWithText(FilledButton, _primaryLabel), findsOneWidget);
    expect(find.widgetWithText(TextButton, _laterLabel), findsOneWidget);
    expect(
      find.textContaining('não pedimos informações médicas'),
      findsOneWidget,
    );
  });

  testWidgets('Seleções refletem estado e favoritos alternam', (tester) async {
    final viewModel = _makeViewModel();
    await _pumpScreen(tester, viewModel);

    await _tapSemantic(tester, 'Estrela');
    await _tapSemantic(tester, '7 a 9 anos');
    await _tapSemantic(tester, 'Encontre os pares');

    expect(viewModel.avatar, ChildAvatar.star);
    expect(viewModel.ageRange, ChildAgeRange.sevenToNine);
    expect(viewModel.favoriteActivities, <FavoriteActivity>{
      FavoriteActivity.matchingPairs,
    });
    expect(_selected(tester, 'Estrela'), isTrue);
    expect(_selected(tester, 'Encontre os pares'), isTrue);

    await _tapSemantic(tester, 'Encontre os pares');

    expect(viewModel.favoriteActivities, isEmpty);
    expect(_selected(tester, 'Encontre os pares'), isFalse);
  });

  testWidgets(
    'Avatar selecionado mantém marca, texto e contorno em alto contraste',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(highContrast: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _pumpScreen(
        tester,
        _makeViewModel(),
        theme: AppTheme.highContrast(),
      );

      await _tapSemantic(tester, 'Estrela');
      final choice = find.widgetWithText(OutlinedButton, 'Estrela');
      final selected = tester.widget<OutlinedButton>(choice).style!;
      expect(_selected(tester, 'Estrela'), isTrue);
      expect(
        find.descendant(of: choice, matching: find.byIcon(Icons.check_rounded)),
        findsOneWidget,
      );
      final colors = AppTheme.highContrast().colorScheme;
      expect(selected.backgroundColor!.resolve({}), colors.surfaceContainer);
      expect(selected.side!.resolve({})?.color, colors.primary);
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('Estrela'))
            .text
            .style
            ?.color,
        colors.onSurface,
      );
    },
  );

  testWidgets('Validação do nome é humana e anunciada', (tester) async {
    final repository = _FakeChildProfileRepository();
    await _pumpScreen(tester, _makeViewModel(repository: repository));

    await tester.ensureVisible(
      find.widgetWithText(FilledButton, _primaryLabel),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, _primaryLabel));
    await tester.pumpAndSettle();

    const message = 'Informe o nome ou apelido da criança.';
    expect(repository.calls, 0);
    expect(find.text(message), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).decoration?.errorText,
      message,
    );
    final liveRegion = _liveRegion(tester);
    expect(liveRegion, findsOneWidget);
    expect(
      tester.widget<Semantics>(liveRegion).properties.label,
      'Revise o campo destacado.',
    );
    expect(find.text('Preferências sensoriais'), findsNothing);
  });

  testWidgets('Concluir salva seleções e abre preferências sensoriais', (
    tester,
  ) async {
    final repository = _FakeChildProfileRepository();
    final viewModel = _makeViewModel(repository: repository);
    await _pumpScreen(tester, viewModel);

    await tester.enterText(find.byType(TextField), '  Luna  ');
    expect(viewModel.nameController.text, '  Luna  ');
    await _tapSemantic(tester, 'Leãozinho Calmo');
    await _tapSemantic(tester, '4 a 6 anos');
    await _tapSemantic(tester, 'Minha rotina da manhã');
    expect(viewModel.nameController.text, '  Luna  ');
    expect(viewModel.canSubmit, isTrue);
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, _primaryLabel),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, _primaryLabel));
    await tester.pumpAndSettle();

    final saved = repository.profile;
    expect(repository.calls, 1);
    expect(saved, isNotNull);
    expect(saved!.name, 'Luna');
    expect(saved.avatar, ChildAvatar.lion);
    expect(saved.ageRange, ChildAgeRange.fourToSix);
    expect(saved.favoriteActivities, <FavoriteActivity>[
      FavoriteActivity.morningRoutine,
    ]);
    expect(find.text('Preferências sensoriais'), findsOneWidget);
  });

  testWidgets('Configurar depois salva perfil vazio e abre preferências', (
    tester,
  ) async {
    final repository = _FakeChildProfileRepository();
    await _pumpScreen(tester, _makeViewModel(repository: repository));

    await tester.ensureVisible(find.widgetWithText(TextButton, _laterLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, _laterLabel));
    await tester.pumpAndSettle();

    expect(repository.calls, 1);
    expect(repository.profile?.name, isEmpty);
    expect(repository.profile?.isConfigured, isFalse);
    expect(find.text('Preferências sensoriais'), findsOneWidget);
  });

  testWidgets('Carregamento desabilita campo e ações', (tester) async {
    final completer = Completer<void>();
    final repository = _FakeChildProfileRepository(completer: completer);
    final viewModel = _makeViewModel(repository: repository);
    await _pumpScreen(tester, viewModel);
    await tester.enterText(find.byType(TextField), 'Luna');

    final pending = viewModel.save();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(FilledButton, _primaryLabel),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.widgetWithText(TextButton, _laterLabel),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsNothing,
    );
    expect(find.bySemanticsLabel('Carregando $_primaryLabel'), findsOneWidget);
    expect(
      tester.widget<Semantics>(_liveRegion(tester)).properties.label,
      'Salvando perfil...',
    );
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(
      tester.widget<TextButton>(find.byType(TextButton)).onPressed,
      isNull,
    );
    expect(_semantics(tester, 'Leãozinho Calmo').properties.enabled, isFalse);

    completer.complete();
    await pending;
    await tester.pumpAndSettle();
    expect(find.text('Preferências sensoriais'), findsOneWidget);
  });

  testWidgets('Falha de persistência é humana e anunciada', (tester) async {
    final repository = _FakeChildProfileRepository(shouldFail: true);
    final viewModel = _makeViewModel(repository: repository);
    await _pumpScreen(tester, viewModel);
    await tester.enterText(find.byType(TextField), 'Luna');
    await viewModel.save();
    await tester.pumpAndSettle();

    const message =
        'Não foi possível salvar o perfil agora. Tente novamente em instantes.';
    expect(find.text(message), findsOneWidget);
    expect(
      tester.widget<Semantics>(_liveRegion(tester)).properties.label,
      message,
    );
    expect(find.textContaining('Exception'), findsNothing);
    expect(find.text('Preferências sensoriais'), findsNothing);
  });

  testWidgets('Ações de setup cabem em 320 dp com texto a 200%', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final repository = _FakeChildProfileRepository();
    await _pumpScreenAtSize(
      tester,
      _makeViewModel(repository: repository),
      const Size(320, 640),
    );
    final finish = find.widgetWithText(FilledButton, _primaryLabel);
    final later = find.widgetWithText(TextButton, _laterLabel);
    await tester.ensureVisible(later);
    await tester.pumpAndSettle();
    expect(finish.hitTestable(), findsOneWidget);
    expect(later.hitTestable(), findsOneWidget);
    final actionText = find.text(_primaryLabel);
    expect(
      tester.renderObject<RenderParagraph>(actionText).didExceedMaxLines,
      isFalse,
    );
    final button = tester.getRect(finish);
    final text = tester.getRect(actionText);
    expect(text.top, greaterThan(button.top));
    expect(text.bottom, lessThan(button.bottom));
    await tester.tap(later);
    await tester.pumpAndSettle();
    expect(find.text('Preferências sensoriais'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mantém os rótulos legíveis com texto ampliado', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpScreenAtSize(tester, _makeViewModel(), const Size(360, 640));

    await tester.ensureVisible(find.bySemanticsLabel('4 a 6 anos'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('4 a 6 anos'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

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
                matching: find.byType(ConstrainedBox),
              )
              .first,
        );

        expect(headlineRect.center.dx, closeTo(viewportCenterX, 1));
        expect(contentRect.center.dx, closeTo(viewportCenterX, 1));
        expect(contentRect.width, lessThanOrEqualTo(480));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Permanece rolável quando o conteúdo não cabe', (tester) async {
    await _pumpScreenAtSize(tester, _makeViewModel(), const Size(360, 360));

    final scrollable = find.ancestor(
      of: find.text(_headline),
      matching: find.byType(SingleChildScrollView),
    );
    expect(scrollable, findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(TextButton, _laterLabel));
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
  await tester.pump();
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

ChildProfileSetupViewModel _makeViewModel({
  ChildProfileRepository? repository,
}) {
  return ChildProfileSetupViewModel(
    repository: repository ?? _FakeChildProfileRepository(),
  );
}

Future<void> _pumpScreenAtSize(
  WidgetTester tester,
  ChildProfileSetupViewModel viewModel,
  Size size,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await _pumpScreen(tester, viewModel);
}

Future<void> _pumpScreen(
  WidgetTester tester,
  ChildProfileSetupViewModel viewModel, {
  ThemeData? theme,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.light(),
      initialRoute: '/child-profile-setup',
      routes: {
        '/child-profile-setup': (_) =>
            ChildProfileSetupScreen(viewModel: viewModel),
        '/preferencias-sensoriais': (_) =>
            const Scaffold(body: Text('Preferências sensoriais')),
      },
    ),
  );
}

class _FakeChildProfileRepository implements ChildProfileRepository {
  _FakeChildProfileRepository({this.completer, this.shouldFail = false});

  final Completer<void>? completer;
  final bool shouldFail;
  ChildProfile? profile;
  int calls = 0;

  @override
  Future<ChildProfile?> getProfile() async => profile;

  @override
  Future<void> saveProfile(ChildProfile profile) async {
    calls += 1;
    if (shouldFail) throw Exception('.storage');
    if (completer != null) await completer!.future;
    this.profile = profile;
  }

  @override
  Future<void> clearProfile() async {
    profile = null;
  }
}
