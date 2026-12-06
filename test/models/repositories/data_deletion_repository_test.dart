import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/entities/child_profile.dart';
import 'package:ninho/models/entities/consent_record.dart';
import 'package:ninho/models/repositories/activity_repository.dart';
import 'package:ninho/models/repositories/activity_session_repository.dart';
import 'package:ninho/models/repositories/data_deletion_repository.dart';

String _sessionsJson() {
  final activity = demoActivities.firstWhere((item) => item.id == 'pares');
  final sessions = <ActivitySession>[
    ActivitySession(
      activity: activity,
      startedAt: DateTime.utc(2026, 11, 27, 10),
      finishedAt: DateTime.utc(2026, 11, 27, 10, 5),
      totalSteps: 3,
      completedSteps: 3,
    ),
    ActivitySession(
      activity: activity,
      startedAt: DateTime.utc(2026, 11, 25, 10),
      finishedAt: DateTime.utc(2026, 11, 25, 10, 5),
      totalSteps: 3,
      completedSteps: 3,
    ),
  ];
  return jsonEncode(sessions.map((session) => session.toJson()).toList());
}

void main() {
  test('deleteChildData remove perfil e rotina, e preserva o resto', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'child_profile': jsonEncode(
        ChildProfile(
          id: 'perfil-1',
          name: 'Luna',
          createdAt: DateTime.utc(2026, 11, 25),
          updatedAt: DateTime.utc(2026, 11, 25),
        ).toJson(),
      ),
      'routine': jsonEncode(<String, dynamic>{
        'routine': null,
        'dayProgress': <String, dynamic>{
          'date': '2026-12-04T00:00:00.000Z',
          'completedIds': <String>[],
        },
      }),
      'consent_record': jsonEncode(
        ConsentRecord(
          termsVersion: '1.0',
          privacyVersion: '1.0',
          acceptedAt: DateTime.utc(2026, 12, 4),
        ).toJson(),
      ),
      'onboarding_completed': true,
      'sensory_preferences': '{"sounds":true}',
      'activity_sessions': _sessionsJson(),
    });
    const repository = DefaultDataDeletionRepository();
    final preferences = await SharedPreferences.getInstance();

    await repository.deleteChildData();

    expect(preferences.getString('child_profile'), isNull);
    expect(preferences.getString('routine'), isNull);
    expect(await const DefaultActivitySessionRepository().load(), isEmpty);
    expect(preferences.getString('consent_record'), isNotNull);
    expect(preferences.getBool('onboarding_completed'), isTrue);
    expect(preferences.getString('sensory_preferences'), isNotNull);
  });

  test('deleteAccountData remove dados da criança, consentimento e onboarding',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'child_profile': jsonEncode(
        ChildProfile(
          id: 'perfil-1',
          name: 'Luna',
          createdAt: DateTime.utc(2026, 11, 25),
          updatedAt: DateTime.utc(2026, 11, 25),
        ).toJson(),
      ),
      'routine': jsonEncode(<String, dynamic>{
        'routine': null,
        'dayProgress': <String, dynamic>{
          'date': '2026-12-04T00:00:00.000Z',
          'completedIds': <String>[],
        },
      }),
      'consent_record': jsonEncode(
        ConsentRecord(
          termsVersion: '1.0',
          privacyVersion: '1.0',
          acceptedAt: DateTime.utc(2026, 12, 4),
        ).toJson(),
      ),
      'onboarding_completed': true,
      'sensory_preferences': '{"sounds":true}',
      'activity_sessions': _sessionsJson(),
    });
    const repository = DefaultDataDeletionRepository();
    final preferences = await SharedPreferences.getInstance();

    await repository.deleteAccountData();

    expect(preferences.getString('child_profile'), isNull);
    expect(preferences.getString('routine'), isNull);
    expect(await const DefaultActivitySessionRepository().load(), isEmpty);
    expect(preferences.getString('consent_record'), isNull);
    expect(preferences.getBool('onboarding_completed'), isNull);
    // Ajustes de acessibilidade do aparelho são preservados.
    expect(preferences.getString('sensory_preferences'), isNotNull);
  });

  test('deleteChildData sem sessões armazenadas não lança erro', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'child_profile': jsonEncode(
        ChildProfile(
          id: 'perfil-1',
          name: 'Luna',
          createdAt: DateTime.utc(2026, 11, 25),
          updatedAt: DateTime.utc(2026, 11, 25),
        ).toJson(),
      ),
    });
    const repository = DefaultDataDeletionRepository();

    await repository.deleteChildData();
    await repository.deleteChildData();
  });

  test('deleteChildData apaga sessões do repositório injetado', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final sessions = InMemoryActivitySessionRepository();
    final activity = demoActivities.firstWhere((item) => item.id == 'pares');
    await sessions.save(
      ActivitySession(
        activity: activity,
        startedAt: DateTime.utc(2026, 11, 27, 10),
        finishedAt: DateTime.utc(2026, 11, 27, 10, 5),
        totalSteps: 3,
        completedSteps: 3,
      ),
    );
    final repository = DefaultDataDeletionRepository(
      activitySessionRepository: sessions,
    );

    await repository.deleteChildData();

    expect(await sessions.load(), isEmpty);
  });
}
