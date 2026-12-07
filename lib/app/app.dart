import 'package:cupertino_native_better/cupertino_native_better.dart';
// O CNTabBar usa o Cupertino do Flutter; o material_ui traz o seu próprio fork.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' show DefaultCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';

import '../models/entities/activity.dart';
import '../models/entities/child_profile.dart';
import '../models/entities/sensory_preferences.dart';
import '../models/legal_documents.dart';
import '../models/repositories/activity_repository.dart';
import '../models/repositories/account_access_repository.dart';
import '../models/repositories/account_cleanup_store.dart';
import '../models/repositories/account_startup_repository.dart';
import '../models/repositories/activity_session_repository.dart';
import '../models/repositories/auth_repository.dart';
import '../models/repositories/child_profile_repository.dart';
import '../models/repositories/consent_repository.dart';
import '../models/repositories/data_deletion_repository.dart';
import '../models/repositories/guardian_home_repository.dart';
import '../models/repositories/home_repository.dart';
import '../models/repositories/onboarding_repository.dart';
import '../models/repositories/routine_repository.dart';
import '../models/repositories/startup_repository.dart';
import '../viewmodels/account_consent_view_model.dart';
import '../viewmodels/activities_view_model.dart';
import '../viewmodels/activity_detail_view_model.dart';
import '../viewmodels/activity_session_view_model.dart';
import '../viewmodels/child_profile_setup_view_model.dart';
import '../viewmodels/child_profile_view_model.dart';
import '../viewmodels/forgot_password_view_model.dart';
import '../viewmodels/guardian_home_view_model.dart';
import '../viewmodels/history_view_model.dart';
import '../viewmodels/home_view_model.dart';
import '../viewmodels/login_view_model.dart';
import '../viewmodels/onboarding_view_model.dart';
import '../viewmodels/profile_selection_view_model.dart';
import '../viewmodels/profile_view_model.dart';
import '../viewmodels/progress_view_model.dart';
import '../viewmodels/routine_editor_view_model.dart';
import '../viewmodels/routine_view_model.dart';
import '../viewmodels/sensory_preferences_view_model.dart';
import '../viewmodels/sign_up_view_model.dart';
import '../viewmodels/splash_view_model.dart';
import '../views/screens/account_consent/account_consent_screen.dart';
import '../views/screens/activities/activities_screen.dart';
import '../views/screens/activities/activity_detail_screen.dart';
import '../views/screens/activities/activity_execution_screen.dart';
import '../views/screens/legal/legal_document_screen.dart';
import '../views/screens/child_profile_setup/child_profile_setup_screen.dart';
import '../views/screens/discovery/discovery_layout.dart';
import '../views/screens/guardian_home/guardian_home_screen.dart';
import '../views/screens/history/history_screen.dart';
import '../views/screens/home/home_screen.dart';
import '../views/screens/login/forgot_password_screen.dart';
import '../views/screens/login/login_screen.dart';
import '../views/screens/onboarding/onboarding_screen.dart';
import '../views/screens/placeholder_screen.dart';
import '../views/screens/profile/child_profile_screen.dart';
import '../views/screens/profile/profile_screen.dart';
import '../views/screens/profile_selection/profile_selection_screen.dart';
import '../views/screens/progress/progress_screen.dart';
import '../views/screens/routine/routine_editor_screen.dart';
import '../views/screens/routine/routine_screen.dart';
import '../views/screens/sensory_preferences/sensory_preferences_screen.dart';
import '../views/screens/signup/sign_up_screen.dart';
import '../views/screens/splash/splash_screen.dart';
import '../views/widgets/ninho_app_shell.dart';
import 'sensory_preferences_scope.dart';
import 'theme/app_accessibility.dart';
import 'theme/app_theme.dart';
import 'theme/app_transitions.dart';

