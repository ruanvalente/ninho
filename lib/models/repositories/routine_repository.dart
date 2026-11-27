import '../datasources/routine_local_data_source.dart';
import '../entities/routine.dart';

/// Source of truth for the single routine and today's completion.
///
/// The detail screen only needs the two write methods; the routine screens and
/// the Home read the full snapshot. Every caller depends on this contract, not
/// on SharedPreferences (ADR-0002).
abstract class RoutineRepository {
  Future<RoutineSnapshot> load();

  Future<void> save(Routine routine);

  Future<void> setStepCompleted(String stepId, {required bool completed});

  Future<bool> contains(String activityId);

  /// Adds an activity from the catalog as a step. Creates a simple routine
  /// when none exists yet, so the CTA never leads to a dead end.
  Future<void> addActivity(String activityId, {String? title});
}

/// Default repository backed by the local persistence of the MVP.
class DefaultRoutineRepository implements RoutineRepository {
  const DefaultRoutineRepository({
    this.dataSource,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final RoutineLocalDataSource? dataSource;
  final DateTime Function() _now;

  RoutineLocalDataSource get _source =>
      dataSource ?? const SharedPreferencesRoutineLocalDataSource();

  DateTime get _today {
    final now = _now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  Future<RoutineSnapshot> load() async {
    final stored = await _source.read();
    return RoutineSnapshot(
      routine: stored.routine,
      dayProgress: (stored.dayProgress ?? RoutineDayProgress(date: _today))
          .forDate(_today),
    );
  }

  @override
  Future<void> save(Routine routine) async {
    final snapshot = await load();
    final existingIds = routine.steps.map((step) => step.id).toSet();
    final completedIds =
        snapshot.dayProgress.completedIds.intersection(existingIds);
    await _source.write(
      routine: routine,
      dayProgress: snapshot.dayProgress.copyWith(completedIds: completedIds),
    );
  }

  @override
  Future<void> setStepCompleted(String stepId, {required bool completed}) async {
    final snapshot = await load();
    final routine = snapshot.routine;
    if (routine == null ||
        !routine.steps.any((step) => step.id == stepId)) {
      return;
    }

    final completedIds = <String>{...snapshot.dayProgress.completedIds};
    if (completed) {
      completedIds.add(stepId);
    } else {
      completedIds.remove(stepId);
    }
    await _source.write(
      routine: routine,
      dayProgress: snapshot.dayProgress.copyWith(completedIds: completedIds),
    );
  }

  @override
  Future<bool> contains(String activityId) async {
    final snapshot = await load();
    return snapshot.routine?.steps.any((step) => step.id == activityId) ?? false;
  }

  @override
  Future<void> addActivity(String activityId, {String? title}) async {
    final snapshot = await load();
    final routine = snapshot.routine;
    if (routine != null &&
        routine.steps.any((step) => step.id == activityId)) {
      return;
    }

    final step = RoutineStep(
      id: activityId,
      title: (title != null && title.trim().isNotEmpty)
          ? title.trim()
          : 'Atividade',
      icon: RoutineStepIcon.activity,
      activityId: activityId,
    );
    await save(
      routine == null
          ? Routine(name: 'Minha rotina', description: '', steps: <RoutineStep>[step])
          : Routine(
              name: routine.name,
              description: routine.description,
              steps: <RoutineStep>[...routine.steps, step],
            ),
    );
  }
}

/// In-memory implementation used as a test double; it has no persistence.
class InMemoryRoutineRepository implements RoutineRepository {
  InMemoryRoutineRepository({DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  Routine? _routine;
  RoutineDayProgress? _dayProgress;

  DateTime get _today {
    final now = _now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Ids currently in the routine, exposed for integration-test assertions.
  List<String> get activityIds => _routine?.steps.map((step) => step.id).toList() ??
      <String>[];

  Future<RoutineSnapshot> _snapshot() async => RoutineSnapshot(
        routine: _routine,
        dayProgress: (_dayProgress ?? RoutineDayProgress(date: _today))
            .forDate(_today),
      );

  @override
  Future<RoutineSnapshot> load() => _snapshot();

  @override
  Future<void> save(Routine routine) async {
    final snapshot = await _snapshot();
    final existingIds = routine.steps.map((step) => step.id).toSet();
    _routine = routine;
    _dayProgress = snapshot.dayProgress
        .copyWith(completedIds: snapshot.dayProgress.completedIds.intersection(existingIds));
  }

  @override
  Future<void> setStepCompleted(String stepId, {required bool completed}) async {
    final snapshot = await _snapshot();
    final routine = snapshot.routine;
    if (routine == null || !routine.steps.any((step) => step.id == stepId)) {
      return;
    }
    final completedIds = <String>{...snapshot.dayProgress.completedIds};
    if (completed) {
      completedIds.add(stepId);
    } else {
      completedIds.remove(stepId);
    }
    _dayProgress = snapshot.dayProgress.copyWith(completedIds: completedIds);
  }

  @override
  Future<bool> contains(String activityId) async {
    final snapshot = await _snapshot();
    return snapshot.routine?.steps.any((step) => step.id == activityId) ?? false;
  }

  @override
  Future<void> addActivity(String activityId, {String? title}) async {
    final snapshot = await _snapshot();
    final routine = snapshot.routine;
    if (routine != null && routine.steps.any((step) => step.id == activityId)) {
      return;
    }
    final step = RoutineStep(
      id: activityId,
      title: (title != null && title.trim().isNotEmpty)
          ? title.trim()
          : 'Atividade',
      icon: RoutineStepIcon.activity,
      activityId: activityId,
    );
    await save(
      routine == null
          ? Routine(name: 'Minha rotina', description: '', steps: <RoutineStep>[step])
          : Routine(
              name: routine.name,
              description: routine.description,
              steps: <RoutineStep>[...routine.steps, step],
            ),
    );
  }
}
