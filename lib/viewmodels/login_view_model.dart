import 'package:material_ui/material_ui.dart';

import '../core/utils/email_validator.dart';
import '../models/repositories/auth_repository.dart';

enum LoginStatus { idle, loading, success, failure }

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required this._authRepository}) {
    emailController.addListener(_onInputChanged);
    passwordController.addListener(_onInputChanged);
  }

  final AuthRepository _authRepository;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  LoginStatus _status = LoginStatus.idle;
  String? _errorMessage;
  String? _emailError;
  String? _passwordError;
  bool _obscurePassword = true;
  bool _isGoogleLoading = false;

  LoginStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String? get emailError => _emailError;
  String? get passwordError => _passwordError;
  bool get obscurePassword => _obscurePassword;
  bool get isLoading => _status == LoginStatus.loading;
  bool get isGoogleLoading => _isGoogleLoading && isLoading;
  bool get isSuccess => _status == LoginStatus.success;

  bool get canSubmit =>
      emailController.text.trim().isNotEmpty &&
      passwordController.text.isNotEmpty &&
      !isLoading;

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  Future<void> signIn() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (!EmailValidator.isValid(email)) {
      _fail(emailError: 'Informe um e-mail válido.');
      return;
    }
    if (password.isEmpty) {
      _fail(passwordError: 'Informe sua senha.');
      return;
    }

    _status = LoginStatus.loading;
    _errorMessage = null;
    notifyListeners();

    AuthOutcome outcome;
    try {
      outcome = await _authRepository.signIn(email: email, password: password);
    } catch (_) {
      outcome = AuthOutcome.unavailable;
    }

    if (outcome == AuthOutcome.signedIn) {
      _status = LoginStatus.success;
    } else {
      _status = LoginStatus.failure;
      _errorMessage = outcome == AuthOutcome.invalidCredentials
          ? 'Não foi possível entrar. Confira seus dados e tente novamente.'
          : 'Agora não foi possível entrar. Tente novamente em instantes.';
    }
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    if (isLoading) return;

    _status = LoginStatus.loading;
    _isGoogleLoading = true;
    _errorMessage = null;
    _emailError = null;
    _passwordError = null;
    notifyListeners();

    AuthOutcome outcome;
    try {
      outcome = await _authRepository.signInWithGoogle();
    } catch (_) {
      outcome = AuthOutcome.unavailable;
    }
    _isGoogleLoading = false;

    if (outcome == AuthOutcome.signedIn) {
      _status = LoginStatus.success;
    } else {
      _status = LoginStatus.failure;
      _errorMessage = outcome == AuthOutcome.cancelled
          ? 'Entrada com Google cancelada. Você pode tentar novamente.'
          : 'Agora não foi possível entrar com o Google. Tente novamente em instantes.';
    }
    notifyListeners();
  }

  void _fail({String? emailError, String? passwordError}) {
    _status = LoginStatus.failure;
    _emailError = emailError;
    _passwordError = passwordError;
    _errorMessage = null;
    notifyListeners();
  }

  void _onInputChanged() {
    if (_status == LoginStatus.failure) {
      _status = LoginStatus.idle;
      _errorMessage = null;
      _emailError = null;
      _passwordError = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    emailController.removeListener(_onInputChanged);
    passwordController.removeListener(_onInputChanged);
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
