import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'models/repositories/auth_repository.dart';
import 'models/repositories/child_profile_repository.dart';
import 'models/repositories/onboarding_repository.dart';
import 'models/repositories/sensory_preferences_repository.dart';
import 'models/repositories/startup_repository.dart';
import 'viewmodels/sensory_preferences_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sensoryPreferencesViewModel = SensoryPreferencesViewModel(
    repository: const DefaultSensoryPreferencesRepository(),
  );
  await sensoryPreferencesViewModel.load();

  runApp(NinhoApp(
    startupRepository: DefaultStartupRepository(),
    authRepository: LocalAuthRepository(),
    onboardingRepository: DefaultOnboardingRepository(),
    childProfileRepository: DefaultChildProfileRepository(),
    sensoryPreferencesViewModel: sensoryPreferencesViewModel,
  ));
}
