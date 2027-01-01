import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'app/account_scoped_ninho_app.dart';
import 'firebase_options.dart';
import 'models/datasources/firebase_auth_data_source.dart';
import 'models/datasources/firestore_data_source.dart';
import 'models/repositories/firebase_auth_repository.dart';
import 'models/repositories/sensory_preferences_repository.dart';
import 'viewmodels/sensory_preferences_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseFirestoreDataSource().ensureAvailable();

  final authDataSource = FirebaseAuthDataSource();
  await authDataSource.accountChanges.first;
  final authRepository = FirebaseAuthRepository(dataSource: authDataSource);
  final sensoryPreferencesViewModel = SensoryPreferencesViewModel(
    repository: const DefaultSensoryPreferencesRepository(),
  );
  await sensoryPreferencesViewModel.load();

  runApp(
    AccountScopedNinhoApp(
      authRepository: authRepository,
      currentAccountId: () => authDataSource.currentAccountId,
      accountChanges: authDataSource.accountChanges,
      sensoryPreferencesViewModel: sensoryPreferencesViewModel,
    ),
  );
}
