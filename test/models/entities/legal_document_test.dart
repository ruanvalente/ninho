import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/legal_documents.dart';

void main() {
  test('Termos de uso e política existem, com versão, data e aviso de minuta',
      () {
    for (final document in legalDocuments) {
      expect(document.id, isNotEmpty);
      expect(document.title, isNotEmpty);
      expect(document.version, '1.0');
      expect(document.updatedAt, DateTime.utc(2026, 12, 4));
      expect(document.draftNotice, contains('Minuta'));
      expect(document.draftNotice, contains('revisão'));
      expect(document.sections, isNotEmpty);
      for (final section in document.sections) {
        expect(section.heading, isNotEmpty);
        expect(section.body, isNotEmpty);
      }
    }
    expect(legalDocuments.map((d) => d.id).toSet().length, 2);
  });

  test('Documentos negam diagnóstico/prescrição e não coletam dado médico',
      () {
    final termsText =
        termsOfUse.sections.map((s) => s.body).join(' ').toLowerCase();
    final privacyText =
        privacyPolicy.sections.map((s) => s.body).join(' ').toLowerCase();
    expect(termsText, contains('não diagnostica'));
    expect(termsText, contains('não substitui'));
    expect(privacyText, contains('não usamos os dados para outra finalidade'));
    expect(privacyText, contains('inferir diagnósticos'));
    expect(privacyText, contains('não coletamos dados médicos'));
    expect(privacyText, isNot(contains('prometemos')));
  });

  test('findLegalDocument resolve os dois documentos e null para outro id',
      () {
    expect(findLegalDocument('terms-of-use'), termsOfUse);
    expect(findLegalDocument('privacy-policy'), privacyPolicy);
    expect(findLegalDocument('inexistente'), isNull);
  });
}
