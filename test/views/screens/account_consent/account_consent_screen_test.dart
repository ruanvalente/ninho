import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ninho/app/theme/app_theme.dart';
import 'package:ninho/core/design_system/ninho_button.dart';
import 'package:ninho/models/entities/consent_record.dart';
import 'package:ninho/models/legal_documents.dart';
import 'package:ninho/models/repositories/account_access_repository.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/consent_repository.dart';
import 'package:ninho/viewmodels/account_consent_view_model.dart';
import 'package:ninho/views/screens/account_consent/account_consent_screen.dart';
import 'package:ninho/views/screens/legal/legal_document_screen.dart';

const _accept = 'Aceitar e continuar';
const _leave = 'Sair da conta';
const _terms = 'Termos de uso';
const _privacy = 'Política de privacidade';

void main() {
  testWidgets('abre os documentos e volta sem aceitar automaticamente', (
    tester,
  ) async {
    final fixture = await _pump(tester);
    expect(_button(tester, _accept).onPressed, isNull);

    for (final document in [termsOfUse, privacyPolicy]) {
      await _tap(tester, document.title);
      await tester.pumpAndSettle();
      expect(find.text(document.title), findsOneWidget);
      expect(find.text(document.draftNotice), findsOneWidget);
      expect(
        find.textContaining('Versão ${document.version} · Atualizado em'),
        findsOneWidget,
      );
      expect(find.text(document.sections.first.body), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(_checkbox(tester).value, isFalse);
      expect(_button(tester, _accept).onPressed, isNull);
    }

    await _selectConsent(tester);
    await _tap(tester, _terms);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_checkbox(tester).value, isTrue);
    expect(_button(tester, _accept).onPressed, isNotNull);
    expect(fixture.repository.record, isNull);
  });

  testWidgets(
    'bloqueia ações ao gravar, informa falha e permite tentar novamente',
    (tester) async {
      final fixture = await _pump(tester);
      final write = Completer<void>();
      fixture.repository.pendingWrite = write;
      await _selectConsent(tester);
      await _tap(tester, _accept);
      await tester.pump();

      expect(find.text('Aguarde…'), findsOneWidget);
      for (final label in [_terms, _privacy, _accept, _leave]) {
        expect(_button(tester, label).onPressed, isNull);
      }
      expect(_checkbox(tester).onChanged, isNull);

      write.completeError(StateError('storage unavailable'));
      await tester.pumpAndSettle();
      final error = find.text(
        'Não foi possível registrar seu aceite. Tente novamente.',
      );
      expect(error, findsOneWidget);
      expect(
        tester
            .widgetList<Semantics>(
              find.ancestor(of: error, matching: find.byType(Semantics)),
            )
            .any((semantics) => semantics.properties.liveRegion == true),
        isTrue,
      );
      expect(fixture.repository.record, isNull);
      expect(fixture.finishes, 0);
      expect(_checkbox(tester).value, isTrue);
      fixture.repository.pendingWrite = null;

      await _tap(tester, _accept);
      await tester.pumpAndSettle();
      expect(fixture.repository.record?.termsVersion, termsOfUse.version);
      expect(fixture.repository.record?.privacyVersion, privacyPolicy.version);
      expect(fixture.finishes, 1);
    },
  );

  testWidgets(
    'sair não registra aceite, e retorno do sistema não contorna a confirmação',
    (tester) async {
      final fixture = await _pump(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Antes de continuar'), findsOneWidget);
      await _tap(tester, _leave);
      await tester.pumpAndSettle();
      expect(fixture.auth.isSignedIn, isFalse);
      expect(fixture.repository.record, isNull);
      expect(fixture.finishes, 1);
    },
  );

  testWidgets('alcança ação e fim do documento a 320 dp e texto 200%', (
    tester,
  ) async {
    await _pump(tester, compact: true);
    await _selectConsent(tester);
    final accept = find.text(_accept);
    await tester.ensureVisible(accept);
    await tester.pumpAndSettle();
    expect(accept.hitTestable(), findsOneWidget);
    await _tap(tester, _privacy);
    await tester.pumpAndSettle();
    final lastSection = find.text(privacyPolicy.sections.last.heading);
    await tester.ensureVisible(lastSection);
    await tester.pumpAndSettle();
    expect(lastSection.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

NinhoButton _button(WidgetTester tester, String label) => tester
    .widgetList<NinhoButton>(find.byType(NinhoButton))
    .singleWhere((button) => button.label == label);

CheckboxListTile _checkbox(WidgetTester tester) =>
    tester.widget<CheckboxListTile>(find.byType(CheckboxListTile));

Future<void> _selectConsent(WidgetTester tester) async {
  final checkbox = find.byType(CheckboxListTile);
  await tester.ensureVisible(checkbox);
  await tester.tap(checkbox);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label);
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
}

Future<_Fixture> _pump(WidgetTester tester, {bool compact = false}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = compact
      ? const Size(320, 640)
      : const Size(390, 844);
  addTearDown(tester.view.reset);
  final fixture = _Fixture();
  await fixture.auth.signInWithGoogle();
  final controller = AccountConsentViewModel(
    auth: fixture.auth,
    access: AccountAccessRepository(
      accountId: 'test-account',
      currentAccountId: () => 'test-account',
      consentRepository: fixture.repository,
    ),
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(compact ? 2 : 1)),
        child: child!,
      ),
      routes: {
        '/termos-de-uso': (_) => LegalDocumentScreen(document: termsOfUse),
        '/politica-de-privacidade': (_) =>
            LegalDocumentScreen(document: privacyPolicy),
      },
      home: AccountConsentScreen(
        viewModel: controller,
        onFinished: () => fixture.finishes++,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return fixture;
}

class _Fixture {
  final repository = _Consent();
  final auth = LocalAuthRepository();
  int finishes = 0;
}

class _Consent implements ConsentRepository {
  ConsentRecord? record;
  Completer<void>? pendingWrite;

  @override
  Future<void> clearConsent() async => record = null;

  @override
  Future<ConsentRecord?> getConsent() async => record;

  @override
  Future<void> recordConsent(ConsentRecord consent) async {
    await pendingWrite?.future;
    record = consent;
  }
}
