import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/models/datasources/activity_session_local_data_source.dart';
import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/activity_session_repository.dart';

ActivitySession _session({
  String activityId = 'pares',
  DateTime? startedAt,
  DateTime? finishedAt,
  int totalSteps = 3,
  int completedSteps = 3,
}) {
  final activity = demoActivities.firstWhere(
    (item) => item.id == activityId,
  );
  final end = finishedAt ?? DateTime(2026, 11, 27, 10);
  return ActivitySession(
    activity: activity,
    startedAt: startedAt ?? end.subtract(const Duration(minutes: 5)),
    finishedAt: end,
    totalSteps: totalSteps,
    completedSteps: completedSteps,
  );
}

void main() {
  test('Salvar e reler em nova instância sobrevive ao reinício', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final repository = const DefaultActivitySessionRepository();
    final session = _session();

    await repository.save(session);

    final reloaded = const DefaultActivitySessionRepository();
    final sessions = await reloaded.load();

    expect(sessions.length, 1);
    expect(sessions.single.activity.id, 'pares');
    expect(sessions.single.activity.title, 'Encontre os Pares');
    expect(sessions.single.activity.category, ActivityCategory.memory);
    expect(sessions.single.totalSteps, 3);
    expect(sessions.single.completedSteps, 3);
    expect(sessions.single.elapsed, const Duration(minutes: 5));
  });

  test('Leitura retorna as mais recentes primeiro', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final repository = const DefaultActivitySessionRepository();

    await repository.save(
      _session(finishedAt: DateTime(2026, 11, 25, 10)),
    );
    await repository.save(
      _session(finishedAt: DateTime(2026, 11, 27, 10), activityId: 'objeto'),
    );
    await repository.save(
      _session(finishedAt: DateTime(2026, 11, 26, 10)),
    );

    final sessions = await repository.load();

    expect(
      sessions.map((session) => session.finishedAt?.day).toList(),
      <int>[27, 26, 25],
    );
  });

  test('Leitura ignora JSON inválido', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'activity_sessions': 'json-invalido',
    });
    const repository = DefaultActivitySessionRepository();

    expect(await repository.load(), isEmpty);
  });

  test('Registro malformado é descartado sem quebrar os demais', () async {
    final valid = _session().toJson();
    SharedPreferences.setMockInitialValues(<String, Object>{
      'activity_sessions': jsonEncode(<Object?>[
        valid,
        <String, dynamic>{'activityId': 'pares'},
        <String, dynamic>{
          'activityId': 'pares',
          'activityTitle': 'Encontre os Pares',
          'category': 'Categoria desconhecida',
          'startedAt': '2026-11-27T09:55:00.000',
          'finishedAt': '2026-11-27T10:00:00.000',
          'totalSteps': 3,
          'completedSteps': 3,
        },
        'não é um mapa',
      ]),
    });
    const repository = DefaultActivitySessionRepository();

    final sessions = await repository.load();

    expect(sessions.length, 1);
    expect(sessions.single.activity.id, 'pares');
  });

  test('Teto de 100 sessões descarta as mais antigas', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const repository = DefaultActivitySessionRepository();
    final base = DateTime(2026, 11, 1, 10);

    for (var index = 0; index < 101; index++) {
      await repository.save(
        _session(finishedAt: base.add(Duration(minutes: index))),
      );
    }

    final sessions = await repository.load();

    expect(sessions.length, DefaultActivitySessionRepository.maxSessions);
    expect(sessions.first.finishedAt, base.add(const Duration(minutes: 100)));
    expect(sessions.last.finishedAt, base.add(const Duration(minutes: 1)));
  });

  test('clear remove todas as sessões', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const repository = DefaultActivitySessionRepository();
    await repository.save(_session());

    await repository.clear();

    expect(await repository.load(), isEmpty);
    expect(
      (await SharedPreferences.getInstance())
          .getString(
            SharedPreferencesActivitySessionLocalDataSource.sessionsKey,
          ),
      '[]',
    );
  });

  test('Repositório em memória mantém o mesmo contrato sem persistência',
      () async {
    final repository = InMemoryActivitySessionRepository();
    await repository.save(_session());

    expect(repository.sessions.length, 1);
    expect((await repository.load()).single.activity.id, 'pares');

    final other = InMemoryActivitySessionRepository();
    expect(await other.load(), isEmpty);

    await repository.clear();
    expect(await repository.load(), isEmpty);
  });
}
