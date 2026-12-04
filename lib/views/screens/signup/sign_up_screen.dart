import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_text_field.dart';
import '../../../core/design_system/tokens.dart';
import '../../../viewmodels/sign_up_view_model.dart';

const double _formMaxWidth = 480;

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, required this.viewModel});

  final SignUpViewModel viewModel;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _confirmPasswordFocusNode = FocusNode();
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _termsRecognizer =
        TapGestureRecognizer()
          ..onTap = () => Navigator.of(context).pushNamed('/termos-de-uso');
    _privacyRecognizer =
        TapGestureRecognizer()
          ..onTap =
              () => Navigator.of(context).pushNamed('/politica-de-privacidade');
    widget.viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    widget.viewModel.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (!mounted) return;
    setState(() {});
    if (_navigated || !widget.viewModel.isSuccess) return;
    _navigated = true;
    Navigator.of(context).pushReplacementNamed('/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Criar conta'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _formMaxWidth),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Vamos começar com o básico.',
                      style: textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    NinhoTextField(
                      label: 'Nome',
                      controller: viewModel.nameController,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      errorText: viewModel.nameError,
                      onSubmitted: (_) =>
                          FocusScope.of(context).requestFocus(_emailFocusNode),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    NinhoTextField(
                      label: 'E-mail',
                      controller: viewModel.emailController,
                      focusNode: _emailFocusNode,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      errorText: viewModel.emailError,
                      onSubmitted: (_) => FocusScope.of(context)
                          .requestFocus(_passwordFocusNode),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    NinhoTextField(
                      label: 'Senha',
                      controller: viewModel.passwordController,
                      focusNode: _passwordFocusNode,
                      obscureText: viewModel.obscurePassword,
                      textInputAction: TextInputAction.next,
                      errorText: viewModel.passwordError,
                      onSubmitted: (_) => FocusScope.of(context)
                          .requestFocus(_confirmPasswordFocusNode),
                      suffixIcon: IconButton(
                        icon: Icon(
                          viewModel.obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        tooltip: viewModel.obscurePassword
                            ? 'Mostrar senha'
                            : 'Ocultar senha',
                        onPressed: viewModel.togglePasswordVisibility,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    NinhoTextField(
                      label: 'Confirmar senha',
                      controller: viewModel.confirmPasswordController,
                      focusNode: _confirmPasswordFocusNode,
                      obscureText: viewModel.obscureConfirmPassword,
                      textInputAction: TextInputAction.done,
                      errorText: viewModel.confirmPasswordError,
                      onSubmitted: (_) {
                        if (viewModel.canSubmit) viewModel.signUp();
                      },
                      suffixIcon: IconButton(
                        icon: Icon(
                          viewModel.obscureConfirmPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        tooltip: viewModel.obscureConfirmPassword
                            ? 'Mostrar confirmação de senha'
                            : 'Ocultar confirmação de senha',
                        onPressed: viewModel.toggleConfirmPasswordVisibility,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    CheckboxListTile(
                      value: viewModel.acceptedTerms,
                      onChanged: viewModel.isLoading
                          ? null
                          : (value) =>
                              viewModel.setTermsAccepted(value ?? false),
                      title: Text.rich(
                        TextSpan(
                          children: <TextSpan>[
                            const TextSpan(
                              text: 'Li e concordo com os ',
                            ),
                            TextSpan(
                              text: 'termos de uso',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: _termsRecognizer,
                            ),
                            const TextSpan(text: ' e a '),
                            TextSpan(
                              text: 'política de privacidade',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: _privacyRecognizer,
                            ),
                            const TextSpan(text: '.'),
                          ],
                        ),
                      ),
                      subtitle: const Text('Campo obrigatório.'),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    Semantics(
                      liveRegion: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (viewModel.hasValidationErrors)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.xs,
                              ),
                              child: Text(
                                'Revise os campos destacados.',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          if (viewModel.termsError != null)
                            _buildError(viewModel.termsError!, textTheme),
                          if (viewModel.errorMessage != null)
                            _buildError(viewModel.errorMessage!, textTheme),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    NinhoButton(
                      label: 'Criar conta',
                      onPressed: viewModel.canSubmit ? viewModel.signUp : null,
                      isLoading: viewModel.isLoading,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    NinhoButton(
                      label: 'Já tenho uma conta',
                      variant: NinhoButtonVariant.ghost,
                      onPressed: viewModel.isLoading
                          ? null
                          : () => Navigator.of(context).pushReplacementNamed(
                                '/login',
                              ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildError(String message, TextTheme textTheme) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xs,
        top: AppSpacing.xs,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            size: 20,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Expanded(
            child: Text(
              message,
              style: textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
