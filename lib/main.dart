import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'firebase_options.dart';
import 'models/datasources/firebase_auth_data_source.dart';
import 'models/datasources/firestore_data_source.dart';
import 'models/repositories/account_cleanup_store.dart';
import 'models/repositories/child_profile_repository.dart';
import 'models/repositories/firebase_auth_repository.dart';
import 'models/repositories/onboarding_repository.dart';
import 'models/repositories/sensory_preferences_repository.dart';
import 'models/repositories/startup_repository.dart';
import 'viewmodels/sensory_preferences_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseFirestoreDataSource().ensureAvailable();

  final authRepository = FirebaseAuthRepository(
    dataSource: FirebaseAuthDataSource(),
  );
  final sensoryPreferencesViewModel = SensoryPreferencesViewModel(
    repository: const DefaultSensoryPreferencesRepository(),
  );
  await sensoryPreferencesViewModel.load();

  const accountCleanupStore = SharedPreferencesAccountCleanupStore();
  runApp(
    NinhoApp(
      startupRepository: DefaultStartupRepository(
        authRepository: authRepository,
        accountCleanupStore: accountCleanupStore,
      ),
      accountCleanupStore: accountCleanupStore,
      authRepository: authRepository,
      onboardingRepository: DefaultOnboardingRepository(),
      childProfileRepository: DefaultChildProfileRepository(),
      sensoryPreferencesViewModel: sensoryPreferencesViewModel,
    ),
  );
}
