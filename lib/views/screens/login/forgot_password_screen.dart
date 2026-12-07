import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/ninho_button.dart';
import '../../../core/design_system/ninho_text_field.dart';
import '../../../core/design_system/tokens.dart';
import '../../../viewmodels/forgot_password_view_model.dart';
import '../../widgets/secondary_auth_layout.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, required this.viewModel});

  final ForgotPasswordViewModel viewModel;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_onViewModelChanged);
    widget.viewModel.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final textTheme = Theme.of(context).textTheme;

    return SecondaryAuthLayout(
      title: 'Recuperar senha',
      icon: Icons.mark_email_unread_outlined,
      illustrationHeight: 185,
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Informe o e-mail da sua conta. Se encontrarmos uma conta, enviamos as instruções por lá.',
            style: textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          NinhoTextField(
            label: 'E-mail',
            prefixIcon: const Icon(Icons.mail_outline_rounded),
            controller: viewModel.emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            errorText: viewModel.emailError,
            onSubmitted: (_) {
              if (viewModel.canSubmit) {
                viewModel.sendInstructions();
              }
            },
          ),
          Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (viewModel.isSuccess)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Text(
                      'Se houver conta com este e-mail, enviamos as instruções. Confira sua caixa de entrada.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                if (viewModel.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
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
          const SizedBox(height: AppSpacing.lg),
          NinhoButton(
            label: 'Enviar instruções',
            onPressed: viewModel.canSubmit ? viewModel.sendInstructions : null,
            isLoading: viewModel.isLoading,
          ),
          const SizedBox(height: AppSpacing.sm),
          NinhoButton(
            label: 'Voltar para o login',
            variant: NinhoButtonVariant.ghost,
            onPressed: viewModel.isLoading
                ? null
                : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