class NinhoApp extends StatelessWidget {
  factory NinhoApp({
    Key? key,
    required StartupRepository startupRepository,
    required AuthRepository authRepository,
    required OnboardingRepository onboardingRepository,
    required ChildProfileRepository childProfileRepository,
    required SensoryPreferencesViewModel sensoryPreferencesViewModel,
    HomeRepository? homeRepository,
    ActivitySessionRepository? activitySessionRepository,
    GuardianHomeRepository? guardianHomeRepository,
    ActivityRepository? activityRepository,
    RoutineRepository? routineRepository,
    ConsentRepository? consentRepository,
    DataDeletionRepository? dataDeletionRepository,
    AccountCleanupStore? accountCleanupStore,
    VoidCallback? onAccountTransition,
    ValueChanged<bool>? onAccountMutation,
  }) {
    assert(
      startupRepository is! AccountStartupRepository || onAccountTransition != null,
    );
    final resolvedRoutineRepository =
        routineRepository ?? const DefaultRoutineRepository();
    final resolvedSessionRepository =
        activitySessionRepository ?? const DefaultActivitySessionRepository();
    final resolvedActivityRepository =
        activityRepository ?? const InMemoryActivityRepository();
    return NinhoApp._(
      key: key,
      startupRepository: startupRepository,
      authRepository: authRepository,
      accountDisplayName: authRepository.currentDisplayName,
      onboardingRepository: onboardingRepository,
      childProfileRepository: childProfileRepository,
      sensoryPreferencesViewModel: sensoryPreferencesViewModel,
      homeRepo:
          homeRepository ??
          DefaultHomeRepository(
            routineRepository: resolvedRoutineRepository,
            sessionRepository: resolvedSessionRepository,
            activityRepository: resolvedActivityRepository,
          ),
      sessionRepo: resolvedSessionRepository,
      guardianHomeRepo:
          guardianHomeRepository ??
          DefaultGuardianHomeRepository(
            childProfileRepository: childProfileRepository,
            routineRepository: resolvedRoutineRepository,
            sessionRepository: resolvedSessionRepository,
          ),
      activityRepo: resolvedActivityRepository,
      routineRepo: resolvedRoutineRepository,
      consentRepo: consentRepository ?? const DefaultConsentRepository(),
      dataDeletionRepo:
          dataDeletionRepository ??
          DefaultDataDeletionRepository(
            activitySessionRepository: resolvedSessionRepository,
          ),
      accountCleanupStore: accountCleanupStore,
      onAccountTransition: onAccountTransition,
      onAccountMutation: onAccountMutation,
    );
  }

  /// Only forwards the instances resolved by the factory above.
  const NinhoApp._({
    super.key,
    required this.startupRepository,
    required this.authRepository,
    required this._accountDisplayName,
    required this.onboardingRepository,
    required this.childProfileRepository,
    required this.sensoryPreferencesViewModel,
    required HomeRepository homeRepo,
    required ActivitySessionRepository sessionRepo,
    required GuardianHomeRepository guardianHomeRepo,
    required ActivityRepository activityRepo,
    required RoutineRepository routineRepo,
    required ConsentRepository consentRepo,
    required DataDeletionRepository dataDeletionRepo,
    required this.accountCleanupStore,
    required this.onAccountTransition,
    required this.onAccountMutation,
  }) : _routineRepository = routineRepo,
       _activitySessionRepository = sessionRepo,
       _homeRepository = homeRepo,
       _guardianHomeRepository = guardianHomeRepo,
       _activityRepository = activityRepo,
       _consentRepository = consentRepo,
       _dataDeletionRepository = dataDeletionRepo;

