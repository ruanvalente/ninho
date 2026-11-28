import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/core/design_system/ninho_focus_ring.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/viewmodels/profile_view_model.dart';
import 'package:ninho/views/screens/profile/profile_screen.dart';

void main() {
  testWidgets('Perfil mostra seção CONTA com ação Sair visível', (tester) async {
    await _pumpScreen(tester, _RecordingAuthRepository(signedIn: true));

    expect(find.text('Perfil'), findsOneWidget);
    expect(find.text('CONTA'), findsOneWidget);
    expect(find.text('Sair'), findsOneWidget);
    expect(find.text('Sair da conta'), findsNothing);
    expect(find.text('Sair da atividade'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sair abre confirmação acessível e não sai da conta direto',
      (tester) async {
    final repository = _RecordingAuthRepository(signedIn: true);
    await _pumpScreen(tester, repository);

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    expect(find.text('Sair da conta?'), findsOneWidget);
    expect(find.text('Sua sessão será encerrada.'), findsOneWidget);
    expect(find.text('Ficar'), findsOneWidget);
    expect(find.text('Sair da conta'), findsOneWidget);
    expect(repository.signOutCalls, 0);

    final dialog = tester.widget<Dialog>(find.byType(Dialog));
    expect(dialog.semanticsRole, ui.SemanticsRole.dialog);
    expect(
      tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).dismissible,
      isFalse,
    );
    expect(find.byWidgetPredicate((widget) => widget is PopScope), findsWidgets);
    expect(find.byType(NinhoFocusRing), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Foco inicial seguro em Ficar e retorno ao botão Sair ao cancelar',
      (tester) async {
    await _pumpScreen(tester, _RecordingAuthRepository(signedIn: true));

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    expect(FocusManager.instance.primaryFocus?.debugLabel, 'ficar');

    await tester.tap(find.text('Ficar'));
    await tester.pumpAndSettle();

    expect(find.text('Sair da conta?'), findsNothing);
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'sair-conta');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tab e Shift+Tab navegam sem armadilha e Enter aciona',
      (tester) async {
    final repository = _RecordingAuthRepository(signedIn: true);
    await _pumpScreen(tester, repository);

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    expect(FocusManager.instance.primaryFocus?.debugLabel, 'ficar');

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'sair-da-conta');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'ficar');

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.text('Sair da conta?'), findsNothing);
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'sair-conta');
    expect(repository.signOutCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Esc cancela a confirmação sem sair da conta', (tester) async {
    final repository = _RecordingAuthRepository(signedIn: true);
    await _pumpScreen(tester, repository);

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text('Sair da conta?'), findsNothing);
    expect(repository.signOutCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Botão voltar cancela a confirmação sem sair da conta',
      (tester) async {
    final repository = _RecordingAuthRepository(signedIn: true);
    await _pumpScreen(tester, repository);

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    await tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .maybePop();
    await tester.pumpAndSettle();

    expect(find.text('Sair da conta?'), findsNothing);
    expect(repository.signOutCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tocar fora da modal não sai da conta nem fecha', (tester) async {
    final repository = _RecordingAuthRepository(signedIn: true);
    await _pumpScreen(tester, repository);

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.text('Sair da conta?'), findsOneWidget);
    expect(repository.signOutCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sair da conta aguarda conclusão, mostra Saindo... e Sessão encerrada.',
      (tester) async {
    final completer = Completer<void>();
    final repository = _RecordingAuthRepository(
      signedIn: true,
      signOutFuture: completer.future,
    );
    await _pumpScreen(tester, repository);

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sair da conta'));
    await tester.pump();

    expect(find.text('Saindo...'), findsOneWidget);
    expect(find.text('Sessão encerrada.'), findsNothing);
    expect(repository.signOutCalls, 1);

    completer.complete();
    await tester.pumpAndSettle();

    expect(find.text('Sessão encerrada.'), findsOneWidget);
    expect(
      tester
          .widget<Semantics>(
            find.ancestor(
              of: find.text('Sessão encerrada.'),
              matching: find.byType(Semantics),
            ).first,
          )
          .properties
          .role,
      ui.SemanticsRole.status,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Falha mostra mensagem humana com Tentar novamente e Voltar',
      (tester) async {
    final repository = _RecordingAuthRepository(signedIn: true, throwAsync: true);
    await _pumpScreen(tester, repository);

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair da conta'));
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível sair agora. Tente novamente.'), findsOneWidget);
    expect(find.text('Tentar novamente'), findsOneWidget);
    expect(find.text('Voltar'), findsOneWidget);
    expect(find.text('Sessão encerrada.'), findsNothing);
    expect(find.textContaining('StateError'), findsNothing);
    expect(find.textContaining('detalhe técnico'), findsNothing);
    expect(
      tester
          .widget<Semantics>(
            find.ancestor(
              of: find.text('Não foi possível sair agora. Tente novamente.'),
              matching: find.byType(Semantics),
            ).first,
          )
          .properties
          .role,
      ui.SemanticsRole.alert,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tentar novamente após falha chama signOut novamente',
      (tester) async {
    final repository = _RecordingAuthRepository(signedIn: true, throwAsync: true);
    await _pumpScreen(tester, repository);

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair da conta'));
    await tester.pumpAndSettle();
    expect(find.text('Não foi possível sair agora. Tente novamente.'), findsOneWidget);

    repository.throwAsync = false;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(repository.signOutCalls, 2);
    expect(find.text('Sessão encerrada.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Voltar após falha cancela sem sair da conta', (tester) async {
    final repository = _RecordingAuthRepository(signedIn: true, throwAsync: true);
    await _pumpScreen(tester, repository);

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair da conta'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Voltar'));
    await tester.pumpAndSettle();

    expect(find.text('Sair da conta?'), findsNothing);
    expect(repository.signOutCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Semântica de diálogo inclui rótulo e descrição', (tester) async {
    await _pumpScreen(tester, _RecordingAuthRepository(signedIn: true));

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    final semantics = tester.widgetList<Semantics>(find.byType(Semantics));
    final labels = semantics.map((s) => s.properties.label).toSet();
    expect(labels.contains('Sair da conta?'), isTrue);
    expect(
      semantics.any((s) => s.properties.hint == 'Sua sessão será encerrada.'),
      isTrue,
    );
    expect(
      semantics.any((s) => s.properties.header == true),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sem linguagem clínica, culpa ou perda de dados', (tester) async {
    await _pumpScreen(tester, _RecordingAuthRepository(signedIn: true));

    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    expect(find.textContaining('diagnóstico'), findsNothing);
    expect(find.textContaining('clínico'), findsNothing);
    expect(find.textContaining('apagar'), findsNothing);
    expect(find.textContaining('excluir'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpScreen(
  WidgetTester tester,
  AuthRepository repository,
) async {
  final viewModel = ProfileViewModel(authRepository: repository);
  addTearDown(viewModel.dispose);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: ProfileScreen(viewModel: viewModel),
    ),
  );
  await tester.pump();
}

class _RecordingAuthRepository implements AuthRepository {
  _RecordingAuthRepository({
    this._signedIn = false,
    this.signOutFuture,
    this.throwAsync = false,
  });

  bool _signedIn;
  final Future<void>? signOutFuture;
  bool throwAsync;
  int signOutCalls = 0;

  @override
  bool get isSignedIn => _signedIn;

  @override
  Future<AuthOutcome> signIn({required String email, required String password}) =>
      Future<AuthOutcome>.value(AuthOutcome.signedIn);

  @override
  Future<SignUpOutcome> signUp({required String email, required String password}) =>
      Future<SignUpOutcome>.value(SignUpOutcome.created);

  @override
  Future<AuthOutcome> signInWithGoogle() =>
      Future<AuthOutcome>.value(AuthOutcome.signedIn);

  @override
  Future<bool> sendPasswordResetEmail(String email) => Future<bool>.value(true);

  @override
  Future<void> signOut() {
    signOutCalls++;
    if (throwAsync) {
      return Future<void>.error(StateError('detalhe técnico sensível'));
    }
    _signedIn = false;
    return signOutFuture ?? Future<void>.value();
  }
}
