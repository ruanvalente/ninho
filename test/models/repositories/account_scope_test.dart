import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/models/datasources/account_storage_scope.dart';
import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/consent_record.dart';
import 'package:ninho/models/entities/routine.dart';
import 'package:ninho/models/legal_documents.dart';
import 'package:ninho/models/repositories/account_access_repository.dart';
import 'package:ninho/models/repositories/account_startup_repository.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/local_account_repositories.dart';
import 'package:ninho/models/repositories/scoped_account_cleanup_store.dart';
import 'package:ninho/models/repositories/startup_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'child_profile': '{"name":"Legado"}',
      'routine': '{"name":"Rotina antiga"}',
      'activity_sessions': '[]',
      'consent_record': '{"termsVersion":"legacy"}',
      'onboarding_completed': true,
      'sensory_preferences': '{"sound":false}',
    });
  });

  test(
    'contas não leem nem excluem dados de outra conta ou do legado',
    () async {
      final a = LocalAccountRepositories(const AccountStorageScope('a'));
      final b = LocalAccountRepositories(const AccountStorageScope('b'));
      await _seed(a, 'Ana');

      expect(await b.childProfile.getProfile(), isNull);
      expect((await b.routine.load()).routine, isNull);
      expect(await b.sessions.load(), isEmpty);
      expect(await b.consent.getConsent(), isNull);
      expect(await b.onboarding.isCompleted(), isFalse);

      await b.deletion.deleteChildData();
      await b.deletion.deleteAccountData();
      final reopenedA = LocalAccountRepositories(
        const AccountStorageScope('a'),
      );
      expect((await reopenedA.childProfile.getProfile())?.name, 'Ana');
      expect((await reopenedA.routine.load()).routine?.name, 'Rotina Ana');
      expect(await reopenedA.sessions.load(), hasLength(1));
      expect(
        (await reopenedA.consent.getConsent())?.termsVersion,
        termsOfUse.version,
      );
      expect(await reopenedA.onboarding.isCompleted(), isTrue);

      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      expect(prefs.getString('child_profile'), '{"name":"Legado"}');
      expect(prefs.getString('routine'), '{"name":"Rotina antiga"}');
      expect(prefs.getString('activity_sessions'), '[]');
      expect(prefs.getString('consent_record'), '{"termsVersion":"legacy"}');
      expect(prefs.getBool('onboarding_completed'), isTrue);
      expect(prefs.getString('sensory_preferences'), '{"sound":false}');
    },
  );

  test(
    'fontes de uma sessão anterior não operam após troca de conta',
    () async {
      String? current = 'a';
      final a = LocalAccountRepositories(
        AccountStorageScope('a', isCurrent: () => current == 'a'),
      );
      await _seed(a, 'Ana');
      current = 'b';

      await expectLater(a.childProfile.getProfile(), throwsStateError);
      await expectLater(a.routine.load(), throwsStateError);
      await expectLater(a.sessions.load(), throwsStateError);
      await expectLater(a.consent.getConsent(), throwsStateError);
      await expectLater(a.onboarding.isCompleted(), throwsStateError);
      await expectLater(a.deletion.deleteAccountData(), throwsStateError);
      await expectLater(
        LocalAccountRepositories(const AccountStorageScope(null)).sessions
            .load(),
        throwsStateError,
      );
    },
  );

  test(
    'retomada protege a conta atual e só limpa a conta já excluída',
    () async {
      final a = LocalAccountRepositories(const AccountStorageScope('a'));
      final b = LocalAccountRepositories(const AccountStorageScope('b'));
      await _seed(a, 'Ana');
      await _seed(b, 'Bia');
      const cleanupA = ScopedAccountCleanupStore('a');
      await cleanupA.markPending();

      final accessB = AccountAccessRepository(
        accountId: 'b',
        currentAccountId: () => 'b',
        consentRepository: b.consent,
      );
      final startup = AccountStartupRepository(
        access: accessB,
        onboarding: b.onboarding,
      );
      expect(
        await startup.getInitialDestination(),
        StartupDestination.accountCleanup,
      );
      expect(startup.mayAccessData, isFalse);
      expect(startup.mayAuthenticate, isFalse);
      await expectLater(
        const ScopedAccountCleanupStore('b').clearPending(),
        throwsStateError,
      );

      final target = startup.cleanupTarget!;
      await target.repository.deleteAccountData();
      await target.store.clearPending();
      expect(await a.childProfile.getProfile(), isNull);
      expect((await a.routine.load()).routine, isNull);
      expect(await a.sessions.load(), isEmpty);
      expect(await a.consent.getConsent(), isNull);
      expect(await a.onboarding.isCompleted(), isFalse);
      expect((await b.childProfile.getProfile())?.name, 'Bia');
      expect((await b.routine.load()).routine?.name, 'Rotina Bia');
      expect(await b.sessions.load(), hasLength(1));
      expect(await b.consent.getConsent(), isNotNull);
      expect(await b.onboarding.isCompleted(), isTrue);
      expect(await startup.getInitialDestination(), StartupDestination.home);
    },
  );
}

Future<void> _seed(LocalAccountRepositories repositories, String name) async {
  final now = DateTime.utc(2026, 12, 6);
  await repositories.childProfile.saveProfile(
    ChildProfile(id: name, name: name, createdAt: now, updatedAt: now),
  );
  await repositories.routine.save(
    Routine(
      name: 'Rotina $name',
      description: '',
      steps: const [RoutineStep(id: 'step', title: 'Etapa')],
    ),
  );
  await repositories.sessions.save(
    ActivitySession(
      activity: demoActivities.firstWhere((item) => item.id == 'pares'),
      startedAt: now,
      finishedAt: now.add(const Duration(minutes: 2)),
      completedSteps: 1,
      totalSteps: 1,
    ),
  );
  await repositories.consent.recordConsent(
    ConsentRecord(
      termsVersion: termsOfUse.version,
      privacyVersion: privacyPolicy.version,
      acceptedAt: now,
    ),
  );
  await repositories.onboarding.markCompleted();
}
