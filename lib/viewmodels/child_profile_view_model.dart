import 'package:flutter/foundation.dart';

import '../models/entities/child_profile.dart';
import '../models/repositories/child_profile_repository.dart';

enum ChildProfileStatus { loading, empty, ready, failure }

class ChildProfileViewModel extends ChangeNotifier {
  ChildProfileViewModel({required this.repository});

  final ChildProfileRepository repository;

  ChildProfileStatus _status = ChildProfileStatus.loading;
  ChildProfile? _profile;
  int _loadGeneration = 0;
  bool _disposed = false;

  ChildProfileStatus get status => _status;
  ChildProfile? get profile => _profile;

  Future<void> load() async {
    if (_disposed) return;
    final generation = ++_loadGeneration;
    _status = ChildProfileStatus.loading;
    _profile = null;
    notifyListeners();

    try {
      final profile = await repository.getProfile();
      if (!_isCurrent(generation)) return;
      if (profile != null && profile.isConfigured) {
        _profile = profile;
        _status = ChildProfileStatus.ready;
      } else {
        _status = ChildProfileStatus.empty;
      }
    } catch (_) {
      if (!_isCurrent(generation)) return;
      _status = ChildProfileStatus.failure;
    }
    notifyListeners();
  }

  bool _isCurrent(int generation) =>
      !_disposed && generation == _loadGeneration;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
