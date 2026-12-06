import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/datasources/account_storage_scope.dart';
import '../models/repositories/account_access_repository.dart';
import '../models/repositories/account_startup_repository.dart';
import '../models/repositories/activity_session_repository.dart';
import '../models/repositories/auth_repository.dart';
import '../models/repositories/local_account_repositories.dart';
import '../models/repositories/scoped_account_cleanup_store.dart';
import '../viewmodels/sensory_preferences_view_model.dart';
import 'app.dart';

class AccountScopedNinhoApp extends StatefulWidget {
  const AccountScopedNinhoApp({
    super.key,
    required this.authRepository,
    required this.currentAccountId,
    required this.accountChanges,
    required this.sensoryPreferencesViewModel,
  });

  final AuthRepository authRepository;
  final String? Function() currentAccountId;
  final Stream<String?> accountChanges;
  final SensoryPreferencesViewModel sensoryPreferencesViewModel;

  @override
  State<AccountScopedNinhoApp> createState() => _AccountScopedNinhoAppState();
}

class _AccountScopedNinhoAppState extends State<AccountScopedNinhoApp> {
  late final StreamSubscription<String?> _subscription;
  late String? _accountId;
  late NinhoApp _sessionApp;
  bool _accountMutation = false;

  @override
  void initState() {
    super.initState();
    _configureSession();
    _subscription = widget.accountChanges.listen((id) {
      // Login and registration finish through their own callbacks.
      if (_accountId != null && id != _accountId && !_accountMutation) {
        _restartSession();
      }
    });
  }

  void _onAccountMutation(bool active) {
    _accountMutation = active;
    if (!active && _accountId != widget.currentAccountId()) {
      _restartSession();
    }
  }

  void _restartSession({bool explicitEntry = false}) {
    if (!mounted) return;
    setState(() {
      _accountMutation = false;
      _configureSession(explicitEntry: explicitEntry);
    });
  }

  void _configureSession({bool explicitEntry = false}) {
    final id = widget.currentAccountId();
    _accountId = id;
    final sessionUpdates = ActivitySessionUpdates();
    final repositories = LocalAccountRepositories(
      AccountStorageScope(id, isCurrent: () => widget.currentAccountId() == id),
      sessionUpdates: sessionUpdates,
    );
    final access = AccountAccessRepository(
      accountId: id,
      currentAccountId: widget.currentAccountId,
      consentRepository: repositories.consent,
    );
    final startup = AccountStartupRepository(
      access: access,
      onboarding: repositories.onboarding,
      explicitEntry: explicitEntry,
    );
    _sessionApp = NinhoApp(
      key: UniqueKey(),
      startupRepository: startup,
      authRepository: widget.authRepository,
      onboardingRepository: repositories.onboarding,
      childProfileRepository: repositories.childProfile,
      activitySessionRepository: repositories.sessions,
      routineRepository: repositories.routine,
      consentRepository: RegistrationConsentRepository(widget.currentAccountId),
      dataDeletionRepository: LocalAccountRepositories(
        AccountStorageScope(id),
        sessionUpdates: sessionUpdates,
      ).deletion,
      accountCleanupStore: id == null ? null : ScopedAccountCleanupStore(id),
      sensoryPreferencesViewModel: widget.sensoryPreferencesViewModel,
      onAccountTransition: () => _restartSession(explicitEntry: true),
      onAccountMutation: _onAccountMutation,
    );
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _sessionApp;
}