  final StartupRepository startupRepository;
  final AuthRepository authRepository;
  final String? _accountDisplayName;
  final OnboardingRepository onboardingRepository;
  final ChildProfileRepository childProfileRepository;
  final SensoryPreferencesViewModel sensoryPreferencesViewModel;
  final ActivitySessionRepository _activitySessionRepository;
  final HomeRepository _homeRepository;
  final GuardianHomeRepository _guardianHomeRepository;
  final ActivityRepository _activityRepository;
  final RoutineRepository _routineRepository;
  final ConsentRepository _consentRepository;
  final DataDeletionRepository _dataDeletionRepository;
  final AccountCleanupStore? accountCleanupStore;
  final VoidCallback? onAccountTransition;
  final ValueChanged<bool>? onAccountMutation;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sensoryPreferencesViewModel,
      builder: (context, _) {
        final accessibility = AppAccessibility(
          MediaQuery.maybeOf(context) ?? const MediaQueryData(),
          sensoryPreferencesViewModel.preferences,
        );
        final startup = startupRepository;
        final accountStartup =
            startup is AccountStartupRepository ? startup : null;
        Widget splash() => SplashScreen(
          viewModel: SplashViewModel(startupRepository: startup),
        );
        WidgetBuilder protect(WidgetBuilder builder) => (context) =>
            accountStartup?.mayAccessData == false ? splash() : builder(context);
        WidgetBuilder authEntry(WidgetBuilder builder) => (context) =>
            accountStartup?.mayAuthenticate == false ? splash() : builder(context);
        Map<String, WidgetBuilder> protectAll(Map<String, WidgetBuilder> routes) =>
            routes.map((route, builder) => MapEntry(route, protect(builder)));
        final shellRoutes = <String, WidgetBuilder>{
          '/atividade': (context) {
            final arguments = ModalRoute.of(context)?.settings.arguments;
            return ActivityDetailScreen(
              viewModel: ActivityDetailViewModel(
                activityRepository: _activityRepository,
                routineRepository: _routineRepository,
                activityId: arguments is String ? arguments : '',
              ),
            );
          },
          '/atividades': (context) {
            final arguments = ModalRoute.of(context)?.settings.arguments;
            return _ActivitiesRoute(
              repository: _activityRepository,
              initialCategory: arguments is ActivityCategory ? arguments : null,
              openCategories: arguments == DiscoveryEntry.categories,
            );
          },
          '/rotina': (_) => _RoutineRoute(repository: _routineRepository),
          '/criar-rotina': (_) =>
              _RoutineEditorRoute(repository: _routineRepository),
          '/progresso': (_) => const PlaceholderScreen(title: 'Progresso'),
          '/perfil': (_) => _ProfileRoute(
            authRepository: authRepository,
            dataDeletionRepository: _dataDeletionRepository,
            accountCleanupStore: accountCleanupStore,
            onAccountTransition: onAccountTransition,
            onAccountMutation: onAccountMutation,
            mayMutateAccount: accountStartup == null
                ? null
                : () => accountStartup.mayAccessData,
          ),
          '/historico': (_) =>
              _HistoryRoute(repository: _activitySessionRepository),
          '/perfil-crianca': (_) =>
              _ChildProfileRoute(repository: childProfileRepository),
          '/child-profile-setup': (_) =>
              _ChildProfileSetupRoute(repository: childProfileRepository),
          '/editar-perfil-crianca': (context) {
            final profile = ModalRoute.of(context)?.settings.arguments;
            if (profile is! ChildProfile || !profile.isConfigured) {
              return _ChildProfileRoute(repository: childProfileRepository);
            }
            return _ChildProfileSetupRoute(
              repository: childProfileRepository,
              editingProfile: profile,
            );
          },
          '/preferencias-sensoriais': (_) =>
              SensoryPreferencesScreen(viewModel: sensoryPreferencesViewModel),
        };
        final childShellRoutes = <String, WidgetBuilder>{
          ...shellRoutes,
          '/progresso': (_) => _ProgressRoute(
            repository: _activitySessionRepository,
            profile: ShellProfile.child,
          ),
        };
        final guardianShellRoutes = <String, WidgetBuilder>{
          ...shellRoutes,
          '/progresso': (_) => _ProgressRoute(
            repository: _activitySessionRepository,
            profile: ShellProfile.guardian,
          ),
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
            theme: AppTheme.forContrast(
              enabled: accessibility.highContrast,
            ).copyWith(
              pageTransitionsTheme: AppTransitions.forAnimationMode(
                accessibility.animationMode,
              ),
            ),
            themeAnimationDuration:
                accessibility.animationMode == AnimationMode.disabled
                ? Duration.zero
                : kThemeAnimationDuration,
            builder: (context, child) => MediaQuery(
              data: accessibility.applyTo(MediaQuery.of(context)),
              child: child ?? const SizedBox.shrink(),
            ),
            initialRoute: '/',
            routes: {
              '/': (_) => splash(),
              '/limpeza-pendente': (context) {
                final request = ModalRoute.of(context)?.settings.arguments;
                final target = accountStartup?.cleanupTarget;
                // A direct link must not offer unverified account cleanup.
                if (request != StartupDestination.accountCleanup ||
                    (accountStartup != null && target == null)) {
                  return splash();
                }
                return _ProfileRoute(
                  authRepository: authRepository,
                  dataDeletionRepository:
                      target?.repository ?? _dataDeletionRepository,
                  accountCleanupStore: target?.store ?? accountCleanupStore,
                  onAccountTransition: onAccountTransition,
                  onAccountMutation: onAccountMutation,
                  resumeAccountCleanup: true,
                );
              },
              '/aceite': (_) {
                if (accountStartup == null || !accountStartup.mayRequestConsent) {
                  return splash();
                }
                return _AccountConsentRoute(
                  access: accountStartup.access,
                  authRepository: authRepository,
                  onFinished: onAccountTransition!,
                );
              },
              '/onboarding': protect((_) => OnboardingScreen(
                viewModel: OnboardingViewModel(repository: onboardingRepository),
                signedIn: accountStartup != null,
              )),
              '/login': authEntry((_) => _LoginRoute(
                repository: authRepository,
                onAuthenticated: onAccountTransition,
              )),
              '/forgot-password': authEntry((_) => ForgotPasswordScreen(
                viewModel: ForgotPasswordViewModel(authRepository: authRepository),
              )),
              '/signup': authEntry((_) => SignUpScreen(
                viewModel: SignUpViewModel(
                  authRepository: authRepository,
                  consentRepository: _consentRepository,
                ),
                onAuthenticated: onAccountTransition,
              )),
              '/termos-de-uso': (_) =>
                  LegalDocumentScreen(document: termsOfUse),
              '/politica-de-privacidade': (_) =>
                  LegalDocumentScreen(document: privacyPolicy),
              '/execucao-atividade': protect((context) {
                final arguments = ModalRoute.of(context)?.settings.arguments;
                return _ActivityExecutionRoute(
                  repository: _activityRepository,
                  activitySessionRepository: _activitySessionRepository,
                  activityId: arguments is String ? arguments : '',
                );
              }),
              '/home': protect((_) => _HomeRoute(
                profile: ShellProfile.child,
                tabRoutes: protectAll(childShellRoutes),
                createHome: () {
                  final viewModel = HomeViewModel(
                    homeRepository: _homeRepository,
                    childProfileRepository: childProfileRepository,
                    accountDisplayName: _accountDisplayName,
                  );
                  return (
                    screen: HomeScreen(viewModel: viewModel),
                    reload: viewModel.load,
                  );
                },
              )),
              '/home-responsavel': protect((_) => _HomeRoute(
                profile: ShellProfile.guardian,
                tabRoutes: protectAll(guardianShellRoutes),
                createHome: () {
                  final viewModel = GuardianHomeViewModel(
                    repository: _guardianHomeRepository,
                    accountDisplayName: _accountDisplayName,
                  );
                  return (
                    screen: GuardianHomeScreen(viewModel: viewModel),
                    reload: viewModel.load,
                  );
                },
              )),
              ...protectAll(childShellRoutes),
              '/profile-selection': protect((_) => ProfileSelectionScreen(
                viewModel: ProfileSelectionViewModel(),
              )),
            },
          ),
        );
      },
    );
  }
}

