import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../entities/activity_session.dart';
import 'account_storage_scope.dart';

/// Local source for the finished activity sessions, stored as one JSON list
/// (ADR-0014, same pattern as the routine in ADR-0011).
abstract class ActivitySessionLocalDataSource {
  Future<List<ActivitySession>> read();

  Future<void> write(List<ActivitySession> sessions);
}

/// Stores the sessions as a single JSON list under the `'activity_sessions'`
/// key. Invalid JSON reads as an empty list and a malformed record is
/// discarded without breaking the others.
class SharedPreferencesActivitySessionLocalDataSource
    implements ActivitySessionLocalDataSource {
  const SharedPreferencesActivitySessionLocalDataSource({this.scope});

  final AccountStorageScope? scope;

  static const String sessionsKey = 'activity_sessions';

  String get _key => scope?.key(sessionsKey) ?? sessionsKey;

  @override
  Future<List<ActivitySession>> read() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null || raw.isEmpty) return <ActivitySession>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <ActivitySession>[];
      final sessions = <ActivitySession>[];
      for (final item in decoded) {
        if (item is! Map<String, dynamic>) continue;
        try {
          sessions.add(ActivitySession.fromJson(item));
        } catch (_) {
          // Malformed record: skip it, keep the rest.
        }
      }
      return sessions;
    } catch (_) {
      return <ActivitySession>[];
    }
  }

  @override
  Future<void> write(List<ActivitySession> sessions) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _key,
      jsonEncode(sessions.map((session) => session.toJson()).toList()),
    );
    if (!saved) throw StateError('Could not persist activity sessions');
  }
}
