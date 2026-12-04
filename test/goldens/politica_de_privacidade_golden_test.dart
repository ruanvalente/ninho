import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/models/legal_documents.dart';
import 'package:ninho/views/screens/legal/legal_document_screen.dart';

import 'golden_test_helper.dart';

void main() {
  testWidgets('Golden: Política de privacidade', (tester) async {
    await pumpGoldenApp(
      tester,
      initialRoute: '/politica-de-privacidade',
      routes: <String, WidgetBuilder>{
        '/politica-de-privacidade': (_) =>
            LegalDocumentScreen(document: privacyPolicy),
      },
    );

    expect(find.text('Política de privacidade'), findsWidgets);
    expect(
      find.text('Versão 1.0 · Atualizado em 4 de dezembro de 2026'),
      findsOneWidget,
    );
    expect(find.textContaining('Minuta'), findsOneWidget);
    expect(find.text('1. Quais dados coletamos'), findsOneWidget);
    await captureGolden(tester, 'politica_de_privacidade.png');
    expect(tester.takeException(), isNull);
  });
}