class _HomeRoute extends StatefulWidget {
  const _HomeRoute({
    required this.profile,
    required this.tabRoutes,
    required this.createHome,
  });

  final ShellProfile profile;
  final Map<String, WidgetBuilder> tabRoutes;
  final ({Widget screen, Future<void> Function() reload}) Function() createHome;

  @override
  State<_HomeRoute> createState() => _HomeRouteState();
}

class _HomeRouteState extends State<_HomeRoute> {
  late final _home = widget.createHome();

  @override
  Widget build(BuildContext context) => NinhoAppShell(
    profile: widget.profile,
    home: _home.screen,
    onHomeSelected: _home.reload,
    tabRoutes: widget.tabRoutes,
  );
}

class _LoginRoute extends StatefulWidget {
  const _LoginRoute({required this.repository, this.onAuthenticated});

  final AuthRepository repository;
  final VoidCallback? onAuthenticated;

  @override
  State<_LoginRoute> createState() => _LoginRouteState();
}

class _LoginRouteState extends State<_LoginRoute> {
  late final _viewModel = LoginViewModel(authRepository: widget.repository);

  @override
  Widget build(BuildContext context) => LoginScreen(
    viewModel: _viewModel,
    onAuthenticated: widget.onAuthenticated,
  );
}

class _ActivitiesRoute extends StatefulWidget {
  const _ActivitiesRoute({
    required this.repository,
    this.initialCategory,
    this.openCategories = false,
  });

