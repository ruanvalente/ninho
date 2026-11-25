import 'package:material_ui/material_ui.dart';

import '../models/repositories/auth_repository.dart';
import '../models/repositories/startup_repository.dart';
import '../viewmodels/login_view_model.dart';
import '../viewmodels/splash_view_model.dart';
import '../views/screens/login/login_screen.dart';
import '../views/screens/placeholder_screen.dart';
import '../views/screens/splash/splash_screen.dart';
import 'theme/app_theme.dart';

class NinhoApp extends StatelessWidget {
  const NinhoApp({
    super.key,
    required this.startupRepository,
    required this.authRepository,
  });

  final StartupRepository startupRepository;
  final AuthRepository authRepository;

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
        '/onboarding': (_) => const PlaceholderScreen(title: 'Onboarding'),
        '/login': (_) => LoginScreen(
              viewModel: LoginViewModel(authRepository: authRepository),
            ),
        '/forgot-password': (_) =>
            const PlaceholderScreen(title: 'Esqueci minha senha'),
        '/signup': (_) => const PlaceholderScreen(title: 'Criar conta'),
        '/home': (_) => const PlaceholderScreen(title: 'Início'),
      },
    );
  }
}
