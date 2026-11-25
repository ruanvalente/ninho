import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../entities/sensory_preferences.dart';

/// Local source for the accessibility choices loaded at app startup.
abstract class SensoryPreferencesLocalDataSource {
  Future<SensoryPreferences?> read();

  Future<void> write(SensoryPreferences preferences);
}

/// Stores one JSON object with non-clinical accessibility flags (ADR-0007).
class SharedPreferencesSensoryPreferencesLocalDataSource
    implements SensoryPreferencesLocalDataSource {
  const SharedPreferencesSensoryPreferencesLocalDataSource();

  static const String _preferencesKey = 'sensory_preferences';

  @override
  Future<SensoryPreferences?> read() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final raw = sharedPreferences.getString(_preferencesKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return SensoryPreferences.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(SensoryPreferences preferences) async {
    final sharedPreferences = await SharedPreferences.getInstance();
    await sharedPreferences.setString(
      _preferencesKey,
      jsonEncode(preferences.toJson()),
    );
  }
}
