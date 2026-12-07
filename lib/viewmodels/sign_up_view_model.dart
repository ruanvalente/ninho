import 'package:material_ui/material_ui.dart';

import '../core/utils/email_validator.dart';
import '../models/entities/consent_record.dart';
import '../models/legal_documents.dart';
import '../models/repositories/auth_repository.dart';
import '../models/repositories/consent_repository.dart';

enum SignUpStatus { idle, loading, success, failure }

/// UI state and actions for account creation.
class SignUpViewModel extends ChangeNotifier {
  SignUpViewModel({
    required this._authRepository,
    ConsentRepository? consentRepository,
    DateTime Function()? now,
  }) : _consentRepository =
           consentRepository ?? const DefaultConsentRepository(),
       _now = now ?? DateTime.now {
    nameController.addListener(_onInputChanged);
    emailController.addListener(_onInputChanged);
    passwordController.addListener(_onInputChanged);
    confirmPasswordController.addListener(_onInputChanged);
  }

  final AuthRepository _authRepository;
  final ConsentRepository _consentRepository;
  final DateTime Function() _now;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  SignUpStatus _status = SignUpStatus.idle;
  String? _errorMessage;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _termsError;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms = false;

  SignUpStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String? get nameError => _nameError;
  String? get emailError => _emailError;
  String? get passwordError => _passwordError;
  String? get confirmPasswordError => _confirmPasswordError;
  String? get termsError => _termsError;
  bool get obscurePassword => _obscurePassword;
  bool get obscureConfirmPassword => _obscureConfirmPassword;
  bool get acceptedTerms => _acceptedTerms;
  bool get isLoading => _status == SignUpStatus.loading;
  bool get isSuccess => _status == SignUpStatus.success;

  bool get canSubmit =>
      !isLoading &&
      !isSuccess &&
      acceptedTerms &&
      nameController.text.trim().isNotEmpty &&
      emailController.text.trim().isNotEmpty &&
      passwordController.text.isNotEmpty &&
      confirmPasswordController.text.isNotEmpty;
  bool get hasValidationErrors =>
      _errorMessage == null &&
      (_nameError != null ||
          _emailError != null ||
          _passwordError != null ||
          _confirmPasswordError != null ||
          _termsError != null);

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    _obscureConfirmPassword = !_obscureConfirmPassword;
    notifyListeners();
  }

  void setTermsAccepted(bool value) {
    _acceptedTerms = value;
    _onInputChanged();
  }

  Future<void> signUp() async {
    if (isLoading || isSuccess) return;

    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmation = confirmPasswordController.text;

    if (!_validate(name: name, email: email, password: password, confirmation: confirmation)) {
      return;
    }

    _status = SignUpStatus.loading;
    _errorMessage = null;
    notifyListeners();

    SignUpOutcome outcome;
    try {
      outcome = await _authRepository.signUp(
        email: email,
        password: password,
        displayName: name,
      );
    } catch (_) {
      outcome = SignUpOutcome.unavailable;
    }

    if (outcome == SignUpOutcome.created) {
      await _recordConsent();
      _status = SignUpStatus.success;
    } else {
      _status = SignUpStatus.failure;
      if (outcome == SignUpOutcome.emailAlreadyInUse) {
        _emailError = 'Já existe uma conta com este e-mail.';
        _errorMessage = _emailError;
      } else {
        _errorMessage =
            'Agora não foi possível criar sua conta. Tente novamente em instantes.';
      }
    }
    notifyListeners();
  }

  bool _validate({
    required String name,
    required String email,
    required String password,
    required String confirmation,
  }) {
    _nameError = null;
    _emailError = null;
    _passwordError = null;
    _confirmPasswordError = null;
    _termsError = null;

    if (name.isEmpty) _nameError = 'Informe seu nome.';
    if (!EmailValidator.isValid(email)) {
      _emailError = 'Informe um e-mail válido.';
    }
    if (password.isEmpty) {
      _passwordError = 'Crie uma senha.';
    } else if (password.length < 8) {
      _passwordError = 'Use uma senha com pelo menos 8 caracteres.';
    }
    if (confirmation.isEmpty) {
      _confirmPasswordError = 'Confirme sua senha.';
    } else if (confirmation != password) {
      _confirmPasswordError = 'As senhas não coincidem.';
    }
    if (!_acceptedTerms) {
      _termsError =
          'Confirme que leu e concorda com os termos e a política de privacidade.';
    }

    final hasErrors =
        _nameError != null ||
        _emailError != null ||
        _passwordError != null ||
        _confirmPasswordError != null ||
        _termsError != null;
    if (hasErrors) {
      _status = SignUpStatus.failure;
      notifyListeners();
      return false;
    }
    return true;
  }

  /// Registra a versão aceita e a data do aceite junto à conta (LGPD).
  ///
  /// A conta já foi criada quando isso roda: uma falha no registro local
  /// não desfaz o cadastro. O responsável pode revisar os documentos em
  /// Perfil e o aceite pode ser refeito numa próxima versão dos textos.
  Future<void> _recordConsent() async {
    try {
      await _consentRepository.recordConsent(
        ConsentRecord(
          termsVersion: termsOfUse.version,
          privacyVersion: privacyPolicy.version,
          acceptedAt: _now(),
        ),
      );
    } on Object {
      // Melhor esforço: ver comentário acima.
    }
  }

  void _onInputChanged() {
    if (_status == SignUpStatus.failure) {
      _status = SignUpStatus.idle;
      _errorMessage = null;
      _nameError = null;
      _emailError = null;
      _passwordError = null;
      _confirmPasswordError = null;
      _termsError = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    nameController.removeListener(_onInputChanged);
    emailController.removeListener(_onInputChanged);
    passwordController.removeListener(_onInputChanged);
    confirmPasswordController.removeListener(_onInputChanged);
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
