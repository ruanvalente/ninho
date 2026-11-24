import 'package:material_ui/material_ui.dart';

import '../models/repositories/startup_repository.dart';

class SplashViewModel extends ChangeNotifier {
  SplashViewModel({required this._startupRepository});

  final StartupRepository _startupRepository;
  bool _isReady = false;
  StartupDestination? _destination;

  bool get isReady => _isReady;
  StartupDestination? get destination => _destination;

  Future<void> initialize({required bool reduceMotion}) async {
    final delay = reduceMotion ? Duration.zero : const Duration(milliseconds: 1400);
    final results = await Future.wait<Object?>([
      _startupRepository.getInitialDestination(),
      Future<void>.delayed(delay),
    ]);
    _destination = results[0] as StartupDestination;
    _isReady = true;
    notifyListeners();
  }
}
