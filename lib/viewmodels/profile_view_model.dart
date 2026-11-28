import 'package:material_ui/material_ui.dart';

import '../models/repositories/auth_repository.dart';

enum ProfileStatus { idle, processing, success, failure }

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({required this._authRepository});

  final AuthRepository _authRepository;

  ProfileStatus _status = ProfileStatus.idle;

  ProfileStatus get status => _status;
  bool get isSignedIn => _authRepository.isSignedIn;
  bool get isProcessing => _status == ProfileStatus.processing;
  bool get isSuccess => _status == ProfileStatus.success;
  bool get isFailure => _status == ProfileStatus.failure;
  bool get canSubmit => !isProcessing && !isSuccess;
  String get successMessage => 'Sessão encerrada.';
  String get failureMessage => 'Não foi possível sair agora. Tente novamente.';

  Future<void> signOut() async {
    if (!canSubmit) return;
    _status = ProfileStatus.processing;
    notifyListeners();
    await Future<void>.sync(() => _authRepository.signOut()).then(
      (_) {
        _status = ProfileStatus.success;
        notifyListeners();
      },
      onError: (Object _) {
        _status = ProfileStatus.failure;
        notifyListeners();
      },
    );
  }
}
