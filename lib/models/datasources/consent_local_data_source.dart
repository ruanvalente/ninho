import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../entities/consent_record.dart';
import 'account_storage_scope.dart';

/// Fonte local do registro de consentimento do responsável.
abstract class ConsentLocalDataSource {
  Future<ConsentRecord?> read();

  Future<void> write(ConsentRecord consent);

  Future<void> clear();
}

/// Armazena um único objeto JSON com a versão aceita e a data do aceite.
class SharedPreferencesConsentLocalDataSource
    implements ConsentLocalDataSource {
  const SharedPreferencesConsentLocalDataSource({this.scope});

  final AccountStorageScope? scope;

  static const String _consentKey = 'consent_record';

  String get _key => scope?.key(_consentKey) ?? _consentKey;

  @override
  Future<ConsentRecord?> read() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    final raw = preferences.getString(_key);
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
    if (!await preferences.setString(_key, jsonEncode(consent.toJson()))) {
      await preferences.reload();
      throw StateError('Could not persist local consent');
    }
  }

  @override
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.remove(_key)) {
      throw StateError('Could not clear local consent');
    }
  }
}
