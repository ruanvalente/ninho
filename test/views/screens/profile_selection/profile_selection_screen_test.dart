import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/models/entities/usage_profile.dart';
import 'package:ninho/viewmodels/profile_selection_view_model.dart';
import 'package:ninho/views/screens/profile_selection/profile_selection_screen.dart';

const String _title = 'Como você vai usar o Ninho?';
const String _childLabel = 'Criança/adolescente. Jogar e ver minha rotina.';
const String _guardianLabel =
    'Responsável. Configurar e acompanhar as atividades da criança.';
const String _professionalLabel =
    'Profissional. Ferramentas para profissionais. Em breve.';

void main() {
  testWidgets('Apresenta as três opções com semântica adequada', (
    tester,
  ) async {
    await _pumpScreen(tester);

    expect(find.text(_title), findsOneWidget);
    expect(find.text('Criança/adolescente'), findsOneWidget);
    expect(find.text('Responsável'), findsOneWidget);
    expect(find.text('Profissional'), findsOneWidget);
    expect(find.bySemanticsLabel(_childLabel), findsOneWidget);
    expect(find.bySemanticsLabel(_guardianLabel), findsOneWidget);
    expect(find.text('Em breve'), findsOneWidget);
    expect(find.bySemanticsLabel(_professionalLabel), findsOneWidget);

    expect(
      tester
          .widget<Semantics>(find.bySemanticsLabel(_childLabel))
          .properties
          .button,
      isTrue,
    );
    expect(
      tester
          .widget<Semantics>(find.bySemanticsLabel(_guardianLabel))
          .properties
          .button,
      isTrue,
    );
    final professional = tester
        .widget<Semantics>(find.bySemanticsLabel(_professionalLabel))
        .properties;
    expect(professional.button, isFalse);
    expect(professional.enabled, isFalse);
    expect(professional.onTap, isNull);
  });

  testWidgets('Profissional não navega', (tester) async {
    await _pumpScreen(tester);

    await tester.tap(find.text('Profissional'));
    await tester.pumpAndSettle();

    expect(find.text(_title), findsOneWidget);
    expect(find.text('Perfil da criança'), findsNothing);
  });

  testWidgets('Criança/adolescente abre o setup do perfil', (tester) async {
    await _pumpScreen(tester);

    await tester.tap(find.text('Criança/adolescente'));
    await tester.pumpAndSettle();

    expect(find.text('Perfil da criança'), findsOneWidget);
    expect(find.text(_title), findsNothing);
  });

  testWidgets('Responsável abre o setup do perfil', (tester) async {
    await _pumpScreen(tester);

    await tester.tap(find.text('Responsável'));
    await tester.pumpAndSettle();

    expect(find.text('Perfil da criança'), findsOneWidget);
    expect(find.text(_title), findsNothing);
  });

  testWidgets('Saída repetida não navega mais de uma vez', (tester) async {
    final observer = _HomeNavigatorObserver();
    await _pumpScreen(tester, navigatorObservers: [observer]);

    final viewModel = tester
        .widget<ProfileSelectionScreen>(find.byType(ProfileSelectionScreen))
        .viewModel;
    viewModel.select(UsageProfile.child);
    viewModel.select(UsageProfile.child);
    await tester.pumpAndSettle();

    expect(observer.profileSetupReplacements, 1);
  });

  testWidgets('Centraliza o conteúdo em tela alta', (tester) async {
    await _pumpScreen(tester, size: const Size(1080, 1920));

    final contentRect = tester.getRect(
      find.byKey(const ValueKey('profile-selection-content')),
    );
    final safeAreaRect = tester.getRect(
      find.ancestor(of: find.text(_title), matching: find.byType(SafeArea)),
    );

    expect(contentRect.center.dx, closeTo(safeAreaRect.center.dx, 1));
    expect(contentRect.center.dy, closeTo(safeAreaRect.center.dy, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Empilha as opções com texto a 200% em tela de 320 dp', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpScreen(tester, size: const Size(320, 640));

    final role = find.bySemanticsLabel(_childLabel);
    await tester.ensureVisible(role);
    await tester.pumpAndSettle();
    final title = find.text('Criança/\u200badolescente');
    final icon = find.descendant(
      of: role,
      matching: find.byIcon(Icons.auto_stories_outlined),
    );
    expect(
      tester.getTopLeft(title).dy,
      greaterThan(tester.getBottomLeft(icon).dy),
    );
    expect(
      tester.renderObject<RenderParagraph>(title).didExceedMaxLines,
      isFalse,
    );
    await tester.tap(role);
    await tester.pumpAndSettle();
    expect(find.text('Perfil da criança'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Permanece rolável quando o conteúdo não cabe', (tester) async {
    await _pumpScreen(tester, size: const Size(360, 640));

    await tester.ensureVisible(find.text('Em breve'));
    await tester.pumpAndSettle();

    expect(find.text('Em breve'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  Size? size,
  List<NavigatorObserver>? navigatorObservers,
}) async {
  if (size != null) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      navigatorObservers: navigatorObservers ?? const <NavigatorObserver>[],
      home: ProfileSelectionScreen(viewModel: ProfileSelectionViewModel()),
      routes: {
        '/child-profile-setup': (_) =>
            const Scaffold(body: Text('Perfil da criança')),
      },
    ),
  );
  await tester.pumpAndSettle();
}

class _HomeNavigatorObserver extends NavigatorObserver {
  int profileSetupReplacements = 0;

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute?.settings.name == '/child-profile-setup') {
      profileSetupReplacements += 1;
    }
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }
}
