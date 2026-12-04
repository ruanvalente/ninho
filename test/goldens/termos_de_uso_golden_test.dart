import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/models/legal_documents.dart';
import 'package:ninho/views/screens/legal/legal_document_screen.dart';

import 'golden_test_helper.dart';

void main() {
  testWidgets('Golden: Termos de uso', (tester) async {
    await pumpGoldenApp(
      tester,
      initialRoute: '/termos-de-uso',
      routes: <String, WidgetBuilder>{
        '/termos-de-uso': (_) => LegalDocumentScreen(document: termsOfUse),
      },
    );

    expect(find.text('Termos de uso'), findsWidgets);
    expect(
      find.text('Versão 1.0 · Atualizado em 4 de dezembro de 2026'),
      findsOneWidget,
    );
    expect(find.textContaining('Minuta'), findsOneWidget);
    expect(find.text('1. O que é o Ninho'), findsOneWidget);
    await captureGolden(tester, 'termos_de_uso.png');
    expect(tester.takeException(), isNull);
  });
}
