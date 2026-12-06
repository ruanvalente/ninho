import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../entities/child_profile.dart';

/// Fonte local do perfil mínimo da criança.
abstract class ChildProfileLocalDataSource {
  Future<ChildProfile?> read();

  Future<void> write(ChildProfile profile);

  Future<void> clear();
}

/// Armazena um único objeto JSON com dados não clínicos (ADR-0006).
class SharedPreferencesChildProfileLocalDataSource
    implements ChildProfileLocalDataSource {
  const SharedPreferencesChildProfileLocalDataSource();

  static const String _profileKey = 'child_profile';

  @override
  Future<ChildProfile?> read() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_profileKey);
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
    await preferences.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  @override
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.remove(_profileKey)) {
      throw StateError('Could not clear local child profile');
    }
  }
}
