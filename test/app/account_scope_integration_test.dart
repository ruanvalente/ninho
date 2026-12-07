import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/app/account_scoped_ninho_app.dart';
import 'package:ninho/models/datasources/account_storage_scope.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/consent_record.dart';
import 'package:ninho/models/entities/sensory_preferences.dart';
import 'package:ninho/models/legal_documents.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/local_account_repositories.dart';
import 'package:ninho/models/repositories/scoped_account_cleanup_store.dart';
import 'package:ninho/models/repositories/sensory_preferences_repository.dart';
import 'package:ninho/viewmodels/sensory_preferences_view_model.dart';

void main() {
  testWidgets('login mantém os campos e habilita Entrar ao mudar o tema', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final auth = _Accounts();
    addTearDown(auth.changes.close);
    final app = _app(auth, tester);
    await tester.pumpWidget(app);
    await _settleStartup(tester);

    final email = find.byType(TextField).first;
    final password = find.byType(TextField).last;
    final submit = find.widgetWithText(FilledButton, 'Entrar');
    VoidCallback? submitAction() =>
        tester.widget<FilledButton>(submit).onPressed;

    await tester.enterText(email, 'teste@example.com');
    await tester.pump();
    expect(submitAction(), isNull);

    await app.sensoryPreferencesViewModel.update(
      contrastMode: ContrastMode.high,
    );
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(email).controller!.text, 'teste@example.com');

    await tester.enterText(password, 'senha-ficticia');
    await tester.pump();
    expect(submitAction(), isNotNull);

    await tester.enterText(email, '');
    await tester.pump();
    expect(submitAction(), isNull);

    await tester.enterText(email, 'teste@example.com');
    await tester.pump();
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await _settleStartup(tester);
    expect(auth.id, 'email');
    expect(find.text('Antes de continuar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Google exige aceite no primeiro acesso e não usa aceite legado',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'consent_record': '{"termsVersion":"1.0","privacyVersion":"1.0","acceptedAt":"2026-12-01T00:00:00Z"}',
      });
      final auth = _Accounts()..names['google'] = 'Íris Oliveira';
      addTearDown(auth.changes.close);
      final app = _app(auth, tester);
      await tester.pumpWidget(app);
      await _settleStartup(tester);

      await tester.tap(find.text('Entrar com Google'));
      await tester.pump();
      await _settleStartup(tester);

      expect(find.text('Antes de continuar'), findsOneWidget);
      expect(find.text('Um espaço para aprender no seu ritmo'), findsNothing);
      expect(await _data('google').consent.getConsent(), isNull);

      await tester.tap(find.byType(CheckboxListTile));
      await tester.pump();
      await tester.tap(find.text('Aceitar e continuar'));
      await tester.pump();
      await _settleStartup(tester);

      expect(find.text('Antes de continuar'), findsNothing);
      expect(find.text('Um espaço para aprender no seu ritmo'), findsOneWidget);
      expect(await _data('google').consent.getConsent(), isNotNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(app);
      await _settleStartup(tester);
      expect(find.text('Antes de continuar'), findsNothing);
      await _completeWithoutChildName(tester);
      expect(find.text('Olá, Íris!'), findsOneWidget);
      expect(find.text('Olá, Íris Oliveira!'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('aceite continua após reconstruir a rota por mudança de tema', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final auth = _Accounts()..id = 'email';
    addTearDown(auth.changes.close);
    final app = _app(auth, tester);
    await tester.pumpWidget(app);
    await _settleStartup(tester);

    final checkbox = find.byType(CheckboxListTile);
    await tester.tap(checkbox);
    await tester.pump();
    expect(tester.widget<CheckboxListTile>(checkbox).value, isTrue);

    await app.sensoryPreferencesViewModel.update(
      contrastMode: ContrastMode.high,
    );
    await tester.pumpAndSettle();

    expect(tester.widget<CheckboxListTile>(checkbox).value, isTrue);
    await tester.tap(find.text('Aceitar e continuar'));
    await tester.pump();
    await _settleStartup(tester);

    expect(find.text('Antes de continuar'), findsNothing);
    expect(find.text('Um espaço para aprender no seu ritmo'), findsOneWidget);
    expect(await _data('email').consent.getConsent(), isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sessão retomada com aceite antigo não chega à Home', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final auth = _Accounts()..id = 'email';
    addTearDown(auth.changes.close);
    final b = _data('email');
    await b.consent.recordConsent(
      ConsentRecord(
        termsVersion: 'antiga',
        privacyVersion: 'antiga',
        acceptedAt: DateTime.utc(2026, 1, 1),
      ),
    );
    await b.onboarding.markCompleted();

    await tester.pumpWidget(_app(auth, tester));
    await _settleStartup(tester);
    expect(find.text('Antes de continuar'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.text('Sair da conta'));
    await tester.pump();
    await _settleStartup(tester);
    expect(find.text('Que bom ter você de volta.'), findsOneWidget);
    expect((await b.consent.getConsent())?.termsVersion, 'antiga');
    expect(tester.takeException(), isNull);
  });

  testWidgets('cadastro por e-mail registra aceite no UID criado', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final auth = _Accounts();
    addTearDown(auth.changes.close);
    await tester.pumpWidget(_app(auth, tester));
    await _settleStartup(tester);
    final signup = find.text('Criar conta');
    await tester.ensureVisible(signup);
    await tester.tap(signup);
    await tester.pumpAndSettle();
    expect(find.text('Vamos começar com o básico.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Ana');
    await tester.enterText(find.byType(TextField).at(1), 'ana@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'senhaSegura123');
    await tester.enterText(find.byType(TextField).at(3), 'senhaSegura123');
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    final submit = find.widgetWithText(FilledButton, 'Criar conta');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();
    await _settleStartup(tester);

    expect(auth.id, 'email');
    expect(auth.currentDisplayName, 'Ana');
    expect(await _data('email').consent.getConsent(), isNotNull);
    expect(await _data('other').consent.getConsent(), isNull);
    expect(find.text('Antes de continuar'), findsNothing);
    expect(find.text('Um espaço para aprender no seu ritmo'), findsOneWidget);
    await _completeWithoutChildName(tester);
    expect(find.text('Olá, Ana!'), findsOneWidget);

    auth.setAccount(null);
    await tester.pump();
    await _settleStartup(tester);
    expect(find.text('Olá, Ana!'), findsNothing);
    await tester.enterText(find.byType(TextField).first, 'ana@example.com');
    await tester.enterText(find.byType(TextField).last, 'senhaSegura123');
    await tester.pumpAndSettle();
    final login = find.widgetWithText(FilledButton, 'Entrar');
    await tester.ensureVisible(login);
    await tester.tap(login);
    await tester.pump();
    await _settleStartup(tester);
    expect(auth.id, 'email');
    await _completeWithoutChildName(tester);
    expect(find.text('Olá, Ana!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('troca descarta a Home antiga e voltar recupera o mesmo perfil', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final auth = _Accounts()..id = 'google';
    addTearDown(auth.changes.close);
    await _seedHome('google', 'Luna A');
    await _seedHome('email', 'Bia B');

    await tester.pumpWidget(_app(auth, tester));
    await _settleStartup(tester);
    expect(find.textContaining(', Luna!'), findsOneWidget);
    expect(find.textContaining('Bia B'), findsNothing);

    auth.setAccount('email');
    await tester.pump();
    await _settleStartup(tester);
    expect(find.textContaining(', Bia!'), findsOneWidget);
    expect(find.textContaining('Luna A'), findsNothing);

    auth.setAccount('google');
    await tester.pump();
    await _settleStartup(tester);
    expect(find.textContaining(', Luna!'), findsOneWidget);
    expect(find.textContaining('Bia B'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('alternar contas sem perfil não reaproveita o nome antigo', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final auth = _Accounts()
      ..id = 'google'
      ..names['google'] = 'Íris Oliveira'
      ..names['email'] = 'Ana Costa';
    addTearDown(auth.changes.close);
    await _seedHome('google', '');
    await _seedHome('email', '');

    await tester.pumpWidget(_app(auth, tester));
    await _settleStartup(tester);
    expect(find.text('Olá, Íris!'), findsOneWidget);
    auth.setAccount('email');
    await tester.idle();
    await tester.pump();
    expect(find.text('Olá, Íris!'), findsNothing);
    await _settleStartup(tester);
    expect(find.text('Olá, Ana!'), findsOneWidget);
    expect(find.text('Olá, Íris!'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saudação do responsável usa apenas a conta ativa', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final auth = _Accounts()..id = 'google';
    auth.names['google'] = 'Íris Oliveira';
    addTearDown(auth.changes.close);
    await _seedHome('google', 'Luna A');
    await _seedHome('email', 'Bia B');

    Future<void> openGuardianHome() async {
      final navigator =
          tester.state<NavigatorState>(find.byType(Navigator).first);
      navigator.pushNamed('/home-responsavel');
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(_app(auth, tester));
    await _settleStartup(tester);
    expect(find.textContaining(', Luna!'), findsOneWidget);
    expect(find.textContaining('Íris'), findsNothing);
    await openGuardianHome();
    expect(find.textContaining(', Íris!'), findsOneWidget);
    expect(find.textContaining(', Luna!'), findsNothing);

    auth.setAccount('email');
    await tester.pump();
    await _settleStartup(tester);
    await openGuardianHome();
    expect(find.textContaining('Íris'), findsNothing);
    expect(find.textContaining(', Bia!'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ao reabrir, limpeza pendente de A não remove perfil de B', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final auth = _Accounts()..id = 'email';
    addTearDown(auth.changes.close);
    await _seedHome('google', 'Luna A');
    await _seedHome('email', 'Bia B');
    await const ScopedAccountCleanupStore('google').markPending();

    await tester.pumpWidget(_app(auth, tester));
    await _settleStartup(tester);
    expect(find.text('Limpeza pendente'), findsOneWidget);
    expect(find.textContaining('Bia B'), findsNothing);

    await tester.tap(find.text('Concluir limpeza'));
    await tester.pump();
    await _settleStartup(tester);
    expect(await _data('google').childProfile.getProfile(), isNull);
    expect((await _data('email').childProfile.getProfile())?.name, 'Bia B');
    expect(await ScopedAccountCleanupStore.pendingAccountId(), isNull);
    expect(auth.id, 'email');
    expect(tester.takeException(), isNull);
  });
}

LocalAccountRepositories _data(String id) =>
    LocalAccountRepositories(AccountStorageScope(id));

AccountScopedNinhoApp _app(_Accounts auth, WidgetTester tester) {
  final sensory = SensoryPreferencesViewModel(
    repository: const DefaultSensoryPreferencesRepository(),
  );
  addTearDown(sensory.dispose);
  return AccountScopedNinhoApp(
    authRepository: auth,
    currentAccountId: () => auth.id,
    accountChanges: auth.changes.stream,
    sensoryPreferencesViewModel: sensory,
  );
}

Future<void> _seedHome(String id, String name) async {
  final data = _data(id);
  final now = DateTime.utc(2026, 12, 6);
  await data.childProfile.saveProfile(
    ChildProfile(id: id, name: name, createdAt: now, updatedAt: now),
  );
  await data.consent.recordConsent(
    ConsentRecord(
      termsVersion: termsOfUse.version,
      privacyVersion: privacyPolicy.version,
      acceptedAt: now,
    ),
  );
  await data.onboarding.markCompleted();
}

Future<void> _settleStartup(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

Future<void> _completeWithoutChildName(WidgetTester tester) async {
  Future<void> tap(String label) async {
    final action = find.text(label);
    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pumpAndSettle();
  }

  if (find.text('Um espaço para aprender no seu ritmo').evaluate().isNotEmpty) {
    await tap('Continuar');
    await tap('Continuar');
    await tap('Pular introdução');
  }
  await tap('Criança/adolescente');
  await tap('Configurar isso mais tarde');
  await tap('Configurar isso mais tarde');
}

class _Accounts extends AuthRepository {
  String? id;
  final names = <String, String>{};
  final changes = StreamController<String?>.broadcast();

  void setAccount(String? value) {
    id = value;
    changes.add(value);
  }

  @override
  bool get isSignedIn => id != null;

  @override
  String? get currentDisplayName => names[id];

  @override
  Future<AuthOutcome> signInWithGoogle() async {
    setAccount('google');
    return AuthOutcome.signedIn;
  }

  @override
  Future<AuthOutcome> signIn({
    required String email,
    required String password,
  }) async {
    setAccount('email');
    return AuthOutcome.signedIn;
  }

  @override
  Future<SignUpOutcome> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (displayName != null) names['email'] = displayName;
    setAccount('email');
    return SignUpOutcome.created;
  }

  @override
  Future<void> signOut() async => setAccount(null);
}
