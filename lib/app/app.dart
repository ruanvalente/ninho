import 'package:cupertino_native_better/cupertino_native_better.dart';
// O CNTabBar usa o Cupertino do Flutter; o material_ui traz o seu próprio fork.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' show DefaultCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';

import '../models/entities/sensory_preferences.dart';
import '../models/repositories/activity_repository.dart';
import '../models/repositories/auth_repository.dart';
import '../models/repositories/child_profile_repository.dart';
import '../models/repositories/guardian_home_repository.dart';
import '../models/repositories/home_repository.dart';
import '../models/repositories/onboarding_repository.dart';
import '../models/repositories/routine_draft_repository.dart';
import '../models/repositories/startup_repository.dart';
import '../viewmodels/activities_view_model.dart';
import '../viewmodels/activity_detail_view_model.dart';
import '../viewmodels/child_profile_setup_view_model.dart';
import '../viewmodels/forgot_password_view_model.dart';
import '../viewmodels/guardian_home_view_model.dart';
import '../viewmodels/home_view_model.dart';
import '../viewmodels/login_view_model.dart';
import '../viewmodels/onboarding_view_model.dart';
import '../viewmodels/profile_selection_view_model.dart';
import '../viewmodels/sensory_preferences_view_model.dart';
import '../viewmodels/sign_up_view_model.dart';
import '../viewmodels/splash_view_model.dart';
import '../views/screens/activities/activities_screen.dart';
import '../views/screens/activities/activity_detail_screen.dart';
import '../views/screens/child_profile_setup/child_profile_setup_screen.dart';
import '../views/screens/guardian_home/guardian_home_screen.dart';
import '../views/screens/home/home_screen.dart';
import '../views/screens/login/forgot_password_screen.dart';
import '../views/screens/login/login_screen.dart';
import '../views/screens/onboarding/onboarding_screen.dart';
import '../views/screens/placeholder_screen.dart';
import '../views/screens/profile_selection/profile_selection_screen.dart';
import '../views/screens/sensory_preferences/sensory_preferences_screen.dart';
import '../views/screens/signup/sign_up_screen.dart';
import '../views/screens/splash/splash_screen.dart';
import '../views/widgets/ninho_app_shell.dart';
import 'sensory_preferences_scope.dart';
import 'theme/app_theme.dart';
import 'theme/app_transitions.dart';

class NinhoApp extends StatelessWidget {
  NinhoApp({
    super.key,
    required this.startupRepository,
    required this.authRepository,
    required this.onboardingRepository,
    required this.childProfileRepository,
    required this.sensoryPreferencesViewModel,
    HomeRepository? homeRepository,
    GuardianHomeRepository? guardianHomeRepository,
    ActivityRepository? activityRepository,
    RoutineDraftRepository? routineDraftRepository,
  }) : _homeRepository = homeRepository ?? const InMemoryHomeRepository(),
       _guardianHomeRepository =
           guardianHomeRepository ?? const InMemoryGuardianHomeRepository(),
       _activityRepository =
           activityRepository ?? const InMemoryActivityRepository(),
       _routineDraftRepository =
           routineDraftRepository ?? InMemoryRoutineDraftRepository();

