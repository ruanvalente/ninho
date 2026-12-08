import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/core/design_system/ninho_focus_ring.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/data_deletion_repository.dart';
import 'package:ninho/viewmodels/profile_view_model.dart';
import 'package:ninho/views/screens/profile/profile_screen.dart';

void main() {
  testWidgets('Perfil mostra seção Conta com ação Sair visível', (tester) async {
    await _pumpScreen(tester, _RecordingAuthRepository(signedIn: true));

    expect(find.text('Perfil e configurações'), findsOneWidget);
    expect(find.text('Conta'), findsOneWidget);
    expect(find.text('Sair'), findsOneWidget);
    expect(find.text('Sair da conta'), findsNothing);
    expect(find.text('Sair da atividade'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Opções Em breve são anunciadas sem ação de toque', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await _pumpScreen(tester, _RecordingAuthRepository(signedIn: true));

      final item = find.bySemanticsLabel('Notificações, Em breve');
      expect(item, findsOneWidget);
      final data = tester.getSemantics(item).getSemanticsData();
      expect(data.flagsCollection.isEnabled, ui.Tristate.isFalse);
      expect(data.hasAction(ui.SemanticsAction.tap), isFalse);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('Sair abre confirmação acessível e não sai da conta direto',
      (tester) async {
    final repository = _RecordingAuthRepository(signedIn: true);
    await _pumpScreen(tester, repository);

    await tester.ensureVisible(find.text('Sair'));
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

    await tester.ensureVisible(find.text('Sair'));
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

    await tester.ensureVisible(find.text('Sair'));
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

    await tester.ensureVisible(find.text('Sair'));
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

    await tester.ensureVisible(find.text('Sair'));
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

    await tester.ensureVisible(find.text('Sair'));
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

    await tester.ensureVisible(find.text('Sair'));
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

    await tester.ensureVisible(find.text('Sair'));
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

    await tester.ensureVisible(find.text('Sair'));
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

    await tester.ensureVisible(find.text('Sair'));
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

    await tester.ensureVisible(find.text('Sair'));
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

    await tester.ensureVisible(find.text('Sair'));
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();

    expect(find.textContaining('diagnóstico'), findsNothing);
    expect(find.textContaining('clínico'), findsNothing);
    expect(find.textContaining('apagar'), findsNothing);
    // "Excluir" existe na seção de privacidade, mas não no diálogo de sair.
    expect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.textContaining('excluir'),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Perfil mostra seção Privacidade e dados com as ações',
      (tester) async {
    await _pumpScreen(tester, _RecordingAuthRepository(signedIn: true));

    expect(find.text('Privacidade e dados'), findsOneWidget);
    expect(find.text('Termos de uso'), findsOneWidget);
    expect(find.text('Política de privacidade'), findsOneWidget);
    expect(find.text('Excluir dados da criança'), findsOneWidget);
    expect(find.text('Excluir conta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Excluir dados da criança pede confirmação e exclui sem sair da conta',
      (tester) async {
    final authRepository = _RecordingAuthRepository(signedIn: true);
    final deletionRepository = _FakeDataDeletionRepository();
    await _pumpScreen(
      tester,
      authRepository,
      dataDeletionRepository: deletionRepository,
    );

    await tester.ensureVisible(find.text('Excluir dados da criança'));
    await tester.tap(find.text('Excluir dados da criança'));
    await tester.pumpAndSettle();

    expect(find.text('Excluir dados da criança?'), findsOneWidget);
    expect(
      find.textContaining('histórico de atividades da criança'),
      findsOneWidget,
    );
    expect(find.text('Cancelar'), findsOneWidget);
    expect(find.text('Excluir dados'), findsOneWidget);
    expect(deletionRepository.deleteChildDataCalls, 0);

    await tester.tap(find.text('Excluir dados'));
    await tester.pumpAndSettle();

    expect(deletionRepository.deleteChildDataCalls, 1);
    expect(deletionRepository.deleteAccountDataCalls, 0);
    expect(find.text('Dados da criança excluídos.'), findsOneWidget);
    expect(find.text('Voltar'), findsOneWidget);
    expect(authRepository.isSignedIn, isTrue);

    await tester.tap(find.text('Voltar'));
    await tester.pumpAndSettle();

    expect(find.text('Excluir dados da criança?'), findsNothing);
    expect(find.text('Excluir dados da criança'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cancelar exclusão não apaga nada', (tester) async {
    final deletionRepository = _FakeDataDeletionRepository();
    await _pumpScreen(
      tester,
      _RecordingAuthRepository(signedIn: true),
      dataDeletionRepository: deletionRepository,
    );

    await tester.ensureVisible(find.text('Excluir dados da criança'));
    await tester.tap(find.text('Excluir dados da criança'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Excluir dados da criança?'), findsNothing);
    expect(deletionRepository.deleteChildDataCalls, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Excluir conta pede confirmação e exclui a conta',
      (tester) async {
    final authRepository = _RecordingAuthRepository(signedIn: true);
    final deletionRepository = _FakeDataDeletionRepository();
    await _pumpScreen(
      tester,
      authRepository,
      dataDeletionRepository: deletionRepository,
    );

    await tester.ensureVisible(find.text('Excluir conta'));
    await tester.tap(find.text('Excluir conta'));
    await tester.pumpAndSettle();

    expect(find.text('Excluir conta?'), findsOneWidget);
    expect(find.textContaining('não pode ser recuperada'), findsOneWidget);
    expect(authRepository.deleteAccountCalls, 0);

    await tester.tap(find.text('Excluir conta').last);
    await tester.pumpAndSettle();

    expect(authRepository.deleteAccountCalls, 1);
    expect(deletionRepository.deleteAccountDataCalls, 1);
    expect(find.text('Conta excluída.'), findsOneWidget);
    expect(authRepository.isSignedIn, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Falha ao excluir dados mostra mensagem humana e permite retry',
      (tester) async {
    final deletionRepository = _FakeDataDeletionRepository(shouldThrow: true);
    await _pumpScreen(
      tester,
      _RecordingAuthRepository(signedIn: true),
      dataDeletionRepository: deletionRepository,
    );

    await tester.ensureVisible(find.text('Excluir dados da criança'));
    await tester.tap(find.text('Excluir dados da criança'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir dados'));
    await tester.pumpAndSettle();

    expect(
      find.text('Não foi possível excluir os dados agora. Tente novamente.'),
      findsOneWidget,
    );
    expect(find.text('Tentar novamente'), findsOneWidget);
    expect(find.text('Voltar'), findsOneWidget);
    expect(find.textContaining('StateError'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Falha ao excluir conta sem login recente pede novo login',
      (tester) async {
    final authRepository = _RecordingAuthRepository(
      signedIn: true,
      deleteAccountOutcome: DeleteAccountOutcome.requiresRecentLogin,
    );
    final deletionRepository = _FakeDataDeletionRepository();
    await _pumpScreen(
      tester,
      authRepository,
      dataDeletionRepository: deletionRepository,
    );

    await tester.ensureVisible(find.text('Excluir conta'));
    await tester.tap(find.text('Excluir conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir conta').last);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Por segurança, faça login novamente e depois tente excluir a conta.',
      ),
      findsOneWidget,
    );
    expect(deletionRepository.deleteAccountDataCalls, 0);
    expect(authRepository.isSignedIn, isTrue);
    expect(tester.takeException(), isNull);
  });
  for (final highContrast in [false, true]) {
    testWidgets('Excluir conta separa ação segura e destrutiva (contraste: $highContrast)',
        (tester) async {
      final auth = _RecordingAuthRepository(signedIn: true);
      await _pumpScreen(tester, auth, highContrast: highContrast);

      await tester.ensureVisible(find.text('Excluir conta'));
      await tester.tap(find.text('Excluir conta'));
      await tester.pumpAndSettle();

      final dialog = find.byType(Dialog);
      final cancel = find.descendant(of: dialog, matching: find.text('Cancelar'));
      final confirm = find.descendant(of: dialog, matching: find.byType(FilledButton));
      final element = tester.element(confirm);
      final scheme = Theme.of(element).colorScheme;
      final buttonTheme = FilledButtonTheme.of(element).style!;
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'cancelar-exclusao');
      expect(buttonTheme.backgroundColor?.resolve({}), scheme.error);
      expect(buttonTheme.foregroundColor?.resolve({}), scheme.onError);
      expect(tester.getBottomLeft(cancel).dy, lessThan(tester.getTopLeft(confirm).dy));
      expect(tester.getSize(confirm).height, greaterThanOrEqualTo(48));
      expect(auth.deleteAccountCalls, 0);

      await tester.tap(cancel);
      await tester.pumpAndSettle();
      expect(auth.deleteAccountCalls, 0);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'excluir-conta');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Limpeza pendente com texto ampliado bloqueia voltar e repete só a limpeza local',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final auth = _RecordingAuthRepository();
    final local = _FakeDataDeletionRepository(shouldThrow: true);
    final viewModel = ProfileViewModel(
      authRepository: auth,
      dataDeletionRepository: local,
      resumeAccountCleanup: true,
    );
    addTearDown(viewModel.dispose);
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      navigatorKey: navigator,
      home: const Scaffold(body: Text('Destino protegido')),
    ));
    navigator.currentState!.push<void>(MaterialPageRoute(
      builder: (_) => AccountCleanupScreen(viewModel: viewModel),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Limpeza pendente'), findsOneWidget);
    expect(find.text(ProfileViewModel.cleanupPendingMessage), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    expect(find.text('Voltar'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AccountCleanupScreen), findsOneWidget);

    final retry = find.text('Concluir limpeza');
    await tester.ensureVisible(retry);
    await tester.pumpAndSettle();
    expect(retry.hitTestable(), findsOneWidget);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(local.deleteAccountDataCalls, 1);
    expect(auth.deleteAccountCalls, 0);
    expect(viewModel.isCleanupPending, isTrue);

    local.shouldThrow = false;
    await tester.ensureVisible(retry);
    await tester.pumpAndSettle();
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(local.deleteAccountDataCalls, 2);
    expect(auth.deleteAccountCalls, 0);
    expect(viewModel.isSuccess, isTrue);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpScreen(
  WidgetTester tester,
  AuthRepository repository, {
  DataDeletionRepository? dataDeletionRepository,
  bool highContrast = false,
}) async {
  final viewModel = ProfileViewModel(
    authRepository: repository,
    dataDeletionRepository: dataDeletionRepository,
  );
  addTearDown(viewModel.dispose);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.forContrast(enabled: highContrast),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(highContrast: highContrast),
        child: child!,
      ),
      home: ProfileScreen(viewModel: viewModel),
    ),
  );
  await tester.pump();
}

class _RecordingAuthRepository extends AuthRepository {
  _RecordingAuthRepository({
    this._signedIn = false,
    this.signOutFuture,
    this.throwAsync = false,
    this.deleteAccountOutcome = DeleteAccountOutcome.deleted,
  });

  bool _signedIn;
  final Future<void>? signOutFuture;
  bool throwAsync;
  final DeleteAccountOutcome deleteAccountOutcome;
  int signOutCalls = 0;
  int deleteAccountCalls = 0;

  @override
  bool get isSignedIn => _signedIn;

  @override
  Future<AuthOutcome> signIn({required String email, required String password}) =>
      Future<AuthOutcome>.value(AuthOutcome.signedIn);

  @override
  Future<SignUpOutcome> signUp({required String email, required String password,
    String? displayName,
  }) =>
      Future<SignUpOutcome>.value(SignUpOutcome.created);

  @override
  Future<AuthOutcome> signInWithGoogle() =>
      Future<AuthOutcome>.value(AuthOutcome.signedIn);

  @override
  Future<bool> sendPasswordResetEmail(String email) => Future<bool>.value(true);

  @override
  Future<DeleteAccountOutcome> deleteAccount() {
    deleteAccountCalls++;
    if (deleteAccountOutcome == DeleteAccountOutcome.deleted) {
      _signedIn = false;
    }
    return Future<DeleteAccountOutcome>.value(deleteAccountOutcome);
  }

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

class _FakeDataDeletionRepository implements DataDeletionRepository {
  _FakeDataDeletionRepository({this.shouldThrow = false});

  bool shouldThrow;
  int deleteChildDataCalls = 0;
  int deleteAccountDataCalls = 0;

  @override
  Future<void> deleteChildData() async {
    deleteChildDataCalls++;
    if (shouldThrow) throw StateError('detalhe técnico');
  }

  @override
  Future<void> deleteAccountData() async {
    deleteAccountDataCalls++;
    if (shouldThrow) throw StateError('detalhe técnico');
  }
}
