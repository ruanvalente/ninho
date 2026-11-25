import 'package:material_ui/material_ui.dart';

import '../models/repositories/auth_repository.dart';
import '../models/repositories/child_profile_repository.dart';
import '../models/repositories/onboarding_repository.dart';
import '../models/repositories/startup_repository.dart';
import '../viewmodels/child_profile_setup_view_model.dart';
import '../viewmodels/login_view_model.dart';
import '../viewmodels/onboarding_view_model.dart';
import '../viewmodels/profile_selection_view_model.dart';
import '../viewmodels/sign_up_view_model.dart';
import '../viewmodels/splash_view_model.dart';
import '../views/screens/child_profile_setup/child_profile_setup_screen.dart';
import '../views/screens/login/login_screen.dart';
import '../views/screens/onboarding/onboarding_screen.dart';
import '../views/screens/placeholder_screen.dart';
import '../views/screens/profile_selection/profile_selection_screen.dart';
import '../views/screens/signup/sign_up_screen.dart';
import '../views/screens/splash/splash_screen.dart';
import 'theme/app_theme.dart';

class NinhoApp extends StatelessWidget {
  const NinhoApp({
    super.key,
    required this.startupRepository,
    required this.authRepository,
    required this.onboardingRepository,
    required this.childProfileRepository,
  });

  final StartupRepository startupRepository;
  final AuthRepository authRepository;
  final OnboardingRepository onboardingRepository;
  final ChildProfileRepository childProfileRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ninho',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      initialRoute: '/',
      routes: {
        '/': (_) => SplashScreen(
          viewModel: SplashViewModel(startupRepository: startupRepository),
        ),
        '/onboarding': (_) => OnboardingScreen(
          viewModel: OnboardingViewModel(repository: onboardingRepository),
        ),
        '/login': (_) => LoginScreen(
          viewModel: LoginViewModel(authRepository: authRepository),
        ),
        '/forgot-password': (_) =>
            const PlaceholderScreen(title: 'Esqueci minha senha'),
        '/signup': (_) => SignUpScreen(
          viewModel: SignUpViewModel(authRepository: authRepository),
        ),
        '/home': (_) => const PlaceholderScreen(title: 'Início'),
        '/profile-selection': (_) => ProfileSelectionScreen(
          viewModel: ProfileSelectionViewModel(),
        ),
        '/child-profile-setup': (_) => ChildProfileSetupScreen(
          viewModel: ChildProfileSetupViewModel(
            repository: childProfileRepository,
          ),
        ),
        '/preferencias-sensoriais': (_) =>
            const PlaceholderScreen(title: 'Preferências sensoriais'),
      },
    );
  }
}
