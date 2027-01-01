import 'package:material_ui/material_ui.dart';

import '../models/entities/usage_profile.dart';

/// UI state and actions for the profile selection screen.
class ProfileSelectionViewModel extends ChangeNotifier {
  UsageProfile? _selectedProfile;

  UsageProfile? get selectedProfile => _selectedProfile;

  void select(UsageProfile profile) {
    if (!profile.isAvailableInMvp) return;
    _selectedProfile = profile;
    notifyListeners();
  }
}
