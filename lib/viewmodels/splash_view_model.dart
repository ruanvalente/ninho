import 'package:material_ui/material_ui.dart';

import '../models/repositories/startup_repository.dart';

class SplashViewModel extends ChangeNotifier {
  SplashViewModel({required this._startupRepository});

  final StartupRepository _startupRepository;
  bool _isReady = false;
  bool _hasFailed = false;
  bool _disposed = false;
  StartupDestination? _destination;

  bool get isReady => _isReady;
  bool get hasFailed => _hasFailed;
  StartupDestination? get destination => _destination;

  Future<void> initialize() async {
    _hasFailed = false;
    notifyListeners();
    try {
      _destination = await _startupRepository.getInitialDestination();
      _isReady = true;
    } catch (_) {
      _hasFailed = true;
    }
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
