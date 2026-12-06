import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_text_field.dart';
import '../../../core/design_system/tokens.dart';
import '../../../viewmodels/login_view_model.dart';

const double _formMaxWidth = 480;

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.viewModel,
    this.onAuthenticated,
  });

  final LoginViewModel viewModel;
  final VoidCallback? onAuthenticated;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FocusNode _passwordFocusNode = FocusNode();
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    widget.viewModel.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (!mounted) return;
    setState(() {});
    if (_navigated || !widget.viewModel.isSuccess) return;
    _navigated = true;
    final onAuthenticated = widget.onAuthenticated;
    if (onAuthenticated != null) {
      onAuthenticated();
    } else {
      Navigator.of(context).pushReplacementNamed('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        centerTitle: true,
        title: const Text('Entrar'),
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
                      'Que bom ter você de volta.',
                      style: textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    NinhoTextField(
                      label: 'E-mail',
                      controller: viewModel.emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      errorText: viewModel.emailError,
                      onSubmitted: (_) =>
                          FocusScope.of(context).requestFocus(_passwordFocusNode),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    NinhoTextField(
                      label: 'Senha',
                      controller: viewModel.passwordController,
                      focusNode: _passwordFocusNode,
                      obscureText: viewModel.obscurePassword,
                      textInputAction: TextInputAction.done,
                      errorText: viewModel.passwordError,
                      onSubmitted: (_) {
                        if (viewModel.canSubmit) viewModel.signIn();
                      },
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
                    Semantics(
                      liveRegion: true,
                      child: viewModel.errorMessage == null
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: const EdgeInsets.only(top: AppSpacing.md),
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
                                      viewModel.errorMessage!,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: Theme.of(context).colorScheme.error,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    NinhoButton(
                      label: 'Entrar',
                      onPressed: viewModel.canSubmit ? viewModel.signIn : null,
                      isLoading: viewModel.isLoading && !viewModel.isGoogleLoading,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'ou',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    NinhoButton(
                      label: 'Entrar com Google',
                      variant: NinhoButtonVariant.secondary,
                      onPressed: viewModel.isLoading
                          ? null
                          : viewModel.signInWithGoogle,
                      isLoading: viewModel.isGoogleLoading,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    NinhoButton(
                      label: 'Esqueci minha senha',
                      variant: NinhoButtonVariant.ghost,
                      onPressed: viewModel.isLoading
                          ? null
                          : () =>
                              Navigator.of(context).pushNamed('/forgot-password'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    NinhoButton(
                      label: 'Criar conta',
                      variant: NinhoButtonVariant.ghost,
                      onPressed: viewModel.isLoading
                          ? null
                          : () => Navigator.of(context).pushNamed('/signup'),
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
}
