import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/activity_session.dart';
import 'package:ninho/models/repositories/activity_repository.dart';

void main() {
  test('Sessão em andamento usa o instante atual como referência', () {
    final startedAt = DateTime.utc(2026, 1, 1, 10);
    final session = ActivitySession(
      activity: demoActivities.first,
      startedAt: startedAt,
      totalSteps: 3,
      completedSteps: 1,
    );

    expect(session.isFinished, isFalse);
    expect(session.finishedAt, isNull);
    expect(session.elapsed, Duration.zero);
  });

  test('Sessão concluída registra tempo decorrido em UTC', () {
    final startedAt = DateTime.utc(2026, 1, 1, 10);
    final finishedAt = startedAt.add(const Duration(seconds: 2));
    final session = ActivitySession(
      activity: demoActivities.first,
      startedAt: startedAt,
      finishedAt: finishedAt,
      totalSteps: 3,
      completedSteps: 3,
    );

    expect(session.isFinished, isTrue);
    expect(session.finishedAt, finishedAt);
    expect(session.elapsed, const Duration(seconds: 2));
  });

  test('Sessão rejeita etapas fora do intervalo da atividade', () {
    expect(
      () => ActivitySession(
        activity: demoActivities.first,
        startedAt: DateTime.utc(2026, 1, 1, 10),
        totalSteps: 0,
        completedSteps: 0,
      ),
      throwsA(isA<AssertionError>()),
    );
    expect(
      () => ActivitySession(
        activity: demoActivities.first,
        startedAt: DateTime.utc(2026, 1, 1, 10),
        totalSteps: 2,
        completedSteps: 3,
      ),
      throwsA(isA<AssertionError>()),
    );
  });

  test('Tentativas e acertos do jogo fazem round-trip no JSON', () {
    final session = ActivitySession(
      activity: demoActivities.first,
      startedAt: DateTime.utc(2026, 1, 1, 10),
      finishedAt: DateTime.utc(2026, 1, 1, 10, 1),
      totalSteps: 6,
      completedSteps: 6,
      attempts: 9,
      correctAnswers: 6,
      totalQuestions: 6,
    );

    final restored = ActivitySession.fromJson(session.toJson());

    expect(restored.attempts, 9);
    expect(restored.correctAnswers, 6);
    expect(restored.totalQuestions, 6);
  });

  test('Sessão sem jogo omite tentativas e acertos do JSON', () {
    final session = ActivitySession(
      activity: demoActivities.first,
      startedAt: DateTime.utc(2026, 1, 1, 10),
      totalSteps: 3,
      completedSteps: 3,
    );

    final json = session.toJson();

    expect(json.containsKey('attempts'), isFalse);
    expect(json.containsKey('correctAnswers'), isFalse);
    expect(json.containsKey('totalQuestions'), isFalse);
  });

  test('JSON antigo sem os campos do jogo lê como nulo sem lançar', () {
    final restored = ActivitySession.fromJson(_sessionJson());

    expect(restored.attempts, isNull);
    expect(restored.correctAnswers, isNull);
    expect(restored.totalQuestions, isNull);
  });

  test('Tipo inválido nos campos do jogo lê como nulo sem lançar', () {
    final json = _sessionJson()
      ..['attempts'] = 'nove'
      ..['correctAnswers'] = 6.5
      ..['totalQuestions'] = true;

    final restored = ActivitySession.fromJson(json);

    expect(restored.attempts, isNull);
    expect(restored.correctAnswers, isNull);
    expect(restored.totalQuestions, isNull);
  });

  test('Sessão rejeita contagens de jogo fora do intervalo', () {
    expect(
      () => ActivitySession(
        activity: demoActivities.first,
        startedAt: DateTime.utc(2026, 1, 1, 10),
        totalSteps: 6,
        completedSteps: 6,
        attempts: -1,
        correctAnswers: 6,
        totalQuestions: 6,
      ),
      throwsA(isA<AssertionError>()),
    );
    expect(
      () => ActivitySession(
        activity: demoActivities.first,
        startedAt: DateTime.utc(2026, 1, 1, 10),
        totalSteps: 6,
        completedSteps: 6,
        attempts: 9,
        correctAnswers: 7,
        totalQuestions: 6,
      ),
      throwsA(isA<AssertionError>()),
    );
  });
}

Map<String, dynamic> _sessionJson() => <String, dynamic>{
      'activityId': 'pares',
      'activityTitle': 'Encontre os Pares',
      'category': 'Memória',
      'startedAt': '2026-01-01T10:00:00.000Z',
      'finishedAt': '2026-01-01T10:01:00.000Z',
      'totalSteps': 6,
      'completedSteps': 6,
    };
