/// Registro do aceite dos documentos legais no cadastro.
///
/// Guarda a versão aceita de cada documento e a data do aceite, para que
/// seja possível saber com qual versão o responsável concordou.
class ConsentRecord {
  const ConsentRecord({
    required this.termsVersion,
    required this.privacyVersion,
    required this.acceptedAt,
  });

  final String termsVersion;
  final String privacyVersion;
  final DateTime acceptedAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'termsVersion': termsVersion,
        'privacyVersion': privacyVersion,
        'acceptedAt': acceptedAt.toUtc().toIso8601String(),
      };

  factory ConsentRecord.fromJson(Map<String, dynamic> json) {
    final rawAcceptedAt = json['acceptedAt'];
    final acceptedAt =
        rawAcceptedAt is String ? DateTime.tryParse(rawAcceptedAt) : null;
    if (acceptedAt == null) {
      throw const FormatException('Consentimento sem data válida.');
    }
    return ConsentRecord(
      termsVersion: _readString(json['termsVersion']),
      privacyVersion: _readString(json['privacyVersion']),
      acceptedAt: acceptedAt.toUtc(),
    );
  }

  static String _readString(Object? value) => value is String ? value : '';
}
