import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../entities/routine.dart';
import 'account_storage_scope.dart';

/// Local source for the single routine and its completion for one day.
abstract class RoutineLocalDataSource {
  Future<({Routine? routine, RoutineDayProgress? dayProgress})> read();

  Future<void> write({
    required Routine? routine,
    required RoutineDayProgress dayProgress,
  });

  /// Remove a rotina e o progresso do dia (exclusão de dados, LGPD).
  Future<void> clear();
}

/// Stores one small JSON object with non-clinical routine data (ADR-0002).
class SharedPreferencesRoutineLocalDataSource implements RoutineLocalDataSource {
  const SharedPreferencesRoutineLocalDataSource({this.scope});

  final AccountStorageScope? scope;

  static const String _routineKey = 'routine';

  String get _key => scope?.key(_routineKey) ?? _routineKey;

  @override
  Future<({Routine? routine, RoutineDayProgress? dayProgress})> read() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null || raw.isEmpty) return _empty;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return _empty;
      final rawRoutine = decoded['routine'];
      final rawProgress = decoded['dayProgress'];
      return (
        routine: rawRoutine is Map<String, dynamic>
            ? Routine.fromJson(rawRoutine)
            : null,
        dayProgress: rawProgress is Map<String, dynamic>
            ? RoutineDayProgress.fromJson(rawProgress)
            : null,
      );
    } catch (_) {
      return _empty;
    }
  }

  @override
  Future<void> write({
    required Routine? routine,
    required RoutineDayProgress dayProgress,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key,
      jsonEncode(<String, dynamic>{
        'routine': routine?.toJson(),
        'dayProgress': dayProgress.toJson(),
      }),
    );
  }

  @override
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.remove(_key)) {
      throw StateError('Could not clear local routine');
    }
  }

  static ({Routine? routine, RoutineDayProgress? dayProgress}) get _empty =>
      (routine: null, dayProgress: null);
}
