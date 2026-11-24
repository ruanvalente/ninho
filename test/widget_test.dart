import 'package:flutter_test/flutter_test.dart';

import 'package:ninho/app/app.dart';
import 'package:ninho/models/repositories/startup_repository.dart';

void main() {
  testWidgets('Splash exibe marca e navega para onboarding', (tester) async {
    await tester.pumpWidget(
      const NinhoApp(startupRepository: _FakeStartupRepository()),
    );

    expect(find.text('Ninho'), findsOneWidget);
    expect(
      find.text('Aprender, explorar e crescer no seu ritmo.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('Onboarding em construção.'), findsOneWidget);
  });
}

class _FakeStartupRepository implements StartupRepository {
  const _FakeStartupRepository();

  @override
  Future<StartupDestination> getInitialDestination() async {
    return StartupDestination.onboarding;
  }
}
