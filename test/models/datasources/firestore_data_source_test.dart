import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/models/datasources/firestore_data_source.dart';

void main() {
  test('Datasource Firestore confirma disponibilidade sem tocar em collections',
      () async {
    final dataSource = FirebaseFirestoreDataSource(probe: () async => true);

    expect(await dataSource.ensureAvailable(), isTrue);
  });

  test('Falha de inicialização é reportada sem lançar erro', () async {
    final dataSource = FirebaseFirestoreDataSource(probe: () async => false);

    expect(await dataSource.ensureAvailable(), isFalse);
  });
}
