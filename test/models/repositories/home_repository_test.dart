import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/entities/routine.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/activity_session_repository.dart';
import 'package:ninho/models/repositories/home_repository.dart';
import 'package:ninho/models/repositories/routine_repository.dart';

void main() {
  test('Sem dados, a Home não inventa rotina nem conquista', () async {
    final repository = _makeRepository();

    final summary = await repository.getSummary();

    expect(summary.routine, isNull);
    expect(summary.achievement, isNull);
    expect(summary.categories, <ActivityCategory>[
      ActivityCategory.memory,
      ActivityCategory.attention,
      ActivityCategory.emotions,
      ActivityCategory.autonomy,
    ]);
    expect(summary.activities, demoActivities.take(2));
    expect(summary.isEmpty, isFalse);
  });

  test('Com rotina salva, o card reflete o progresso do repositório real',
      () async {
    final routine = InMemoryRoutineRepository(
      now: () => DateTime(2026, 11, 27, 8),
    );
    await routine.save(
      Routine(
        name: 'Manhã',
        description: '',
        steps: <RoutineStep>[
          const RoutineStep(id: 'a', title: 'Acordar'),
          const RoutineStep(id: 'b', title: 'Escovar os dentes'),
        ],
      ),
    );
    await routine.setStepCompleted('a', completed: true);

    final summary = await _makeRepository(
      routineRepository: routine,
    ).getSummary();

    expect(summary.routine?.summaryLabel, '1 de 2 etapas concluídas');
    expect(summary.routine?.percentLabel, '50%');
    expect(summary.routine?.nextStep, 'Escovar os dentes');
  });

  test('Sessões de hoje geram conquista com o total no singular', () async {
    final sessions = InMemoryActivitySessionRepository();
    await sessions.save(_session(start: 10, minutes: 5));

    final summary = await _makeRepository(
      sessionRepository: sessions,
    ).getSummary();

    expect(summary.achievement?.title, 'Você completou 1 atividade hoje!');
    expect(
      summary.achievement?.message,
      'Parabéns pelo seu tempo e dedicação{name}! Cada passo conta muito no seu próprio ritmo.',
    );
  });

  test('Sessões de hoje geram conquista com o total no plural', () async {
    final sessions = InMemoryActivitySessionRepository();
    await sessions.save(_session(start: 10, minutes: 5));
    await sessions.save(_session(start: 11, minutes: 8));

    final summary = await _makeRepository(
      sessionRepository: sessions,
    ).getSummary();

    expect(summary.achievement?.title, 'Você completou 2 atividades hoje!');
  });

  test('Só sessões de ontem não geram conquista', () async {
    final sessions = InMemoryActivitySessionRepository();
    await sessions.save(
      _session(day: 26, start: 10, minutes: 5),
    );

    final summary = await _makeRepository(
      sessionRepository: sessions,
    ).getSummary();

    expect(summary.achievement, isNull);
  });

  test('Fonte que lança faz a carga falhar em vez de inventar dados',
      () async {
    final repository = _makeRepository(
      routineRepository: _ThrowingRoutineRepository(),
    );

    await expectLater(repository.getSummary(), throwsException);
  });
}

DefaultHomeRepository _makeRepository({
  RoutineRepository? routineRepository,
  ActivitySessionRepository? sessionRepository,
  ActivityRepository? activityRepository,
}) {
  return DefaultHomeRepository(
    routineRepository:
        routineRepository ??
        InMemoryRoutineRepository(now: () => DateTime(2026, 11, 27, 8)),
    sessionRepository: sessionRepository ?? InMemoryActivitySessionRepository(),
    activityRepository: activityRepository ?? const InMemoryActivityRepository(),
    now: () => DateTime(2026, 11, 27, 12),
  );
}

ActivitySession _session({
  int day = 27,
  required int start,
  required int minutes,
}) {
  return ActivitySession(
    activity: const Activity(
      id: 'pares',
      title: 'Encontre os Pares',
      description: '',
      category: ActivityCategory.memory,
      difficulty: ActivityDifficulty.easy,
      estimatedMinutes: 5,
      objective: '',
      instructions: <String>[''],
    ),
    startedAt: DateTime(2026, 11, day, start),
    finishedAt: DateTime(2026, 11, day, start, minutes),
    totalSteps: 6,
    completedSteps: 6,
  );
}

class _ThrowingRoutineRepository implements RoutineRepository {
  @override
  Future<RoutineSnapshot> load() async => throw Exception('.storage');

  @override
  Future<void> save(Routine routine) async => throw UnimplementedError();

  @override
  Future<void> setStepCompleted(String stepId, {required bool completed}) =>
      throw UnimplementedError();

  @override
  Future<bool> contains(String activityId) async =>
      throw UnimplementedError();

  @override
  Future<void> addActivity(String activityId, {String? title}) =>
      throw UnimplementedError();
}
