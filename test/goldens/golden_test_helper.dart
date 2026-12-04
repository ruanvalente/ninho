import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ninho/app/theme/app_theme.dart';

/// Configuração compartilhada dos golden tests do Ninho.
///
/// Convenção (ver README, seção "Golden tests"):
/// - superfície fixa de 360x640 com `devicePixelRatio` 1, tema claro
///   ([AppTheme.light]);
/// - cada golden vive em `test/goldens/goldens/<tela>_<estado>.png` e é
///   referenciado aqui apenas pelo nome do arquivo;
/// - dados sempre fictícios de teste (nunca dados reais de crianças).
///
/// Os goldens são gerados e validados em Linux/CI. Diferenças de fonte e de
/// render entre plataformas tornam o mesmo golden instável em macOS/Windows,
/// por isso nunca aceite um diff de golden sem olhar a imagem.

/// Tamanho de superfície padrão de todos os goldens.
const Size goldenSurfaceSize = Size(360, 640);

/// Prepara a superfície do teste com o tamanho e a densidade padrão dos
/// goldens. Restaura a superfície ao final do teste.
void setGoldenSurface(WidgetTester tester) {
  tester.view.physicalSize = goldenSurfaceSize;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Sobe um [MaterialApp] com o tema claro do Ninho na superfície padrão dos
/// goldens e aguarda a estabilização dos frames, salvo quando [settle] é
/// falso (telas com animação contínua, como a Splash, usam `pump` com
/// duração fixa em vez de `pumpAndSettle`).
Future<void> pumpGoldenApp(
  WidgetTester tester, {
  required Map<String, WidgetBuilder> routes,
  required String initialRoute,
  bool settle = true,
}) async {
  setGoldenSurface(tester);
  await tester.pumpWidget(
    MaterialApp(
      // Sem o banner "DEBUG" do modo de teste: o golden fotografa a tela,
      // não o harness.
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      initialRoute: initialRoute,
      routes: routes,
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

/// Captura o golden do app inteiro com o nome de arquivo informado, dentro
/// de `test/goldens/goldens/`.
Future<void> captureGolden(WidgetTester tester, String fileName) async {
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$fileName'),
  );
}
