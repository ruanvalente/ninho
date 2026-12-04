import '../datasources/consent_local_data_source.dart';
import '../entities/consent_record.dart';

/// Contrato do registro de consentimento do responsável.
abstract class ConsentRepository {
  Future<ConsentRecord?> getConsent();

  Future<void> recordConsent(ConsentRecord consent);

  Future<void> clearConsent();
}

/// Repositório padrão apoiado na persistência local do MVP.
class DefaultConsentRepository implements ConsentRepository {
  const DefaultConsentRepository({this.dataSource});

  final ConsentLocalDataSource? dataSource;

  ConsentLocalDataSource get _source =>
      dataSource ?? const SharedPreferencesConsentLocalDataSource();

  @override
  Future<ConsentRecord?> getConsent() => _source.read();

  @override
  Future<void> recordConsent(ConsentRecord consent) => _source.write(consent);

  @override
  Future<void> clearConsent() => _source.clear();
}
