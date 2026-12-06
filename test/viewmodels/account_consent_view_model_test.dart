import 'package:flutter_test/flutter_test.dart';
import 'package:ninho/models/entities/consent_record.dart';
import 'package:ninho/models/legal_documents.dart';
import 'package:ninho/models/repositories/account_access_repository.dart';
import 'package:ninho/models/repositories/auth_repository.dart';
import 'package:ninho/models/repositories/consent_repository.dart';
import 'package:ninho/viewmodels/account_consent_view_model.dart';

void main() {
  test('aceite ausente ou desatualizado não concede acesso', () async {
    final repository = _Consent();
    final access = AccountAccessRepository(
      accountId: 'a',
      currentAccountId: () => 'a',
      consentRepository: repository,
    );
    expect(await access.checkConsent(), isFalse);
    repository.record = ConsentRecord(
      termsVersion: termsOfUse.version,
      privacyVersion: 'antiga',
      acceptedAt: DateTime.utc(2026),
    );
    expect(await access.checkConsent(), isFalse);
    await access.acceptCurrentDocuments();
    expect(await access.checkConsent(), isTrue);
    expect(repository.record?.privacyVersion, privacyPolicy.version);
  });

  test(
    'falha no armazenamento mantém acesso bloqueado e permite retry',
    () async {
      final repository = _Consent()..failWrites = true;
      final access = AccountAccessRepository(
        accountId: 'a',
        currentAccountId: () => 'a',
        consentRepository: repository,
      );
      final viewModel = AccountConsentViewModel(
        access: access,
        auth: LocalAuthRepository(),
      );
      addTearDown(viewModel.dispose);

      await viewModel.accept();
      expect(repository.writes, 0);
      viewModel.setAccepted(true);
      await viewModel.accept();
      expect(
        viewModel.error,
        'Não foi possível registrar seu aceite. Tente novamente.',
      );
      expect(viewModel.finished, isFalse);
      expect(access.canAccess, isFalse);
      repository.failWrites = false;
      await viewModel.accept();
      expect(viewModel.finished, isTrue);
      expect(access.canAccess, isTrue);
    },
  );

  test(
    'aceite não libera a sessão se o UID mudar durante a gravação',
    () async {
      String? current = 'a';
      final repository = _Consent()..afterWrite = () => current = 'b';
      final access = AccountAccessRepository(
        accountId: 'a',
        currentAccountId: () => current,
        consentRepository: repository,
      );

      await expectLater(access.acceptCurrentDocuments(), throwsStateError);
      expect(access.canAccess, isFalse);
    },
  );
}

class _Consent implements ConsentRepository {
  ConsentRecord? record;
  bool failWrites = false;
  int writes = 0;
  void Function()? afterWrite;

  @override
  Future<void> clearConsent() async => record = null;

  @override
  Future<ConsentRecord?> getConsent() async => record;

  @override
  Future<void> recordConsent(ConsentRecord consent) async {
    writes++;
    if (failWrites) throw StateError('test failure');
    record = consent;
    afterWrite?.call();
  }
}
