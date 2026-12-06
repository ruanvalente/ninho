import 'package:material_ui/material_ui.dart';

import '../models/repositories/onboarding_repository.dart';

enum OnboardingStatus { initial, loading, ready, saving, failure }

enum OnboardingExit { none, profileSelection, login }

/// UI state and actions for the three-step first-access flow.
class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel({required this._repository});

  final OnboardingRepository _repository;

  static const int totalSteps = 3;

  int _currentStep = 0;
  OnboardingStatus _status = OnboardingStatus.initial;
  OnboardingExit _exit = OnboardingExit.none;
  OnboardingExit? _pendingExit;
  String? _errorMessage;

  int get currentStep => _currentStep;
  OnboardingStatus get status => _status;
  OnboardingExit get exit => _exit;
  String? get errorMessage => _errorMessage;
  bool get isLastStep => _currentStep == totalSteps - 1;
  bool get isInitializing =>
      _status == OnboardingStatus.initial || _status == OnboardingStatus.loading;

  Future<void> initialize() async {
    if (_status != OnboardingStatus.initial) return;
    _status = OnboardingStatus.loading;
    notifyListeners();
    try {
      final completed = await _repository.isCompleted();
      _status = OnboardingStatus.ready;
      if (completed) _exit = OnboardingExit.profileSelection;
    } catch (_) {
      _status = OnboardingStatus.failure;
      _errorMessage = 'Não foi possível abrir o onboarding. Tente novamente.';
    }
    notifyListeners();
  }

  Future<void> retry() async {
    final pendingExit = _pendingExit;
    _status = OnboardingStatus.initial;
    _errorMessage = null;
    notifyListeners();
    if (pendingExit != null) {
      await _finish(pendingExit);
      return;
    }
    await initialize();
  }

  Future<void> continueOnboarding() async {
    if (_status != OnboardingStatus.ready) return;
    if (isLastStep) {
      await _finish(OnboardingExit.profileSelection);
      return;
    }
    _currentStep += 1;
    notifyListeners();
  }

  Future<void> skipIntroduction() => _finish(OnboardingExit.profileSelection);

  Future<void> skipToLogin() => _finish(OnboardingExit.login);

  Future<void> _finish(OnboardingExit exit) async {
    _pendingExit = exit;
    _status = OnboardingStatus.saving;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repository.markCompleted();
      _pendingExit = null;
      _exit = exit;
      _status = OnboardingStatus.ready;
    } catch (_) {
      _status = OnboardingStatus.failure;
      _errorMessage = 'Não foi possível salvar seu progresso. Tente novamente.';
    }
    notifyListeners();
  }
}
