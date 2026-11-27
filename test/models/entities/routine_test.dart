import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/routine.dart';

void main() {
  test('Progresso conta apenas etapas existentes e aponta a próxima', () {
    final routine = Routine(
      name: 'Minha rotina',
      description: '',
      steps: <RoutineStep>[
        const RoutineStep(id: 'acordar', title: 'Acordar'),
        const RoutineStep(id: 'dentes', title: 'Escovar os dentes'),
      ],
    );

    final progress = routine.progressFor(const <String>{'acordar', 'removida'});

    expect(progress.completed, 1);
    expect(progress.total, 2);
    expect(progress.value, 0.5);
    expect(progress.percentLabel, '50%');
    expect(progress.nextStep, 'Escovar os dentes');
  });

  test('Rotina sem nome ou com etapa vazia não é válida', () {
    final unnamed = Routine(
      name: '  ',
      description: '',
      steps: const <RoutineStep>[RoutineStep(id: 'a', title: 'Acordar')],
    );
    final emptyStep = Routine(
      name: 'Manhã',
      description: '',
      steps: const <RoutineStep>[RoutineStep(id: 'a', title: '  ')],
    );

    expect(unnamed.isValid, isFalse);
    expect(emptyStep.isValid, isFalse);
  });

  test('Conclusão de outro dia é descartada ao normalizar', () {
    final progress = RoutineDayProgress(
      date: DateTime(2026, 11, 26),
      completedIds: const <String>{'acordar'},
    );

    final today = progress.forDate(DateTime(2026, 11, 27, 9));

    expect(today.completedIds, isEmpty);
    expect(today.date, DateTime(2026, 11, 27));
    expect(progress.completedIds, <String>{'acordar'});
  });

  test('JSON preserva ícone, etapas e vínculo com a atividade', () {
    final routine = Routine(
      name: 'Minha rotina',
      description: 'Manhã tranquila',
      steps: <RoutineStep>[
        RoutineStep(
          id: 'pares',
          title: 'Encontre os Pares',
          icon: RoutineStepIcon.activity,
          activityId: 'pares',
        ),
      ],
    );

    final restored = Routine.fromJson(routine.toJson());

    expect(restored.name, 'Minha rotina');
    expect(restored.description, 'Manhã tranquila');
    expect(restored.steps.single.icon, RoutineStepIcon.activity);
    expect(restored.steps.single.activityId, 'pares');
  });
}
