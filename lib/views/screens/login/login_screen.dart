import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_text_field.dart';
import '../../../core/design_system/tokens.dart';
import '../../../viewmodels/login_view_model.dart';
import '../../widgets/entry_illustration_panel.dart';

const double _formMaxWidth = 480;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.viewModel, this.onAuthenticated});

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
    final panelColor = EntryIllustrationPanel.backgroundOf(
      context,
      compact: true,
    );
    final height = MediaQuery.sizeOf(context).height;
    final heroHeight = ((height - 470) * 0.56).clamp(80.0, 232.0);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: panelColor,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        actions: [
          if (ModalRoute.of(context)?.canPop ?? false)
            const SizedBox(width: kToolbarHeight),
        ],
        title: const Text(
          'Entrar',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EntryIllustrationPanel(height: heroHeight, compact: true),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _formMaxWidth),
                    child: _buildForm(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final viewModel = widget.viewModel;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Que bom ter você de volta.',
          style: textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Entre para continuar no Ninho.',
          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
        NinhoTextField(
          label: 'E-mail',
          prefixIcon: const Icon(Icons.mail_outline_rounded),
          controller: viewModel.emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          errorText: viewModel.emailError,
          onSubmitted: (_) => _passwordFocusNode.requestFocus(),
        ),
        const SizedBox(height: AppSpacing.sm),
        NinhoTextField(
          label: 'Senha',
          prefixIcon: const Icon(Icons.lock_outline_rounded),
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
        if (viewModel.errorMessage case final message?)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline, size: 20, color: colors.error),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      message,
                      style: textTheme.bodySmall?.copyWith(color: colors.error),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: NinhoButton(
            label: 'Esqueci minha senha',
            variant: NinhoButtonVariant.ghost,
            onPressed: viewModel.isLoading
                ? null
                : () => Navigator.of(context).pushNamed('/forgot-password'),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        NinhoButton(
          label: 'Entrar',
          onPressed: viewModel.canSubmit ? viewModel.signIn : null,
          isLoading: viewModel.isLoading && !viewModel.isGoogleLoading,
        ),
        const SizedBox(height: AppSpacing.sm),
        _GoogleSignInButton(
          onPressed: viewModel.isLoading ? null : viewModel.signInWithGoogle,
          isLoading: viewModel.isGoogleLoading,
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
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  const _GoogleSignInButton({required this.onPressed, required this.isLoading});

  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: (theme.outlinedButtonTheme.style ?? const ButtonStyle())
              .copyWith(
                backgroundColor: const WidgetStatePropertyAll(Colors.white),
              ),
        ),
      ),
      child: NinhoButton(
        label: 'Entrar com Google',
        variant: NinhoButtonVariant.secondary,
        onPressed: onPressed,
        isLoading: isLoading,
        leading: Image.asset(
          'assets/images/onboarding/google-g.png',
          width: 20,
          height: 20,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
