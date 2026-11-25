import 'package:material_ui/material_ui.dart';

import '../models/entities/usage_profile.dart';

enum ProfileSelectionExit { none, childProfileSetup }

/// UI state and actions for the profile selection screen.
class ProfileSelectionViewModel extends ChangeNotifier {
  ProfileSelectionExit _exit = ProfileSelectionExit.none;

  ProfileSelectionExit get exit => _exit;

  void select(UsageProfile profile) {
    if (!profile.isAvailableInMvp) return;
    _exit = ProfileSelectionExit.childProfileSetup;
    notifyListeners();
  }
}
