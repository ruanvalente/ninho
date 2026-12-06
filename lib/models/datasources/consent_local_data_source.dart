import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../entities/consent_record.dart';

/// Fonte local do registro de consentimento do responsável.
abstract class ConsentLocalDataSource {
  Future<ConsentRecord?> read();

  Future<void> write(ConsentRecord consent);

  Future<void> clear();
}

/// Armazena um único objeto JSON com a versão aceita e a data do aceite.
class SharedPreferencesConsentLocalDataSource
    implements ConsentLocalDataSource {
  const SharedPreferencesConsentLocalDataSource();

  static const String _consentKey = 'consent_record';

  @override
  Future<ConsentRecord?> read() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_consentKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return ConsentRecord.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(ConsentRecord consent) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_consentKey, jsonEncode(consent.toJson()));
  }

  @override
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.remove(_consentKey)) {
      throw StateError('Could not clear local consent');
    }
  }
}
