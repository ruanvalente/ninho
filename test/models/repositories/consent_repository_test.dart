import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/models/entities/consent_record.dart';
import 'package:ninho/models/repositories/consent_repository.dart';

void main() {
  test('DefaultConsentRepository persiste, lê e limpa o consentimento',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const repository = DefaultConsentRepository();
    final acceptedAt = DateTime.utc(2026, 12, 4, 10, 30);

    expect(await repository.getConsent(), isNull);

    await repository.recordConsent(
      ConsentRecord(
        termsVersion: '1.0',
        privacyVersion: '1.0',
        acceptedAt: acceptedAt,
      ),
    );
    final restored = await repository.getConsent();

    expect(restored, isNotNull);
    expect(restored!.termsVersion, '1.0');
    expect(restored.privacyVersion, '1.0');
    expect(restored.acceptedAt, acceptedAt);

    await repository.clearConsent();
    expect(await repository.getConsent(), isNull);
  });

  test('Leitura ignora JSON inválido', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'consent_record': 'json-invalido',
    });
    const repository = DefaultConsentRepository();

    expect(await repository.getConsent(), isNull);
  });
}
