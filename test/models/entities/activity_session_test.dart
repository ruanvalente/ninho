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
}
