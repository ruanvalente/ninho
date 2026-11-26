import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/repositories/routine_draft_repository.dart';

void main() {
  test('Começa vazio e guarda atividades adicionadas sem duplicar', () async {
    final repository = InMemoryRoutineDraftRepository();

    expect(await repository.contains('pares'), isFalse);

    await repository.addActivity('pares');
    await repository.addActivity('pares');

    expect(await repository.contains('pares'), isTrue);
    expect(repository.activityIds, <String>['pares']);
  });

  test('Lista de ids é não modificável', () async {
    final repository = InMemoryRoutineDraftRepository();
    await repository.addActivity('objeto');

    expect(
      () => repository.activityIds.add('pares'),
      throwsUnsupportedError,
    );
  });
}