  final ActivityCategory? initialCategory;
  final bool openCategories;

  final ActivityRepository repository;

  @override
  State<_ActivitiesRoute> createState() => _ActivitiesRouteState();
}

class _ActivitiesRouteState extends State<_ActivitiesRoute> {
  late final ActivitiesViewModel _viewModel =
      ActivitiesViewModel(repository: widget.repository);

  @override
  Widget build(BuildContext context) => ActivitiesScreen(
    viewModel: _viewModel,
    initialCategory: widget.initialCategory,
    openCategories: widget.openCategories,
  );
}

class _AccountConsentRoute extends StatefulWidget {
  const _AccountConsentRoute({
    required this.access,
    required this.authRepository,
    required this.onFinished,
  });

  final AccountAccessRepository access;
  final AuthRepository authRepository;
  final VoidCallback onFinished;

  @override
  State<_AccountConsentRoute> createState() => _AccountConsentRouteState();
}

class _AccountConsentRouteState extends State<_AccountConsentRoute> {
  late final _viewModel = AccountConsentViewModel(
    access: widget.access,
    auth: widget.authRepository,
  );

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AccountConsentScreen(
    viewModel: _viewModel,
    onFinished: widget.onFinished,
  );
}

class _ChildProfileRoute extends StatefulWidget {
  const _ChildProfileRoute({required this.repository});

  final ChildProfileRepository repository;

  @override
  State<_ChildProfileRoute> createState() => _ChildProfileRouteState();
}

class _ChildProfileRouteState extends State<_ChildProfileRoute> {
  late final _viewModel = ChildProfileViewModel(repository: widget.repository);

  @override
  void initState() {
    super.initState();
    _viewModel.load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ChildProfileScreen(viewModel: _viewModel);
}

class _ChildProfileSetupRoute extends StatefulWidget {
  const _ChildProfileSetupRoute({required this.repository, this.editingProfile});

  final ChildProfileRepository repository;
  final ChildProfile? editingProfile;

  @override
  State<_ChildProfileSetupRoute> createState() => _ChildProfileSetupRouteState();
}

class _ChildProfileSetupRouteState extends State<_ChildProfileSetupRoute> {
  late final ChildProfileSetupViewModel _viewModel = ChildProfileSetupViewModel(
    repository: widget.repository,
    editingProfile: widget.editingProfile,
  );

  @override
  Widget build(BuildContext context) =>
      ChildProfileSetupScreen(viewModel: _viewModel);
}

class _ProfileRoute extends StatefulWidget {
  const _ProfileRoute({
    required this.authRepository,
    required this.dataDeletionRepository,
    required this.accountCleanupStore,
    this.resumeAccountCleanup = false,
    this.onAccountTransition,
    this.onAccountMutation,
    this.mayMutateAccount,
  });

  final AuthRepository authRepository;
  final DataDeletionRepository dataDeletionRepository;
  final AccountCleanupStore? accountCleanupStore;
  final bool resumeAccountCleanup;
  final VoidCallback? onAccountTransition;
  final ValueChanged<bool>? onAccountMutation;
  final bool Function()? mayMutateAccount;

  @override
  State<_ProfileRoute> createState() => _ProfileRouteState();
}

class _ProfileRouteState extends State<_ProfileRoute> {
  static const String _loginRoute = '/login';

  late final ProfileViewModel _viewModel = ProfileViewModel(
    authRepository: widget.authRepository,
    dataDeletionRepository: widget.dataDeletionRepository,
    accountCleanupStore: widget.accountCleanupStore,
    resumeAccountCleanup: widget.resumeAccountCleanup,
    mayMutateAccount: widget.mayMutateAccount,
  );
  bool _navigated = false;
  bool _holdsTransition = false;

