import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/entities/activity.dart';
import 'package:ninho/models/repositories/activity_repository.dart';

void main() {
  test('Categorias e dificuldades têm rótulos não clínicos', () {
    expect(
      ActivityCategory.values.map((category) => category.label).toList(),
      <String>[
        'Atenção',
        'Memória',
        'Emoções',
        'Comunicação',
        'Social',
        'Autonomia',
      ],
    );
    expect(
      ActivityDifficulty.values.map((difficulty) => difficulty.label).toList(),
      <String>['Fácil', 'Confortável', 'Tranquilo', 'Prático'],
    );
  });

  test('Metadados da atividade descrevem categoria, tempo e dificuldade', () {
    final activity = demoActivities.first;

    expect(activity.metadataLabel, 'Memória · 5 min · Fácil');
    expect(
      activity.semanticsLabel,
      'Memória. Encontre os Pares. 5 min. Fácil. Abrir atividade',
    );
    expect(activity.instructions, isNotEmpty);
  });

  test('Duração da atividade é positiva', () {
    expect(
      () => Activity(
        id: 'invalida',
        title: 'Atividade',
        description: 'Descrição',
        category: ActivityCategory.attention,
        difficulty: ActivityDifficulty.calm,
        estimatedMinutes: 0,
        objective: 'Objetivo',
        instructions: const <String>[],
      ),
      throwsAssertionError,
    );
  });
}
