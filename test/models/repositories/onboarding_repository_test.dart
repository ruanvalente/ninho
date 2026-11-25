import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ninho/models/repositories/onboarding_repository.dart';

void main() {
  test('DefaultOnboardingRepository persiste a conclusão localmente', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const repository = DefaultOnboardingRepository();

    expect(await repository.isCompleted(), isFalse);

    await repository.markCompleted();

    expect(await repository.isCompleted(), isTrue);
  });

  test('DefaultOnboardingRepository lê uma conclusão já registrada', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'onboarding_completed': true,
    });
    const repository = DefaultOnboardingRepository();

    expect(await repository.isCompleted(), isTrue);
  });
}