  @override
  void initState() {
    super.initState();
    _viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _viewModel.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (!mounted || _navigated) return;
    final changesAccount =
        _viewModel.completedAction == ProfileAction.signOut ||
        _viewModel.completedAction == ProfileAction.deleteAccount;
    final hold = changesAccount &&
        (_viewModel.isProcessing ||
            _viewModel.isCleanupPending ||
            _viewModel.isSuccess);
    if (hold != _holdsTransition) {
      _holdsTransition = hold;
      widget.onAccountMutation?.call(hold);
    }
    if (_viewModel.status != ProfileStatus.success) return;
    if (!changesAccount) return;
    _navigated = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _navigateToLogin();
    });
  }

  void _navigateToLogin() {
    final onAccountTransition = widget.onAccountTransition;
    if (onAccountTransition != null) {
      onAccountTransition();
      return;
    }
    final nestedNavigator = Navigator.maybeOf(context);
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    if (nestedNavigator != null && !identical(nestedNavigator, rootNavigator)) {
      nestedNavigator.popUntil((route) => route.isFirst);
    }
    rootNavigator.pushNamedAndRemoveUntil(_loginRoute, (route) => false);
  }

  @override
  Widget build(BuildContext context) => widget.resumeAccountCleanup
      ? AccountCleanupScreen(viewModel: _viewModel)
      : ProfileScreen(viewModel: _viewModel);
}

/// Same lifetime guarantee for one activity execution.
class _ActivityExecutionRoute extends StatefulWidget {
  const _ActivityExecutionRoute({
    required this.repository,
    required this.activitySessionRepository,
    required this.activityId,
  });

  final ActivityRepository repository;
  final ActivitySessionRepository activitySessionRepository;
  final String activityId;

  @override
  State<_ActivityExecutionRoute> createState() =>
      _ActivityExecutionRouteState();
}

class _ActivityExecutionRouteState extends State<_ActivityExecutionRoute> {
  late final ActivitySessionViewModel _viewModel = ActivitySessionViewModel(
    activityRepository: widget.repository,
    activitySessionRepository: widget.activitySessionRepository,
    activityId: widget.activityId,
  );

  @override
  Widget build(BuildContext context) =>
      ActivityExecutionScreen(viewModel: _viewModel);

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }
}

/// Keeps the routine ViewModels alive across theme/MediaQuery rebuilds.
class _RoutineRoute extends StatefulWidget {
  const _RoutineRoute({required this.repository});

  final RoutineRepository repository;

  @override
  State<_RoutineRoute> createState() => _RoutineRouteState();
}

class _RoutineRouteState extends State<_RoutineRoute> {
  late final RoutineViewModel _viewModel =
      RoutineViewModel(repository: widget.repository);

  @override
  Widget build(BuildContext context) => RoutineScreen(viewModel: _viewModel);
}

class _RoutineEditorRoute extends StatefulWidget {
  const _RoutineEditorRoute({required this.repository});

  final RoutineRepository repository;

  @override
  State<_RoutineEditorRoute> createState() => _RoutineEditorRouteState();
}

class _RoutineEditorRouteState extends State<_RoutineEditorRoute> {
  late final RoutineEditorViewModel _viewModel =
      RoutineEditorViewModel(repository: widget.repository);

  @override
  Widget build(BuildContext context) =>
      RoutineEditorScreen(viewModel: _viewModel);
}

/// Keeps the history ViewModel alive across theme/MediaQuery rebuilds.
class _HistoryRoute extends StatefulWidget {
  const _HistoryRoute({required this.repository});

  final ActivitySessionRepository repository;

  @override
  State<_HistoryRoute> createState() => _HistoryRouteState();
}

class _HistoryRouteState extends State<_HistoryRoute> {
  late final HistoryViewModel _viewModel =
      HistoryViewModel(repository: widget.repository);

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HistoryScreen(viewModel: _viewModel);
}

/// Keeps the progress ViewModel alive across theme/MediaQuery rebuilds.
class _ProgressRoute extends StatefulWidget {
  const _ProgressRoute({required this.repository, required this.profile});

  final ActivitySessionRepository repository;
  final ShellProfile profile;

  @override
  State<_ProgressRoute> createState() => _ProgressRouteState();
}

class _ProgressRouteState extends State<_ProgressRoute> {
  late final ProgressViewModel _viewModel =
      ProgressViewModel(repository: widget.repository);

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ProgressScreen(viewModel: _viewModel, profile: widget.profile);
}
