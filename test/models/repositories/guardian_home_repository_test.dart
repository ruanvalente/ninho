import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/routine.dart';
import 'package:ninho/models/repositories/activity_session_repository.dart';
import 'package:ninho/models/repositories/child_profile_repository.dart';
import 'package:ninho/models/repositories/guardian_home_repository.dart';
import 'package:ninho/models/repositories/routine_repository.dart';

void main() {
  test('Tudo vazio mostra resumo nulo, sem recentes e acesso rápido com 4',
      () async {
    final repository = _makeRepository();

    final summary = await repository.getSummary();

    expect(summary.childName, isNull);
    expect(summary.childAgeLabel, isNull);
    expect(summary.childLabel, isEmpty);
    expect(summary.daySummary, isNull);
    expect(summary.recentActivities, isEmpty);
    expect(
      summary.quickAccess.map((access) => access.label),
      <String>['Histórico', 'Rotina', 'Atividades', 'Preferências'],
    );
    expect(summary.isEmpty, isFalse);
  });

  test('Só o perfil mostra nome e faixa etária no rótulo', () async {
    final repository = _makeRepository(
      childProfileRepository: _FakeChildProfileRepository(
        _profile('Luna', ChildAgeRange.sevenToNine),
      ),
    );

    final summary = await repository.getSummary();

    expect(summary.childLabel, 'Luna (7 a 9 anos)');
    expect(summary.daySummary, isNull);
  });

  test('Perfil sem faixa etária mostra só o nome', () async {
    final repository = _makeRepository(
      childProfileRepository: _FakeChildProfileRepository(_profile('Luna')),
    );

    final summary = await repository.getSummary();

    expect(summary.childLabel, 'Luna');
  });

  test('Sessões de hoje conferem contagem e minutos com o Histórico',
      () async {
    final sessions = InMemoryActivitySessionRepository();
    await sessions.save(_session(start: 10, minutes: 5));
    await sessions.save(_session(start: 11, minutes: 8));

    final summary = await _makeRepository(
      sessionRepository: sessions,
    ).getSummary();

    expect(summary.daySummary?.weekdayLabel, 'Sexta-feira');
    expect(summary.daySummary?.activityCount, 2);
    expect(summary.daySummary?.minutesLabel, '13 min');
    expect(summary.daySummary?.routine, isNull);
    expect(summary.daySummary?.routineLabel, isNull);
  });

  test('Só a rotina mostra zeros com o progresso real', () async {
    final routine = InMemoryRoutineRepository(
      now: () => DateTime(2026, 11, 27, 8),
    );
    await routine.save(
      Routine(
        name: 'Rotina da manhã',
        description: '',
        steps: <RoutineStep>[
          const RoutineStep(id: 'a', title: 'Acordar'),
          const RoutineStep(id: 'b', title: 'Escovar os dentes'),
          const RoutineStep(id: 'c', title: 'Tomar café'),
        ],
      ),
    );

    final summary = await _makeRepository(
      routineRepository: routine,
    ).getSummary();

    expect(summary.daySummary?.activityCount, 0);
    expect(summary.daySummary?.minutesLabel, '0 s');
    expect(summary.daySummary?.routine?.summaryLabel, '0 de 3 etapas concluídas');
    expect(summary.daySummary?.routineLabel, 'Rotina da manhã');
  });

  test('Recentes trazem no máximo 3, do mais recente ao mais antigo',
      () async {
    final sessions = InMemoryActivitySessionRepository();
    await sessions.save(_session(title: 'Primeira', start: 8, minutes: 5));
    await sessions.save(_session(title: 'Segunda', start: 9, minutes: 6));
    await sessions.save(_session(title: 'Terceira', start: 10, minutes: 7));
    await sessions.save(_session(title: 'Quarta', start: 11, minutes: 8));

    final summary = await _makeRepository(
      sessionRepository: sessions,
    ).getSummary();

    expect(
      summary.recentActivities.map((activity) => activity.title),
      <String>['Quarta', 'Terceira', 'Segunda'],
    );
    expect(
      summary.recentActivities.first.description,
      '6 de 10 passos · 8 min',
    );
    expect(summary.recentActivities.first.category, ActivityCategory.memory);
  });

  test('Só sessões de ontem não entram no resumo nem nos recentes',
      () async {
    final sessions = InMemoryActivitySessionRepository();
    await sessions.save(_session(day: 26, start: 10, minutes: 5));

    final summary = await _makeRepository(
      sessionRepository: sessions,
    ).getSummary();

    expect(summary.daySummary, isNull);
    expect(summary.recentActivities, isEmpty);
  });

  test('Fonte que lança faz a carga falhar em vez de inventar dados',
      () async {
    final repository = _makeRepository(
      sessionRepository: _ThrowingSessionRepository(),
    );

    await expectLater(repository.getSummary(), throwsException);
  });
}

DefaultGuardianHomeRepository _makeRepository({
  ChildProfileRepository? childProfileRepository,
  RoutineRepository? routineRepository,
  ActivitySessionRepository? sessionRepository,
}) {
  return DefaultGuardianHomeRepository(
    childProfileRepository:
        childProfileRepository ?? _FakeChildProfileRepository(null),
    routineRepository:
        routineRepository ??
        InMemoryRoutineRepository(now: () => DateTime(2026, 11, 27, 8)),
    sessionRepository: sessionRepository ?? InMemoryActivitySessionRepository(),
    now: () => DateTime(2026, 11, 27, 12),
  );
}

ChildProfile _profile(String name, [ChildAgeRange? ageRange]) {
  final now = DateTime(2026, 11, 24);
  return ChildProfile(
    id: 'child-1',
    name: name,
    ageRange: ageRange,
    createdAt: now,
    updatedAt: now,
  );
}

ActivitySession _session({
  int day = 27,
  String title = 'Encontre os Pares',
  required int start,
  required int minutes,
}) {
  return ActivitySession(
    activity: Activity(
      id: 'pares',
      title: title,
      description: '',
      category: ActivityCategory.memory,
      difficulty: ActivityDifficulty.easy,
      estimatedMinutes: 5,
      objective: '',
      instructions: const <String>[''],
    ),
    startedAt: DateTime(2026, 11, day, start),
    finishedAt: DateTime(2026, 11, day, start, minutes),
    totalSteps: 10,
    completedSteps: 6,
  );
}

class _FakeChildProfileRepository implements ChildProfileRepository {
  _FakeChildProfileRepository(this.profile);

  final ChildProfile? profile;

  @override
  Future<ChildProfile?> getProfile() async => profile;

  @override
  Future<void> saveProfile(ChildProfile profile) async =>
      throw UnimplementedError();

  @override
  Future<void> clearProfile() async => throw UnimplementedError();
}

class _ThrowingSessionRepository implements ActivitySessionRepository {
  @override
  Future<List<ActivitySession>> load() async => throw Exception('.storage');

  @override
  Future<void> save(ActivitySession session) async =>
      throw UnimplementedError();

  @override
  Future<void> clear() async => throw UnimplementedError();
}
