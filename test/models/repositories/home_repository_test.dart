import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/routine.dart';
import 'package:ninho/models/repositories/home_repository.dart';
import 'package:ninho/models/repositories/routine_repository.dart';

void main() {
  test('Sem rotina salva, a Home mantém o conteúdo de exemplo', () async {
    final routine = InMemoryRoutineRepository(
      now: () => DateTime(2026, 11, 27, 8),
    );
    final repository = InMemoryHomeRepository(routineRepository: routine);

    final summary = await repository.getSummary();

    expect(summary.routine?.completed, 3);
    expect(summary.routine?.total, 5);
    expect(summary.routine?.nextStep, 'Preparar mochila');
    expect(summary.suggestions, isNotEmpty);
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

    final summary = await InMemoryHomeRepository(
      routineRepository: routine,
    ).getSummary();

    expect(summary.routine?.summaryLabel, '1 de 2 etapas concluídas');
    expect(summary.routine?.percentLabel, '50%');
    expect(summary.routine?.nextStep, 'Escovar os dentes');
    expect(summary.achievement, demoHomeSummary.achievement);
  });
}
