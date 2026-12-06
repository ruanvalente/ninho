/// Documento legal publicado no aplicativo (termos de uso ou política de
/// privacidade).
///
/// Os textos são minutas em pt-BR, pendentes de revisão de produto e
/// jurídico. A versão e a data de atualização permitem registrar qual texto
/// o responsável aceitou no cadastro.
class LegalSection {
  const LegalSection({required this.heading, required this.body});

  final String heading;
  final String body;
}

class LegalDocument {
  const LegalDocument({
    required this.id,
    required this.title,
    required this.version,
    required this.updatedAt,
    required this.draftNotice,
    required this.sections,
  });

  final String id;
  final String title;
  final String version;
  final DateTime updatedAt;
  final String draftNotice;
  final List<LegalSection> sections;
}
