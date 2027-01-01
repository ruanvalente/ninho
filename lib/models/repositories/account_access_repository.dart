import '../entities/consent_record.dart';
import '../legal_documents.dart';
import 'consent_repository.dart';

class AccountAccessRepository {
  AccountAccessRepository({
    required this.accountId,
    required this.currentAccountId,
    required this.consentRepository,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final String? accountId;
  final String? Function() currentAccountId;
  final ConsentRepository consentRepository;
  final DateTime Function() _now;
  bool _accepted = false;

  bool get isCurrent => accountId != null && currentAccountId() == accountId;
  bool get canAccess => isCurrent && _accepted;

  Future<bool> checkConsent() async {
    _accepted = false;
    if (!isCurrent) return false;
    final consent = await consentRepository.getConsent();
    _accepted =
        isCurrent &&
        consent?.termsVersion == termsOfUse.version &&
        consent?.privacyVersion == privacyPolicy.version;
    return canAccess;
  }

  Future<void> acceptCurrentDocuments() async {
    if (!isCurrent) throw StateError('Account changed');
    _accepted = false;
    await consentRepository.recordConsent(
      ConsentRecord(
        termsVersion: termsOfUse.version,
        privacyVersion: privacyPolicy.version,
        acceptedAt: _now(),
      ),
    );
    if (!isCurrent) throw StateError('Account changed');
    _accepted = true;
  }
}
