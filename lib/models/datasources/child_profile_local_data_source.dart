import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../entities/child_profile.dart';
import 'account_storage_scope.dart';

/// Fonte local do perfil mínimo da criança.
abstract class ChildProfileLocalDataSource {
  Future<ChildProfile?> read();

  Future<void> write(ChildProfile profile);

  Future<void> clear();
}

/// Armazena um único objeto JSON com dados não clínicos (ADR-0006).
class SharedPreferencesChildProfileLocalDataSource
    implements ChildProfileLocalDataSource {
  const SharedPreferencesChildProfileLocalDataSource({this.scope});

  final AccountStorageScope? scope;

  static const String _profileKey = 'child_profile';

  String get _key => scope?.key(_profileKey) ?? _profileKey;

  @override
  Future<ChildProfile?> read() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return ChildProfile.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(ChildProfile profile) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, jsonEncode(profile.toJson()));
  }

  @override
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.remove(_key)) {
      throw StateError('Could not clear local child profile');
    }
  }
}
