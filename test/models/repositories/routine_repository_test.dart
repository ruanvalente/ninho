import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/models/entities/routine.dart';
import 'package:ninho/models/repositories/routine_repository.dart';

final Routine _demoRoutine = Routine(
  name: 'Manhã tranquila',
  description: 'No seu ritmo',
  steps: <RoutineStep>[
    RoutineStep(id: 'acordar', title: 'Acordar'),
    RoutineStep(id: 'dentes', title: 'Escovar os dentes'),
    RoutineStep(id: 'mochila', title: 'Preparar mochila'),
  ],
);

void main() {
  test('Salva, conclui e relê a rotina no mesmo dia', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final repository = DefaultRoutineRepository(
      now: () => DateTime(2026, 11, 27, 8),
    );

    expect((await repository.load()).routine, isNull);

    await repository.save(_demoRoutine);
    await repository.setStepCompleted('acordar', completed: true);

    final reloaded = DefaultRoutineRepository(
      now: () => DateTime(2026, 11, 27, 18),
    );
    final snapshot = await reloaded.load();

    expect(snapshot.routine?.name, 'Manhã tranquila');
    expect(snapshot.progress.completed, 1);
    expect(snapshot.progress.total, 3);
    expect(snapshot.progress.nextStep, 'Escovar os dentes');
  });

  test('Progresso zera no dia seguinte, mas a rotina permanece', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final firstDay = DefaultRoutineRepository(
      now: () => DateTime(2026, 11, 27, 8),
    );
    await firstDay.save(_demoRoutine);
    await firstDay.setStepCompleted('acordar', completed: true);

    final nextDay = DefaultRoutineRepository(
      now: () => DateTime(2026, 11, 28, 7),
    );
    final snapshot = await nextDay.load();

    expect(snapshot.routine?.steps.length, 3);
    expect(snapshot.dayProgress.completedIds, isEmpty);
    expect(snapshot.progress.completed, 0);
  });

  test('Editar a rotina remove conclusões de etapas que saíram', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final repository = DefaultRoutineRepository(
      now: () => DateTime(2026, 11, 27, 8),
    );
    await repository.save(_demoRoutine);
    await repository.setStepCompleted('dentes', completed: true);

    await repository.save(
      Routine(
        name: 'Manhã tranquila',
        description: '',
        steps: _demoRoutine.steps
            .where((step) => step.id != 'dentes')
            .toList(),
      ),
    );

    final progress = (await repository.load()).progress;
    expect(progress.total, 2);
    expect(progress.completed, 0);
  });

  test('Adicionar atividade cria rotina quando não há nenhuma e evita duplicata',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final repository = DefaultRoutineRepository(
      now: () => DateTime(2026, 11, 27, 8),
    );

    await repository.addActivity('pares', title: 'Encontre os Pares');
    await repository.addActivity('pares', title: 'Encontre os Pares');

    final snapshot = await repository.load();
    expect(await repository.contains('pares'), isTrue);
    expect(snapshot.routine?.name, 'Minha rotina');
    expect(snapshot.routine?.steps.single.activityId, 'pares');
    expect(snapshot.routine?.steps.single.icon, RoutineStepIcon.activity);
    expect(snapshot.routine?.steps.length, 1);
  });

  test('Leitura ignora JSON corrompido e id desconhecido não altera progresso',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'routine': 'json-invalido',
    });
    final repository = DefaultRoutineRepository(
      now: () => DateTime(2026, 11, 27, 8),
    );
    expect((await repository.load()).routine, isNull);

    await repository.save(_demoRoutine);
    await repository.setStepCompleted('inexistente', completed: true);

    expect((await repository.load()).dayProgress.completedIds, isEmpty);
    expect(jsonDecode((await SharedPreferences.getInstance()).getString('routine')!)['routine']['name'],
        'Manhã tranquila');
  });

  test('Repositório em memória mantém o mesmo contrato sem persistência',
      () async {
    final repository = InMemoryRoutineRepository(
      now: () => DateTime(2026, 11, 27, 8),
    );
    await repository.addActivity('objeto');

    expect(repository.activityIds, <String>['objeto']);
    expect((await repository.load()).progress.total, 1);

    final other = InMemoryRoutineRepository(
      now: () => DateTime(2026, 11, 27, 8),
    );
    expect((await other.load()).routine, isNull);
  });
}