  final StartupRepository startupRepository;
  final AuthRepository authRepository;
  final OnboardingRepository onboardingRepository;
  final ChildProfileRepository childProfileRepository;
  final SensoryPreferencesViewModel sensoryPreferencesViewModel;
  final HomeRepository _homeRepository;
  final GuardianHomeRepository _guardianHomeRepository;
  final ActivityRepository _activityRepository;
  final RoutineDraftRepository _routineDraftRepository;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sensoryPreferencesViewModel,
      builder: (context, _) {
        final preferences = sensoryPreferencesViewModel.preferences;
        final shellRoutes = <String, WidgetBuilder>{
          '/atividade': (context) {
            final arguments = ModalRoute.of(context)?.settings.arguments;
            return ActivityDetailScreen(
              viewModel: ActivityDetailViewModel(
                activityRepository: _activityRepository,
                routineRepository: _routineDraftRepository,
                activityId: arguments is String ? arguments : '',
              ),
            );
          },
          '/atividades': (_) => ActivitiesScreen(
                viewModel: ActivitiesViewModel(repository: _activityRepository),
              ),
          '/execucao-atividade': (_) =>
              const PlaceholderScreen(title: 'Execução da atividade'),
          '/rotina': (_) => const PlaceholderScreen(title: 'Rotina'),
          '/progresso': (_) => const PlaceholderScreen(title: 'Progresso'),
          '/perfil': (_) => const PlaceholderScreen(title: 'Perfil'),
          '/selecao-perfil': (_) =>
              const PlaceholderScreen(title: 'Seleção de perfil'),
          '/historico': (_) => const PlaceholderScreen(title: 'Histórico'),
          '/preferencias-sensoriais': (_) =>
              SensoryPreferencesScreen(viewModel: sensoryPreferencesViewModel),
        };
        return SensoryPreferencesScope(
          viewModel: sensoryPreferencesViewModel,
          child: MaterialApp(
            title: 'Ninho',
            debugShowCheckedModeBanner: false,
            // Evita o conflito de z-order da UITabBar nativa com modais.
            navigatorObservers: <NavigatorObserver>[CNTabBarRouteObserver()],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              DefaultCupertinoLocalizations.delegate,
            ],
            theme:
                AppTheme.forContrast(
                  enabled: preferences.contrastMode == ContrastMode.high,
                ).copyWith(
                  pageTransitionsTheme: AppTransitions.forAnimationMode(
                    preferences.animationMode,
                  ),
                ),
            builder: (context, child) {
              final mediaQuery = MediaQuery.of(context);
              final baseScale = mediaQuery.textScaler.scale(16) / 16;
              return MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: TextScaler.linear(
                    baseScale * preferences.textSize.scale,
                  ),
                  highContrast: preferences.contrastMode == ContrastMode.high,
                  reduceMotion:
                      preferences.animationMode != AnimationMode.normal,
                  disableAnimations:
                      preferences.animationMode == AnimationMode.disabled,
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            initialRoute: '/',
            routes: {
              '/': (_) => SplashScreen(
                viewModel: SplashViewModel(
                  startupRepository: startupRepository,
                ),
              ),
              '/onboarding': (_) => OnboardingScreen(
                viewModel: OnboardingViewModel(
                  repository: onboardingRepository,
                ),
              ),
              '/login': (_) => LoginScreen(
                viewModel: LoginViewModel(authRepository: authRepository),
              ),
              '/forgot-password': (_) => ForgotPasswordScreen(
                viewModel: ForgotPasswordViewModel(authRepository: authRepository),
              ),
              '/signup': (_) => SignUpScreen(
                viewModel: SignUpViewModel(authRepository: authRepository),
              ),
              '/home': (_) => NinhoAppShell(
                profile: ShellProfile.child,
                home: HomeScreen(
                  viewModel: HomeViewModel(
                    homeRepository: _homeRepository,
                    childProfileRepository: childProfileRepository,
                  ),
                ),
                tabRoutes: shellRoutes,
              ),
              '/home-responsavel': (_) => NinhoAppShell(
                profile: ShellProfile.guardian,
                home: GuardianHomeScreen(
                  viewModel: GuardianHomeViewModel(
                    repository: _guardianHomeRepository,
                  ),
                ),
                tabRoutes: shellRoutes,
              ),
              ...shellRoutes,
              '/profile-selection': (_) => ProfileSelectionScreen(
                viewModel: ProfileSelectionViewModel(),
              ),
              '/child-profile-setup': (_) => ChildProfileSetupScreen(
                viewModel: ChildProfileSetupViewModel(
                  repository: childProfileRepository,
                ),
              ),
            },
          ),
        );
      },
    );
  }
}
