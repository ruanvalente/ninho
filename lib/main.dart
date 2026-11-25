import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'models/repositories/auth_repository.dart';
import 'models/repositories/child_profile_repository.dart';
import 'models/repositories/onboarding_repository.dart';
import 'models/repositories/startup_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(NinhoApp(
    startupRepository: DefaultStartupRepository(),
    authRepository: LocalAuthRepository(),
    onboardingRepository: DefaultOnboardingRepository(),
    childProfileRepository: DefaultChildProfileRepository(),
  ));
}
