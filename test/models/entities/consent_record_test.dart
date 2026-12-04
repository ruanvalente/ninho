import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/consent_record.dart';

void main() {
  test('toJson/fromJson preservam versões e data em UTC', () {
    final acceptedAt = DateTime.utc(2026, 12, 4, 10, 30);
    final record = ConsentRecord(
      termsVersion: '1.0',
      privacyVersion: '1.0',
      acceptedAt: acceptedAt,
    );

    final restored = ConsentRecord.fromJson(record.toJson());

    expect(restored.termsVersion, '1.0');
    expect(restored.privacyVersion, '1.0');
    expect(restored.acceptedAt, acceptedAt);
    expect(restored.acceptedAt.isUtc, isTrue);
  });

  test('fromJson rejeita registro sem data válida', () {
    expect(
      () => ConsentRecord.fromJson(<String, dynamic>{
        'termsVersion': '1.0',
        'privacyVersion': '1.0',
        'acceptedAt': 'data-invalida',
      }),
      throwsFormatException,
    );
    expect(
      () => ConsentRecord.fromJson(<String, dynamic>{
        'termsVersion': '1.0',
        'privacyVersion': '1.0',
      }),
      throwsFormatException,
    );
  });

  test('fromJson tolera versões ausentes como vazias', () {
    final restored = ConsentRecord.fromJson(<String, dynamic>{
      'acceptedAt': '2026-12-04T10:30:00.000Z',
    });

    expect(restored.termsVersion, isEmpty);
    expect(restored.privacyVersion, isEmpty);
  });
}
