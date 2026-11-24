import 'package:material_ui/material_ui.dart';

import '../models/repositories/startup_repository.dart';
import '../viewmodels/splash_view_model.dart';
import '../views/screens/placeholder_screen.dart';
import '../views/screens/splash/splash_screen.dart';
import 'theme/app_theme.dart';

class NinhoApp extends StatelessWidget {
  const NinhoApp({
    super.key,
    required this.startupRepository,
  });

  final StartupRepository startupRepository;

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
        '/login': (_) => const PlaceholderScreen(title: 'Login'),
        '/home': (_) => const PlaceholderScreen(title: 'Início'),
      },
    );
  }
}
