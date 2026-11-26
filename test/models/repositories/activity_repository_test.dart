import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/repositories/activity_repository.dart';

void main() {
  test('Catálogo inicial traz as cinco atividades do MVP', () async {
    final repository = const InMemoryActivityRepository();

    final activities = await repository.getActivities();

    expect(
      activities.map((activity) => activity.id).toList(),
      <String>['pares', 'objeto', 'sentimentos', 'sequencia', 'rotina-manha'],
    );
    expect(
      activities.map((activity) => activity.title).toList(),
      containsAll(<String>[
        'Encontre os Pares',
        'Encontre o Objeto',
        'Como ele está se sentindo?',
        'O que vem depois?',
        'Minha rotina da manhã',
      ]),
    );
  });

  test('Conteúdo do catálogo não faz inferência clínica nem ranking', () {
    for (final activity in demoActivities) {
      final text = <String>[
        activity.title,
        activity.description,
        activity.objective,
        ...activity.instructions,
      ].join(' ').toLowerCase();

      expect(text, isNot(contains('diagnóstico')), reason: activity.id);
      expect(text, isNot(contains('clínico')), reason: activity.id);
      expect(text, isNot(contains('melhorou')), reason: activity.id);
      expect(text, isNot(contains('nota')), reason: activity.id);
    }
  });

  test('Repositório devolve lista não modificável', () async {
    final activities = await const InMemoryActivityRepository().getActivities();

    expect(
      () => activities.add(demoActivities.first),
      throwsUnsupportedError,
    );
  });

  test('Repositório aceita catálogo customizado', () async {
    final custom = <Activity>[
      Activity(
        id: 'custom',
        title: 'Atividade personalizada',
        description: 'Descrição',
        category: ActivityCategory.social,
        difficulty: ActivityDifficulty.comfortable,
        estimatedMinutes: 3,
        objective: 'Objetivo',
        instructions: const <String>[],
      ),
    ];

    final activities =
        await InMemoryActivityRepository(activities: custom).getActivities();

    expect(activities, hasLength(1));
    expect(activities.single.id, 'custom');
  });

  test('Busca atividade pelo id e retorna nula quando não existe', () async {
    final repository = const InMemoryActivityRepository();

    expect(
      (await repository.getActivityById('pares'))?.title,
      'Encontre os Pares',
    );
    expect(await repository.getActivityById('inexistente'), isNull);
  });
}
