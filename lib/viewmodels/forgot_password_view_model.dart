import 'package:material_ui/material_ui.dart';

import '../core/utils/email_validator.dart';
import '../models/repositories/auth_repository.dart';

enum ForgotPasswordStatus { idle, loading, success, failure }

class ForgotPasswordViewModel extends ChangeNotifier {
  ForgotPasswordViewModel({required this.authRepository}) {
    emailController.addListener(_onInputChanged);
  }

  final AuthRepository authRepository;
  final TextEditingController emailController = TextEditingController();

  ForgotPasswordStatus _status = ForgotPasswordStatus.idle;
  String? _emailError;
  String? _errorMessage;
  bool _disposed = false;

  ForgotPasswordStatus get status => _status;
  String? get emailError => _emailError;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == ForgotPasswordStatus.loading;
  bool get isSuccess => _status == ForgotPasswordStatus.success;
  bool get canSubmit =>
      EmailValidator.isValid(emailController.text.trim()) && !isLoading;

  Future<void> sendInstructions() async {
    if (isLoading) return;

    final email = emailController.text.trim();
    if (!EmailValidator.isValid(email)) {
      _status = ForgotPasswordStatus.failure;
      _emailError = 'Informe um e-mail válido.';
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _status = ForgotPasswordStatus.loading;
    _emailError = null;
    _errorMessage = null;
    notifyListeners();

    bool sent;
    try {
      sent = await authRepository.sendPasswordResetEmail(email);
    } catch (_) {
      sent = false;
    }

    if (_disposed) return;
    if (sent) {
      _status = ForgotPasswordStatus.success;
    } else {
      _status = ForgotPasswordStatus.failure;
      _errorMessage =
          'Agora não foi possível enviar as instruções. Tente novamente em instantes.';
    }
    notifyListeners();
  }

  void _onInputChanged() {
    if (_status == ForgotPasswordStatus.failure) {
      _status = ForgotPasswordStatus.idle;
      _emailError = null;
      _errorMessage = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    emailController.removeListener(_onInputChanged);
    emailController.dispose();
    super.dispose();
  }
}
